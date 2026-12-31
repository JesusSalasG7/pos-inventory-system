"""Catálogo de productos propio de cada sucursal."""

from django.db import models
from django.db.models import Q

from core.enums import UnitOfMeasure
from core.models import TimeStampedModel


class Product(TimeStampedModel):
    branch = models.ForeignKey(
        "branches.Branch",
        to_field="code",
        db_column="branch",
        on_delete=models.PROTECT,
        related_name="products",
    )
    name = models.CharField(max_length=150)
    category = models.ForeignKey(
        "inventory.Category", on_delete=models.PROTECT, related_name="products"
    )
    # Opcional. Si la tiene, pertenece a `category` (lo valida `product_service`).
    subcategory = models.ForeignKey(
        "inventory.Subcategory",
        on_delete=models.PROTECT,
        related_name="products",
        null=True,
        blank=True,
    )
    unit_of_measure = models.CharField(max_length=20, choices=UnitOfMeasure.choices)
    cost_price_usd = models.DecimalField(max_digits=14, decimal_places=2)
    sale_price_usd = models.DecimalField(max_digits=14, decimal_places=2)
    # Los productos no se borran: se desactivan.
    active = models.BooleanField(default=True)

    class Meta:
        ordering = ["name"]
        constraints = [
            models.CheckConstraint(
                condition=Q(cost_price_usd__gte=0), name="product_cost_price_usd_gte_0"
            ),
            models.CheckConstraint(
                condition=Q(sale_price_usd__gte=0), name="product_sale_price_usd_gte_0"
            ),
        ]

    def __str__(self) -> str:
        return f"{self.name} @ {self.branch_id}"
