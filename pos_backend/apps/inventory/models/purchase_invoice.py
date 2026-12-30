"""Facturas de compra de mercancía y sus líneas (comparación de costos y entradas)."""

from django.conf import settings
from django.db import models
from django.db.models import Q

from core.enums import Currency
from core.models import TimeStampedModel


class PurchaseInvoice(TimeStampedModel):
    """Cabecera de una compra ingresada a una sucursal."""

    branch = models.ForeignKey(
        "branches.Branch",
        to_field="code",
        db_column="branch",
        on_delete=models.PROTECT,
        related_name="purchase_invoices",
    )
    supplier_name = models.CharField(max_length=150, blank=True)
    invoice_number = models.CharField(max_length=60, blank=True)
    invoice_date = models.DateField()
    currency = models.CharField(max_length=3, choices=Currency.choices, default=Currency.USD)
    # Tasa congelada cuando la factura viene en VES; nula cuando se registra en USD.
    exchange_rate_used = models.DecimalField(max_digits=14, decimal_places=4, null=True, blank=True)
    total_usd = models.DecimalField(max_digits=14, decimal_places=2, default=0)
    total_ves = models.DecimalField(max_digits=14, decimal_places=2, default=0)
    notes = models.CharField(max_length=255, blank=True)
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.PROTECT,
        related_name="purchase_invoices",
    )

    class Meta:
        ordering = ["-invoice_date", "-created_at", "-id"]
        indexes = [
            models.Index(
                fields=["branch", "-invoice_date", "-id"],
                name="purchase_inv_branch_date_idx",
            ),
        ]

    def __str__(self) -> str:
        ref = self.invoice_number or f"#{self.pk}"
        return f"Factura {ref} @ {self.branch_id}"


class PurchaseInvoiceItem(models.Model):
    """Línea de una factura de compra: congela el costo previo y el nuevo."""

    invoice = models.ForeignKey(
        PurchaseInvoice,
        on_delete=models.PROTECT,
        related_name="items",
    )
    product = models.ForeignKey(
        "inventory.Product",
        on_delete=models.PROTECT,
        related_name="purchase_invoice_items",
    )
    quantity = models.DecimalField(max_digits=12, decimal_places=3)
    # Costo unitario en la moneda de la factura, tal como lo indicó el proveedor.
    unit_cost_input = models.DecimalField(max_digits=14, decimal_places=4)
    previous_cost_usd = models.DecimalField(max_digits=14, decimal_places=2)
    new_cost_usd = models.DecimalField(max_digits=14, decimal_places=2)
    subtotal_usd = models.DecimalField(max_digits=14, decimal_places=2)
    cost_updated = models.BooleanField(default=False)
    previous_sale_price_usd = models.DecimalField(max_digits=14, decimal_places=2)
    new_sale_price_usd = models.DecimalField(max_digits=14, decimal_places=2, null=True, blank=True)

    class Meta:
        ordering = ["id"]
        constraints = [
            models.CheckConstraint(
                condition=Q(quantity__gt=0),
                name="purchase_item_quantity_gt_0",
            ),
            models.CheckConstraint(
                condition=Q(unit_cost_input__gte=0),
                name="purchase_item_unit_cost_input_gte_0",
            ),
            models.CheckConstraint(
                condition=Q(new_cost_usd__gte=0),
                name="purchase_item_new_cost_usd_gte_0",
            ),
            models.CheckConstraint(
                condition=Q(subtotal_usd__gte=0),
                name="purchase_item_subtotal_usd_gte_0",
            ),
        ]

    def __str__(self) -> str:
        return f"{self.product_id} x {self.quantity} (factura {self.invoice_id})"
