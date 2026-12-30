"""Acceso a datos de las facturas de compra."""

from collections.abc import Sequence
from datetime import date
from decimal import Decimal

from django.db.models import QuerySet

from apps.auth.models import User
from apps.inventory.models import PurchaseInvoice, PurchaseInvoiceItem
from core.enums import Currency


def list_by_branch(branch: str) -> QuerySet[PurchaseInvoice]:
    """Lista las facturas de la sucursal con sus líneas y productos precargados."""
    return (
        PurchaseInvoice.objects.filter(branch_id=branch)
        .select_related("created_by")
        .prefetch_related("items__product")
        .order_by("-invoice_date", "-created_at", "-id")
    )


def get_by_id(invoice_id: int) -> PurchaseInvoice | None:
    """Devuelve la factura con sus líneas precargadas, o None si no existe."""
    return (
        PurchaseInvoice.objects.select_related("created_by")
        .prefetch_related("items__product")
        .filter(pk=invoice_id)
        .first()
    )


def create_invoice(
    *,
    branch: str,
    supplier_name: str,
    invoice_number: str,
    invoice_date: date,
    currency: Currency,
    exchange_rate_used: Decimal | None,
    total_usd: Decimal,
    total_ves: Decimal,
    notes: str,
    user: User,
) -> PurchaseInvoice:
    """Inserta la cabecera de una factura de compra."""
    return PurchaseInvoice.objects.create(
        branch_id=branch,
        supplier_name=supplier_name,
        invoice_number=invoice_number,
        invoice_date=invoice_date,
        currency=currency,
        exchange_rate_used=exchange_rate_used,
        total_usd=total_usd,
        total_ves=total_ves,
        notes=notes,
        created_by=user,
    )


def bulk_create_items(items: Sequence[PurchaseInvoiceItem]) -> list[PurchaseInvoiceItem]:
    """Inserta las líneas de la factura en un solo `bulk_create`."""
    return PurchaseInvoiceItem.objects.bulk_create(items)
