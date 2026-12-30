"""Acceso a datos de ventas. Única capa de la app que usa el ORM."""

from collections.abc import Sequence
from datetime import datetime
from decimal import Decimal
from typing import Any

from django.db.models import Count, F, QuerySet, Sum

from apps.auth.models import User
from apps.cash_sessions.models import CashSession
from apps.sales.domain.dtos import LineTotal, PaymentInput
from apps.sales.models import Sale, SaleDetail, SalePayment


def create_sale(
    *,
    cash_session: CashSession,
    user: User,
    branch: str,
    exchange_rate_at_invoice: Decimal,
    bcv_rate_at_invoice: Decimal,
    total_usd: Decimal,
    total_ves: Decimal,
    customer_tax_id: str = "",
    customer_name: str = "",
) -> Sale:
    """Inserta la cabecera de la venta con las tasas y los totales congelados."""
    return Sale.objects.create(
        cash_session=cash_session,
        user=user,
        branch_id=branch,
        exchange_rate_at_invoice=exchange_rate_at_invoice,
        bcv_rate_at_invoice=bcv_rate_at_invoice,
        total_usd=total_usd,
        total_ves=total_ves,
        customer_tax_id=customer_tax_id,
        customer_name=customer_name,
    )


def bulk_create_details(sale: Sale, lines: Sequence[LineTotal]) -> list[SaleDetail]:
    """Inserta todas las líneas de la venta con un único `bulk_create`."""
    return SaleDetail.objects.bulk_create(
        [
            SaleDetail(
                sale=sale,
                product_id=line.product_id,
                quantity=line.quantity,
                unit_price_usd=line.unit_price_usd,
                unit_cost_usd=line.unit_cost_usd,
                subtotal_usd=line.subtotal_usd,
                subtotal_ves=line.subtotal_ves,
            )
            for line in lines
        ]
    )


def bulk_create_payments(sale: Sale, payments: Sequence[PaymentInput]) -> list[SalePayment]:
    """Inserta todos los pagos de la venta con un único `bulk_create`."""
    return SalePayment.objects.bulk_create(
        [
            SalePayment(
                sale=sale,
                method=payment.method,
                currency=payment.currency,
                amount=payment.amount,
                approval_reference=payment.approval_reference,
            )
            for payment in payments
        ]
    )


def get_by_id(sale_id: int) -> Sale | None:
    """Devuelve la venta con `details`, `payments` y su deuda precargados, o None."""
    return (
        Sale.objects.select_related("credit")
        .prefetch_related("details", "payments")
        .filter(pk=sale_id)
        .first()
    )


def lock_by_id(sale_id: int) -> Sale | None:
    """Bloquea la venta con `select_for_update` y precarga sus líneas."""
    return Sale.objects.select_for_update().prefetch_related("details").filter(pk=sale_id).first()


def mark_cancelled(sale: Sale, *, cancelled_by: User, cancelled_at: datetime) -> Sale:
    """Marca la venta como anulada sin borrarla de la base de datos."""
    sale.cancelled_at = cancelled_at
    sale.cancelled_by = cancelled_by
    sale.save(update_fields=["cancelled_at", "cancelled_by", "updated_at"])
    return sale


def list_filtered(
    *,
    branch: str | None = None,
    cash_session_id: int | None = None,
    date_from: datetime | None = None,
    date_to: datetime | None = None,
) -> QuerySet[Sale]:
    """Lista ventas filtradas, de la más reciente a la más antigua."""
    return (
        _filtered(branch=branch, date_from=date_from, date_to=date_to, session_id=cash_session_id)
        .select_related("credit")
        .prefetch_related("details", "payments")
        .order_by("-created_at", "-id")
    )


def summarize(
    *, branch: str | None, date_from: datetime | None, date_to: datetime | None
) -> dict[str, Decimal | int]:
    """Agrega cantidad de ventas y totales USD/VES del periodo con `aggregate`."""
    totals = _filtered(branch=branch, date_from=date_from, date_to=date_to).aggregate(
        sales_count=Count("id"), total_usd=Sum("total_usd"), total_ves=Sum("total_ves")
    )
    return {
        "sales_count": totals["sales_count"],
        "total_usd": totals["total_usd"] or Decimal("0.00"),
        "total_ves": totals["total_ves"] or Decimal("0.00"),
    }


def payment_totals_by_currency(
    *, branch: str | None, date_from: datetime | None, date_to: datetime | None
) -> dict[str, Decimal]:
    """Suma los pagos del periodo agrupados por moneda (`USD` / `VES`)."""
    sales = _filtered(branch=branch, date_from=date_from, date_to=date_to)
    rows = (
        SalePayment.objects.filter(sale__in=sales).values("currency").annotate(total=Sum("amount"))
    )
    return {row["currency"]: row["total"] for row in rows}


def totals_by_session(cash_session_id: int) -> dict[str, Decimal | int]:
    """Cantidad de ventas y totales USD/VES facturados en una caja."""
    totals = Sale.objects.filter(
        cash_session_id=cash_session_id, cancelled_at__isnull=True
    ).aggregate(sales_count=Count("id"), total_usd=Sum("total_usd"), total_ves=Sum("total_ves"))
    return {
        "sales_count": totals["sales_count"],
        "total_usd": totals["total_usd"] or Decimal("0.00"),
        "total_ves": totals["total_ves"] or Decimal("0.00"),
    }


def list_lines_by_session(cash_session_id: int) -> list[dict[str, Any]]:
    """Líneas vendidas en una caja, con el nombre del producto y la tasa del BCV de su venta."""
    return list(
        SaleDetail.objects.filter(
            sale__cash_session_id=cash_session_id, sale__cancelled_at__isnull=True
        )
        .order_by("id")
        .values(
            "product_id",
            "quantity",
            "subtotal_usd",
            "subtotal_ves",
            "unit_cost_usd",
            product_name=F("product__name"),
            cost_rate=F("sale__bcv_rate_at_invoice"),
        )
    )


def payment_totals_by_session(cash_session_id: int) -> dict[tuple[str, str], Decimal]:
    """Suma los pagos de una caja agrupados por (método, moneda)."""
    rows = (
        SalePayment.objects.filter(
            sale__cash_session_id=cash_session_id, sale__cancelled_at__isnull=True
        )
        .values("method", "currency")
        .annotate(total=Sum("amount"))
    )
    return {(row["method"], row["currency"]): row["total"] for row in rows}


def _filtered(
    *,
    branch: str | None,
    date_from: datetime | None,
    date_to: datetime | None,
    session_id: int | None = None,
) -> QuerySet[Sale]:
    queryset = Sale.objects.filter(cancelled_at__isnull=True)
    if branch is not None:
        queryset = queryset.filter(branch_id=branch)
    if session_id is not None:
        queryset = queryset.filter(cash_session_id=session_id)
    if date_from is not None:
        queryset = queryset.filter(created_at__gte=date_from)
    if date_to is not None:
        queryset = queryset.filter(created_at__lte=date_to)
    return queryset
