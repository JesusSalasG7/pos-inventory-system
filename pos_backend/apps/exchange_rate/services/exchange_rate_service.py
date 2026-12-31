"""Reglas de negocio de la tasa de cambio USD → VES de cada sucursal."""

from decimal import Decimal

from django.db.models import QuerySet

from apps.auth.models import User
from apps.exchange_rate.models import ExchangeRate
from apps.exchange_rate.repositories import exchange_rate_repository
from core.exceptions import DomainError
from core.money import quantize_rate


def get_active_rate(branch: str) -> ExchangeRate:
    """Devuelve la tasa activa de la sucursal (la más reciente registrada).

    Si todavía no hay ninguna, lanza `exchange_rate_not_set` (409).
    """
    rate = exchange_rate_repository.get_latest(branch)
    if rate is None:
        raise DomainError(
            "Todavía no se ha registrado una tasa de cambio.",
            code="exchange_rate_not_set",
            status_code=409,
            meta={"branch": branch},
        )
    return rate


def register_rate(*, branch: str, usd_to_ves_rate: Decimal, user: User) -> ExchangeRate:
    """Registra una nueva tasa manual en la sucursal, que pasa a ser su activa."""
    rate = quantize_rate(usd_to_ves_rate)
    if rate <= 0:
        raise DomainError(
            "La tasa de cambio debe ser mayor que cero.",
            code="invalid_exchange_rate",
            status_code=422,
            meta={"usd_to_ves_rate": str(usd_to_ves_rate)},
        )
    return exchange_rate_repository.create(branch=branch, usd_to_ves_rate=rate, created_by=user)


def list_rates(branch: str) -> QuerySet[ExchangeRate]:
    """Lista el histórico de tasas de la sucursal."""
    return exchange_rate_repository.list_all(branch)
