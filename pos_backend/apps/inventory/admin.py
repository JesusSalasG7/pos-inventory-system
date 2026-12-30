from django.contrib import admin
from django.http import HttpRequest

from apps.inventory.models import (
    BranchInventory,
    Category,
    InventoryMovement,
    InventorySettings,
    Product,
    PurchaseInvoice,
    PurchaseInvoiceItem,
    Subcategory,
)


@admin.register(Category)
class CategoryAdmin(admin.ModelAdmin):
    list_display = ("name", "icon", "active")
    list_filter = ("active",)
    search_fields = ("name",)

    # Las categorías no se borran: se desactivan.
    def has_delete_permission(self, request: HttpRequest, obj: object = None) -> bool:
        return False


@admin.register(Subcategory)
class SubcategoryAdmin(admin.ModelAdmin):
    list_display = ("name", "category", "active")
    list_filter = ("category", "active")
    search_fields = ("name",)

    # Las subcategorías no se borran: se desactivan.
    def has_delete_permission(self, request: HttpRequest, obj: object = None) -> bool:
        return False


@admin.register(Product)
class ProductAdmin(admin.ModelAdmin):
    list_display = (
        "name",
        "category",
        "subcategory",
        "unit_of_measure",
        "cost_price_usd",
        "sale_price_usd",
        "active",
    )
    list_filter = ("category", "unit_of_measure", "active")
    search_fields = ("name",)


@admin.register(BranchInventory)
class BranchInventoryAdmin(admin.ModelAdmin):
    list_display = ("product", "branch", "current_stock", "minimum_stock")
    list_filter = ("branch",)
    search_fields = ("product__name",)
    # El stock solo cambia a través de stock_service, nunca desde el admin.
    readonly_fields = ("current_stock",)


@admin.register(InventorySettings)
class InventorySettingsAdmin(admin.ModelAdmin):
    list_display = ("minimum_stock_mode", "updated_at")

    def has_add_permission(self, request: HttpRequest) -> bool:
        return not InventorySettings.objects.exists()

    def has_delete_permission(self, request: HttpRequest, obj: object = None) -> bool:
        return False


class PurchaseInvoiceItemInline(admin.TabularInline):
    model = PurchaseInvoiceItem
    extra = 0
    can_delete = False
    readonly_fields = (
        "product",
        "quantity",
        "unit_cost_input",
        "previous_cost_usd",
        "new_cost_usd",
        "subtotal_usd",
        "cost_updated",
        "previous_sale_price_usd",
        "new_sale_price_usd",
    )


@admin.register(PurchaseInvoice)
class PurchaseInvoiceAdmin(admin.ModelAdmin):
    """Las facturas de compra son históricas: solo lectura desde el admin."""

    list_display = (
        "id",
        "invoice_date",
        "invoice_number",
        "supplier_name",
        "branch",
        "currency",
        "total_usd",
        "created_by",
    )
    list_filter = ("branch", "currency")
    search_fields = ("invoice_number", "supplier_name")
    date_hierarchy = "invoice_date"
    inlines = (PurchaseInvoiceItemInline,)

    def has_add_permission(self, request: HttpRequest) -> bool:
        return False

    def has_change_permission(self, request: HttpRequest, obj: object = None) -> bool:
        return False

    def has_delete_permission(self, request: HttpRequest, obj: object = None) -> bool:
        return False


@admin.register(InventoryMovement)
class InventoryMovementAdmin(admin.ModelAdmin):
    """El Kardex es de solo lectura: no se crea, edita ni borra desde el admin."""

    list_display = (
        "created_at",
        "product",
        "branch",
        "movement_type",
        "quantity",
        "stock_before",
        "stock_after",
        "user",
    )
    list_filter = ("branch", "movement_type")
    search_fields = ("product__name",)
    date_hierarchy = "created_at"

    def has_add_permission(self, request: HttpRequest) -> bool:
        return False

    def has_change_permission(self, request: HttpRequest, obj: object = None) -> bool:
        return False

    def has_delete_permission(self, request: HttpRequest, obj: object = None) -> bool:
        return False
