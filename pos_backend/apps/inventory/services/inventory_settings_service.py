"""Configuración de inventario por sucursal: cálculo manual o dinámico del stock mínimo."""

from apps.inventory.models import InventorySettings
from apps.inventory.repositories import inventory_settings_repository

EDITABLE_FIELDS = frozenset({"minimum_stock_mode"})


def get_settings(branch: str) -> InventorySettings:
    """Devuelve la configuración de la sucursal (por defecto: stock mínimo manual)."""
    return inventory_settings_repository.get(branch)


def update_settings(branch: str, **fields: object) -> InventorySettings:
    """Cambia el modo de stock mínimo de la sucursal."""
    unknown = fields.keys() - EDITABLE_FIELDS
    if unknown:
        raise ValueError(f"Campos no editables: {sorted(unknown)}")

    settings = get_settings(branch)
    if not fields:
        return settings
    return inventory_settings_repository.update(settings, **fields)
