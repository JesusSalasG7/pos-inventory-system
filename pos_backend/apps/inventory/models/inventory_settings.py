"""Configuración de inventario del negocio: una sola fila."""

from django.db import models

from core.enums import MinimumStockMode
from core.models import TimeStampedModel


class InventorySettings(TimeStampedModel):
    """Cómo se calcula el stock mínimo de reposición. La fila única tiene `pk=1`."""

    # MANUAL: usa `BranchInventory.minimum_stock`. DYNAMIC: calcula según ventas.
    minimum_stock_mode = models.CharField(
        max_length=10, choices=MinimumStockMode.choices, default=MinimumStockMode.MANUAL
    )

    class Meta:
        verbose_name_plural = "inventory settings"

    def __str__(self) -> str:
        return f"Stock mínimo {self.minimum_stock_mode}"
