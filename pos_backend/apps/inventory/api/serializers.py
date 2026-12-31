from decimal import Decimal

from drf_spectacular.utils import extend_schema_field
from rest_framework import serializers

from apps.inventory.models import (
    Category,
    InventoryMovement,
    InventorySettings,
    Product,
    PurchaseInvoice,
    PurchaseInvoiceItem,
    Subcategory,
)
from core.enums import Currency, MinimumStockSource, MovementType
from core.money import quantize_money


class CategorySerializer(serializers.ModelSerializer):
    branch = serializers.CharField(source="branch_id", read_only=True)

    class Meta:
        model = Category
        fields = ["id", "branch", "name", "icon", "active"]
        read_only_fields = fields


class CategoryCreateSerializer(serializers.Serializer):
    branch = serializers.CharField(max_length=20, required=False)
    name = serializers.CharField(max_length=100)
    icon = serializers.CharField(
        max_length=16, required=False, allow_blank=True, help_text="Emoji; vacío para automático."
    )


class CategoryUpdateSerializer(serializers.Serializer):
    branch = serializers.CharField(max_length=20, required=False)
    name = serializers.CharField(max_length=100, required=False)
    icon = serializers.CharField(max_length=16, required=False, allow_blank=True)
    active = serializers.BooleanField(required=False)


class SubcategorySerializer(serializers.ModelSerializer):
    category = serializers.IntegerField(source="category_id", read_only=True)
    branch = serializers.CharField(source="category.branch_id", read_only=True)

    class Meta:
        model = Subcategory
        fields = ["id", "branch", "category", "name", "active"]
        read_only_fields = fields


class SubcategoryCreateSerializer(serializers.Serializer):
    branch = serializers.CharField(max_length=20, required=False)
    category = serializers.IntegerField(min_value=1)
    name = serializers.CharField(max_length=100)


class SubcategoryUpdateSerializer(serializers.Serializer):
    branch = serializers.CharField(max_length=20, required=False)
    name = serializers.CharField(max_length=100, required=False)
    active = serializers.BooleanField(required=False)


class SubcategoryListQuerySerializer(serializers.Serializer):
    branch = serializers.CharField(max_length=20, required=False)
    category = serializers.IntegerField(min_value=1, required=False)


class ProductSerializer(serializers.ModelSerializer):
    branch = serializers.CharField(source="branch_id", read_only=True)
    # La categoría viaja como su id; el nombre va aparte para no pedirla otra vez.
    category = serializers.IntegerField(source="category_id", min_value=1)
    category_name = serializers.CharField(source="category.name", read_only=True)
    category_icon = serializers.CharField(source="category.icon", read_only=True)
    # Opcional: `null` deja el producto sin subcategoría.
    subcategory = serializers.IntegerField(
        source="subcategory_id", min_value=1, required=False, allow_null=True
    )
    subcategory_name = serializers.CharField(
        source="subcategory.name", read_only=True, allow_null=True
    )

    class Meta:
        model = Product
        fields = [
            "id",
            "branch",
            "name",
            "category",
            "category_name",
            "category_icon",
            "subcategory",
            "subcategory_name",
            "unit_of_measure",
            "cost_price_usd",
            "sale_price_usd",
            "active",
        ]
        read_only_fields = ["id", "branch", "active"]


class ProductListQuerySerializer(serializers.Serializer):
    branch = serializers.CharField(max_length=20, required=False)
    category = serializers.IntegerField(min_value=1, required=False)
    subcategory = serializers.IntegerField(min_value=1, required=False)


class InventorySettingsSerializer(serializers.ModelSerializer):
    branch = serializers.CharField(source="branch_id", read_only=True)

    class Meta:
        model = InventorySettings
        fields = ["branch", "minimum_stock_mode"]
        read_only_fields = ["branch"]


class InventorySettingsUpdateSerializer(serializers.Serializer):
    branch = serializers.CharField(max_length=20, required=False)
    minimum_stock_mode = serializers.ChoiceField(
        choices=InventorySettings._meta.get_field("minimum_stock_mode").choices,
        required=False,
    )


class BranchInventorySerializer(serializers.Serializer):
    id = serializers.IntegerField(read_only=True)
    product = serializers.IntegerField(source="product_id", read_only=True)
    product_name = serializers.CharField(read_only=True)
    branch = serializers.CharField(read_only=True)
    current_stock = serializers.DecimalField(max_digits=12, decimal_places=3, read_only=True)
    # Stock mínimo efectivo que dispara la alerta (dinámico o manual según configuración).
    minimum_stock = serializers.DecimalField(max_digits=12, decimal_places=3, read_only=True)
    # Valor manual guardado en la sucursal (también sirve de respaldo sin ventas en 30 días).
    manual_minimum_stock = serializers.DecimalField(max_digits=12, decimal_places=3, read_only=True)
    minimum_stock_source = serializers.ChoiceField(
        choices=MinimumStockSource.choices, read_only=True
    )


class MinimumStockSerializer(serializers.Serializer):
    branch = serializers.CharField(max_length=20, required=False)
    minimum_stock = serializers.DecimalField(max_digits=12, decimal_places=3, min_value=0)


class InventoryMovementSerializer(serializers.ModelSerializer):
    branch = serializers.CharField(source="branch_id", read_only=True)

    class Meta:
        model = InventoryMovement
        fields = [
            "id",
            "product",
            "branch",
            "movement_type",
            "quantity",
            "stock_before",
            "stock_after",
            "user",
            "sale",
            "notes",
            "created_at",
        ]
        read_only_fields = fields


class InventoryMovementCreateSerializer(serializers.Serializer):
    """Entrada, merma o ajuste manual. Las ventas generan su Kardex solas."""

    product_id = serializers.IntegerField(min_value=1)
    branch = serializers.CharField(max_length=20, required=False)
    movement_type = serializers.ChoiceField(
        choices=[MovementType.ENTRY, MovementType.WASTE, MovementType.ADJUSTMENT]
    )
    quantity = serializers.DecimalField(
        max_digits=12,
        decimal_places=3,
        min_value=0,
        help_text="Cantidad que entra o se pierde. En un ADJUSTMENT es el stock contado.",
    )
    notes = serializers.CharField(max_length=255, required=False, allow_blank=True)


class PurchaseInvoiceItemSerializer(serializers.ModelSerializer):
    product_name = serializers.CharField(source="product.name", read_only=True)
    unit_of_measure = serializers.CharField(source="product.unit_of_measure", read_only=True)
    cost_diff_usd = serializers.SerializerMethodField()
    cost_diff_percent = serializers.SerializerMethodField()

    class Meta:
        model = PurchaseInvoiceItem
        fields = [
            "id",
            "product",
            "product_name",
            "unit_of_measure",
            "quantity",
            "unit_cost_input",
            "previous_cost_usd",
            "new_cost_usd",
            "cost_diff_usd",
            "cost_diff_percent",
            "subtotal_usd",
            "cost_updated",
            "previous_sale_price_usd",
            "new_sale_price_usd",
        ]
        read_only_fields = fields

    @extend_schema_field(serializers.DecimalField(max_digits=14, decimal_places=2))
    def get_cost_diff_usd(self, obj: PurchaseInvoiceItem) -> str:
        return str(quantize_money(obj.new_cost_usd - obj.previous_cost_usd))

    @extend_schema_field(serializers.DecimalField(max_digits=8, decimal_places=2, allow_null=True))
    def get_cost_diff_percent(self, obj: PurchaseInvoiceItem) -> str | None:
        if obj.previous_cost_usd <= 0:
            return None
        diff = obj.new_cost_usd - obj.previous_cost_usd
        pct = quantize_money(diff * Decimal("100") / obj.previous_cost_usd)
        return str(pct)


class PurchaseInvoiceSerializer(serializers.ModelSerializer):
    branch = serializers.CharField(source="branch_id", read_only=True)
    items = PurchaseInvoiceItemSerializer(many=True, read_only=True)

    class Meta:
        model = PurchaseInvoice
        fields = [
            "id",
            "branch",
            "supplier_name",
            "invoice_number",
            "invoice_date",
            "currency",
            "exchange_rate_used",
            "total_usd",
            "total_ves",
            "notes",
            "created_by",
            "created_at",
            "items",
        ]
        read_only_fields = fields


class PurchaseInvoiceItemCreateSerializer(serializers.Serializer):
    product_id = serializers.IntegerField(min_value=1)
    quantity = serializers.DecimalField(max_digits=12, decimal_places=3, min_value=Decimal("0.001"))
    unit_cost = serializers.DecimalField(max_digits=14, decimal_places=4, min_value=0)
    update_cost = serializers.BooleanField(required=False, default=True)
    new_sale_price_usd = serializers.DecimalField(
        max_digits=14, decimal_places=2, min_value=0, required=False, allow_null=True
    )


class PurchaseInvoiceCreateSerializer(serializers.Serializer):
    branch = serializers.CharField(max_length=20, required=False)
    supplier_name = serializers.CharField(max_length=150, required=False, allow_blank=True)
    invoice_number = serializers.CharField(max_length=60, required=False, allow_blank=True)
    invoice_date = serializers.DateField(required=False)
    currency = serializers.ChoiceField(choices=Currency.choices, default=Currency.USD)
    notes = serializers.CharField(max_length=255, required=False, allow_blank=True)
    items = PurchaseInvoiceItemCreateSerializer(many=True, allow_empty=False)
