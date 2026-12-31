"""Configuración de precios por sucursal: tasa y redondeo en bolívares."""

from django.db import transaction

from apps.exchange_rate.models import PricingSettings
from apps.exchange_rate.repositories import pricing_settings_repository
from core.enums import RateMode

EDITABLE_FIELDS = frozenset({"rate_mode", "round_ves_up"})


def get_settings(branch: str) -> PricingSettings:
    """Devuelve la configuración vigente de la sucursal (por defecto: BCV y sin redondeo)."""
    return pricing_settings_repository.get(branch)


def update_settings(branch: str, **fields: object) -> PricingSettings:
    """Cambia el modo de tasa o el redondeo en bolívares de la sucursal.

    - `rate_mode = BCV`: la tasa activa de la sucursal vuelve a seguir a la
      del BCV; si no se puede consultar lanza `bcv_rate_unavailable` (503).
    - `rate_mode = MANUAL`: la tasa activa se queda como está y el BCV deja de
      reemplazarla en esta sucursal.
    - `round_ves_up`: afecta solo a las ventas nuevas de la sucursal.
    """
    # Import local: bcv_rate_service consulta a su vez esta configuración.
    from apps.exchange_rate.services import bcv_rate_service

    unknown = fields.keys() - EDITABLE_FIELDS
    if unknown:
        raise ValueError(f"Campos no editables: {sorted(unknown)}")

    settings = get_settings(branch)
    if not fields:
        return settings
    back_to_bcv = settings.rate_mode != RateMode.BCV and fields.get("rate_mode") == RateMode.BCV

    with transaction.atomic():
        settings = pricing_settings_repository.update(settings, **fields)
        if back_to_bcv:
            bcv_rate_service.sync_active_rate(branch, replace_manual=True)
    return settings
