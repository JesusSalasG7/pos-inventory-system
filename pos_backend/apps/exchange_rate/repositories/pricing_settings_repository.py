"""Acceso a datos de la configuración de precios de cada sucursal."""

from apps.exchange_rate.models import PricingSettings


def get(branch: str) -> PricingSettings:
    """Devuelve la configuración de la sucursal; la crea con valores por defecto si falta."""
    settings, _ = PricingSettings.objects.get_or_create(branch_id=branch)
    return settings


def update(settings: PricingSettings, **fields: object) -> PricingSettings:
    """Actualiza solo los campos indicados usando `update_fields`."""
    for field, value in fields.items():
        setattr(settings, field, value)
    settings.save(update_fields=[*fields, "updated_at"])
    return settings
