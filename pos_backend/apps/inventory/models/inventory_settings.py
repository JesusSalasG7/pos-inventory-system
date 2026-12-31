"""Configuración de inventario de cada sucursal."""

from django.db import models

from core.enums import MinimumStockMode
from core.models import TimeStampedModel


class InventorySettings(TimeStampedModel):
    """Cómo se calcula el stock mínimo de reposición en una sucursal."""

    branch = models.OneToOneField(
        "branches.Branch",
        to_field="code",
        db_column="branch",
        on_delete=models.PROTECT,
        related_name="inventory_settings",
    )
    # MANUAL: usa `BranchInventory.minimum_stock`. DYNAMIC: calcula según ventas.
    minimum_stock_mode = models.CharField(
        max_length=10, choices=MinimumStockMode.choices, default=MinimumStockMode.MANUAL
    )

    class Meta:
        verbose_name_plural = "inventory settings"

    def __str__(self) -> str:
        return f"Stock mínimo {self.minimum_stock_mode} @ {self.branch_id}"
