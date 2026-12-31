"""Reglas de negocio para facturas de compra y actualización de inventario."""

from decimal import Decimal

from django.db import transaction
from django.db.models import QuerySet

from apps.auth.models import User
from apps.exchange_rate.services import bcv_rate_service, exchange_rate_service
from apps.inventory.domain.dtos import CreatePurchaseInvoiceInput
from apps.inventory.models import PurchaseInvoice, PurchaseInvoiceItem
from apps.inventory.repositories import purchase_invoice_repository
from apps.inventory.services import product_service, stock_service
from core.branch_scope import can_access_branch
from core.enums import Currency
from core.exceptions import BranchAccessDeniedError, DomainError, NotFoundError
from core.money import quantize_money, quantize_quantity, quantize_rate, ves_to_usd

ZERO_MONEY = Decimal("0.00")


def list_invoices(branch: str) -> QuerySet[PurchaseInvoice]:
    """Lista las facturas de compra de la sucursal."""
    return purchase_invoice_repository.list_by_branch(branch)


def get_invoice(invoice_id: int) -> PurchaseInvoice:
    """Devuelve la factura por id o lanza 404."""
    invoice = purchase_invoice_repository.get_by_id(invoice_id)
    if invoice is None:
        raise NotFoundError(
            "La factura de compra no existe.",
            code="purchase_invoice_not_found",
            meta={"invoice_id": invoice_id},
        )
    return invoice


def create_invoice(data: CreatePurchaseInvoiceInput, *, user: User) -> PurchaseInvoice:
    """Registra una factura de compra, suma el stock en el Kardex y actualiza precios.

    - Valida acceso a la sucursal, lista no vacía y productos sin repetir.
    - Si la moneda es VES, exige y congela la tasa activa para convertir a USD.
    - Cada línea genera un movimiento `ENTRY` a través de `stock_service`.
    - Solo actualiza `Product.cost_price_usd` o `sale_price_usd` cuando el gerente
      lo indica en la línea.
    """
    if not can_access_branch(user, data.branch):
        raise BranchAccessDeniedError(
            meta={"requested_branch": data.branch, "assigned_branch": user.assigned_branch_id}
        )
    if not data.items:
        raise DomainError(
            "La factura debe incluir al menos un producto.",
            code="empty_invoice",
            status_code=422,
        )

    product_ids = [item.product_id for item in data.items]
    duplicates = sorted({pid for pid in product_ids if product_ids.count(pid) > 1})
    if duplicates:
        raise DomainError(
            "No puedes repetir el mismo producto en la factura.",
            code="duplicate_product",
            status_code=422,
            meta={"product_ids": duplicates},
        )

    products = product_service.get_active_products(data.branch, product_ids)
    rate_used: Decimal | None = None
    if data.currency == Currency.VES:
        # Los costos en bolívares siempre usan la tasa del BCV de la sucursal,
        # nunca la tasa manual de venta (misma regla que el resto del sistema).
        rate_used = bcv_rate_service.get_cost_rate(data.branch)
        if rate_used is None:
            rate_used = exchange_rate_service.get_active_rate(data.branch).usd_to_ves_rate

    prepared_lines: list[tuple[PurchaseInvoiceItem, bool, Decimal | None]] = []
    total_usd = ZERO_MONEY
    total_ves_raw = Decimal("0")

    for line in sorted(data.items, key=lambda item: item.product_id):
        product = products[line.product_id]
        quantity = quantize_quantity(line.quantity)
        if quantity <= 0:
            raise DomainError(
                "La cantidad debe ser mayor que cero.",
                code="invalid_quantity",
                status_code=422,
                meta={"product_id": product.pk, "quantity": str(quantity)},
            )
        unit_cost_input = quantize_rate(line.unit_cost)
        if unit_cost_input < 0:
            raise DomainError(
                "El costo no puede ser negativo.",
                code="invalid_price",
                status_code=422,
                meta={"product_id": product.pk, "value": str(unit_cost_input)},
            )
        new_sale_price = (
            quantize_money(line.new_sale_price_usd) if line.new_sale_price_usd is not None else None
        )
        if new_sale_price is not None and new_sale_price < 0:
            raise DomainError(
                "El precio de venta no puede ser negativo.",
                code="invalid_price",
                status_code=422,
                meta={"product_id": product.pk, "value": str(new_sale_price)},
            )

        if data.currency == Currency.VES:
            assert rate_used is not None
            new_cost_usd = ves_to_usd(unit_cost_input, rate_used)
            total_ves_raw += quantity * unit_cost_input
        else:
            new_cost_usd = quantize_money(unit_cost_input)

        subtotal_usd = quantize_money(quantity * new_cost_usd)
        total_usd += subtotal_usd

        effective_new_sale_price = (
            new_sale_price
            if new_sale_price is not None and new_sale_price != product.sale_price_usd
            else None
        )
        should_update_cost = line.update_cost and new_cost_usd != product.cost_price_usd
        prepared_lines.append(
            (
                PurchaseInvoiceItem(
                    product=product,
                    quantity=quantity,
                    unit_cost_input=unit_cost_input,
                    previous_cost_usd=product.cost_price_usd,
                    new_cost_usd=new_cost_usd,
                    subtotal_usd=subtotal_usd,
                    cost_updated=should_update_cost,
                    previous_sale_price_usd=product.sale_price_usd,
                    new_sale_price_usd=effective_new_sale_price,
                ),
                should_update_cost,
                effective_new_sale_price,
            )
        )

    supplier_name = data.supplier_name.strip()
    invoice_number = data.invoice_number.strip()
    notes = data.notes.strip()
    total_ves = quantize_money(total_ves_raw) if data.currency == Currency.VES else ZERO_MONEY

    with transaction.atomic():
        invoice = purchase_invoice_repository.create_invoice(
            branch=data.branch,
            supplier_name=supplier_name,
            invoice_number=invoice_number,
            invoice_date=data.invoice_date,
            currency=data.currency,
            exchange_rate_used=rate_used,
            total_usd=quantize_money(total_usd),
            total_ves=total_ves,
            notes=notes,
            user=user,
        )

        entry_notes = _kardex_notes(invoice)
        items_to_create: list[PurchaseInvoiceItem] = []
        for item, should_update_cost, new_sale_price in prepared_lines:
            item.invoice = invoice
            items_to_create.append(item)

            stock_service.register_entry(
                branch=data.branch,
                product_id=item.product_id,
                quantity=item.quantity,
                user=user,
                notes=entry_notes,
            )
            changes: dict[str, object] = {}
            if should_update_cost:
                changes["cost_price_usd"] = item.new_cost_usd
            if new_sale_price is not None and new_sale_price != item.previous_sale_price_usd:
                changes["sale_price_usd"] = new_sale_price
            if changes:
                product_service.update_product(item.product_id, branch=data.branch, **changes)

        purchase_invoice_repository.bulk_create_items(items_to_create)

    return get_invoice(invoice.pk)


def _kardex_notes(invoice: PurchaseInvoice) -> str:
    label = (
        f"Factura {invoice.invoice_number}" if invoice.invoice_number else f"Factura #{invoice.pk}"
    )
    if invoice.supplier_name:
        return f"{label} · {invoice.supplier_name}"[:255]
    return label[:255]
