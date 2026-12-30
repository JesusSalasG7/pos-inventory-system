"""Configuración de inventario: cálculo manual o dinámico del stock mínimo."""

from apps.inventory.models import InventorySettings
from apps.inventory.repositories import inventory_settings_repository

EDITABLE_FIELDS = frozenset({"minimum_stock_mode"})


def get_settings() -> InventorySettings:
    """Devuelve la configuración vigente (por defecto: stock mínimo manual)."""
    return inventory_settings_repository.get()


def update_settings(**fields: object) -> InventorySettings:
    """Cambia el modo de stock mínimo global para todo el negocio."""
    unknown = fields.keys() - EDITABLE_FIELDS
    if unknown:
        raise ValueError(f"Campos no editables: {sorted(unknown)}")

    settings = get_settings()
    if not fields:
        return settings
    return inventory_settings_repository.update(settings, **fields)
