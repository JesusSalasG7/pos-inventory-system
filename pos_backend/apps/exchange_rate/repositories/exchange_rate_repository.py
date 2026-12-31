"""Acceso a datos del histórico de tasas de cambio por sucursal."""

from datetime import date
from decimal import Decimal

from django.db.models import QuerySet

from apps.auth.models import User
from apps.exchange_rate.models import ExchangeRate
from core.enums import RateSource


def get_latest(branch: str) -> ExchangeRate | None:
    """Devuelve la tasa más reciente (la activa) de la sucursal, o None si no hay ninguna."""
    return ExchangeRate.objects.filter(branch_id=branch).order_by("-created_at", "-id").first()


def get_latest_by_source(branch: str, source: RateSource) -> ExchangeRate | None:
    """Devuelve la tasa más reciente de un origen en la sucursal, o None si no hay ninguna."""
    return (
        ExchangeRate.objects.filter(branch_id=branch, source=source)
        .order_by("-created_at", "-id")
        .first()
    )


def create(
    *,
    branch: str,
    usd_to_ves_rate: Decimal,
    created_by: User | None = None,
    source: RateSource = RateSource.MANUAL,
    effective_date: date | None = None,
) -> ExchangeRate:
    """Inserta una nueva tasa en la sucursal, que pasa a ser su tasa activa."""
    return ExchangeRate.objects.create(
        branch_id=branch,
        usd_to_ves_rate=usd_to_ves_rate,
        created_by=created_by,
        source=source,
        effective_date=effective_date,
    )


def list_all(branch: str) -> QuerySet[ExchangeRate]:
    """Lista el histórico de tasas de la sucursal, de la más reciente a la más antigua."""
    return ExchangeRate.objects.filter(branch_id=branch).order_by("-created_at", "-id")
