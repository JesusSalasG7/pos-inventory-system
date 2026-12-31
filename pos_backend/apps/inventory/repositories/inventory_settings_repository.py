"""Acceso a datos de la configuración de inventario de cada sucursal."""

from apps.inventory.models import InventorySettings


def get(branch: str) -> InventorySettings:
    """Devuelve la configuración de la sucursal; la crea con valores por defecto si falta."""
    settings, _ = InventorySettings.objects.get_or_create(branch_id=branch)
    return settings


def update(settings: InventorySettings, **fields: object) -> InventorySettings:
    """Actualiza solo los campos indicados usando `update_fields`."""
    for field, value in fields.items():
        setattr(settings, field, value)
    settings.save(update_fields=[*fields, "updated_at"])
    return settings
