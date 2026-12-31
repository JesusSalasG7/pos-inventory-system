"""Categorías del catálogo de una sucursal. Las crea y administra un MANAGER."""

from django.db import models

from core.models import TimeStampedModel


class Category(TimeStampedModel):
    branch = models.ForeignKey(
        "branches.Branch",
        to_field="code",
        db_column="branch",
        on_delete=models.PROTECT,
        related_name="categories",
    )
    name = models.CharField(max_length=100)
    # Sticker (emoji) que elige el MANAGER. Vacío: la app le asigna uno por su cuenta.
    icon = models.CharField(max_length=16, blank=True, default="")
    # Las categorías no se borran: se desactivan.
    active = models.BooleanField(default=True)

    class Meta:
        ordering = ["name"]
        verbose_name_plural = "categories"
        constraints = [
            models.UniqueConstraint(fields=["branch", "name"], name="unique_category_branch_name"),
        ]

    def __str__(self) -> str:
        return f"{self.name} @ {self.branch_id}"
