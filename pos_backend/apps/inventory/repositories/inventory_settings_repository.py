"""Acceso a datos de la configuración de inventario."""

from apps.inventory.models import InventorySettings

SINGLETON_ID = 1


def get() -> InventorySettings:
    """Devuelve la configuración; la crea con los valores por defecto si no existe."""
    settings, _ = InventorySettings.objects.get_or_create(pk=SINGLETON_ID)
    return settings


def update(settings: InventorySettings, **fields: object) -> InventorySettings:
    """Actualiza solo los campos indicados usando `update_fields`."""
    for field, value in fields.items():
        setattr(settings, field, value)
    settings.save(update_fields=[*fields, "updated_at"])
    return settings
