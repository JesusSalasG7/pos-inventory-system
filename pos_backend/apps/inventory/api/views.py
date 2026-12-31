"""Vistas de catálogo, inventario y Kardex. Sin lógica de negocio ni ORM."""

from django.db.models import QuerySet
from django.utils import timezone
from django_filters.rest_framework import DjangoFilterBackend
from drf_spectacular.types import OpenApiTypes
from drf_spectacular.utils import OpenApiParameter, extend_schema
from rest_framework import status
from rest_framework.generics import GenericAPIView
from rest_framework.permissions import BasePermission
from rest_framework.request import Request
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.inventory.api.filters import InventoryMovementFilter
from apps.inventory.api.serializers import (
    BranchInventorySerializer,
    CategoryCreateSerializer,
    CategorySerializer,
    CategoryUpdateSerializer,
    InventoryMovementCreateSerializer,
    InventoryMovementSerializer,
    InventorySettingsSerializer,
    InventorySettingsUpdateSerializer,
    MinimumStockSerializer,
    ProductListQuerySerializer,
    ProductSerializer,
    PurchaseInvoiceCreateSerializer,
    PurchaseInvoiceSerializer,
    SubcategoryCreateSerializer,
    SubcategoryListQuerySerializer,
    SubcategorySerializer,
    SubcategoryUpdateSerializer,
)
from apps.inventory.domain.dtos import CreatePurchaseInvoiceInput, PurchaseInvoiceItemInput
from apps.inventory.models import InventoryMovement
from apps.inventory.services import (
    category_service,
    inventory_settings_service,
    product_service,
    purchase_invoice_service,
    stock_service,
    subcategory_service,
)
from core.branch_scope import can_access_branch, resolve_branch
from core.exceptions import BranchAccessDeniedError
from core.permissions import HasBranchAccess, IsManager, IsSupervisorOrManager
from core.query_params import is_true

BRANCH_PARAMETER = OpenApiParameter(
    "branch",
    OpenApiTypes.STR,
    description="Código de la sucursal. Por defecto, la asignada al usuario.",
)


def _requested_branch(request: Request, explicit: str | None = None) -> str | None:
    if explicit:
        return explicit
    if isinstance(request.data, dict):
        body_branch = request.data.get("branch")
        if body_branch:
            return str(body_branch)
    return request.query_params.get("branch")


class ReadSupervisorWriteManagerMixin:
    """Lectura para SUPERVISOR y MANAGER; escritura solo para MANAGER."""

    def get_permissions(self) -> list[BasePermission]:
        if self.request.method == "GET":
            return [IsSupervisorOrManager(), HasBranchAccess()]
        return [IsManager(), HasBranchAccess()]


class CategoryListCreateView(ReadSupervisorWriteManagerMixin, GenericAPIView):
    serializer_class = CategorySerializer
    filter_backends = []

    @extend_schema(
        operation_id="categories_list",
        parameters=[
            BRANCH_PARAMETER,
            OpenApiParameter("active", OpenApiTypes.BOOL, description="Solo categorías activas."),
        ],
        responses=CategorySerializer(many=True),
        tags=["categories"],
    )
    def get(self, request: Request) -> Response:
        """Categorías del catálogo de la sucursal, ordenadas por nombre."""
        branch = resolve_branch(request.user, request.query_params.get("branch"))
        categories = category_service.list_categories(
            branch, only_active=is_true(request.query_params.get("active"))
        )
        page = self.paginate_queryset(categories)
        return self.get_paginated_response(CategorySerializer(page, many=True).data)

    @extend_schema(
        operation_id="categories_create",
        request=CategoryCreateSerializer,
        responses={201: CategorySerializer},
        tags=["categories"],
    )
    def post(self, request: Request) -> Response:
        """Crea una categoría activa en la sucursal."""
        serializer = CategoryCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        data = dict(serializer.validated_data)
        branch = resolve_branch(request.user, _requested_branch(request, data.pop("branch", None)))
        category = category_service.create_category(branch=branch, **data)
        return Response(CategorySerializer(category).data, status=status.HTTP_201_CREATED)


class CategoryDetailView(ReadSupervisorWriteManagerMixin, APIView):
    @extend_schema(
        operation_id="categories_retrieve",
        parameters=[BRANCH_PARAMETER],
        responses=CategorySerializer,
        tags=["categories"],
    )
    def get(self, request: Request, id: int) -> Response:
        branch = resolve_branch(request.user, request.query_params.get("branch"))
        return Response(CategorySerializer(category_service.get_category(id, branch=branch)).data)

    @extend_schema(
        operation_id="categories_partial_update",
        request=CategoryUpdateSerializer,
        responses=CategorySerializer,
        tags=["categories"],
    )
    def patch(self, request: Request, id: int) -> Response:
        """Cambia el nombre, el sticker o activa/desactiva la categoría de la sucursal."""
        serializer = CategoryUpdateSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        data = dict(serializer.validated_data)
        branch = resolve_branch(request.user, _requested_branch(request, data.pop("branch", None)))
        category = category_service.update_category(id, branch=branch, **data)
        return Response(CategorySerializer(category).data)


class SubcategoryListCreateView(ReadSupervisorWriteManagerMixin, GenericAPIView):
    serializer_class = SubcategorySerializer
    filter_backends = []

    @extend_schema(
        operation_id="subcategories_list",
        parameters=[
            BRANCH_PARAMETER,
            OpenApiParameter(
                "active", OpenApiTypes.BOOL, description="Solo subcategorías activas."
            ),
            OpenApiParameter("category", OpenApiTypes.INT, description="Id de la categoría."),
        ],
        responses=SubcategorySerializer(many=True),
        tags=["subcategories"],
    )
    def get(self, request: Request) -> Response:
        """Subcategorías del catálogo de la sucursal, ordenadas por nombre."""
        query = SubcategoryListQuerySerializer(data=request.query_params)
        query.is_valid(raise_exception=True)
        branch = resolve_branch(request.user, query.validated_data.get("branch"))
        subcategories = subcategory_service.list_subcategories(
            branch,
            only_active=is_true(request.query_params.get("active")),
            category_id=query.validated_data.get("category"),
        )
        page = self.paginate_queryset(subcategories)
        return self.get_paginated_response(SubcategorySerializer(page, many=True).data)

    @extend_schema(
        operation_id="subcategories_create",
        request=SubcategoryCreateSerializer,
        responses={201: SubcategorySerializer},
        tags=["subcategories"],
    )
    def post(self, request: Request) -> Response:
        """Crea una subcategoría activa dentro de una categoría de la sucursal."""
        serializer = SubcategoryCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data
        branch = resolve_branch(request.user, _requested_branch(request, data.get("branch")))
        subcategory = subcategory_service.create_subcategory(
            branch=branch,
            category_id=data["category"],
            name=data["name"],
        )
        return Response(SubcategorySerializer(subcategory).data, status=status.HTTP_201_CREATED)


class SubcategoryDetailView(ReadSupervisorWriteManagerMixin, APIView):
    @extend_schema(
        operation_id="subcategories_retrieve",
        parameters=[BRANCH_PARAMETER],
        responses=SubcategorySerializer,
        tags=["subcategories"],
    )
    def get(self, request: Request, id: int) -> Response:
        branch = resolve_branch(request.user, request.query_params.get("branch"))
        return Response(
            SubcategorySerializer(subcategory_service.get_subcategory(id, branch=branch)).data
        )

    @extend_schema(
        operation_id="subcategories_partial_update",
        request=SubcategoryUpdateSerializer,
        responses=SubcategorySerializer,
        tags=["subcategories"],
    )
    def patch(self, request: Request, id: int) -> Response:
        """Cambia el nombre o activa/desactiva la subcategoría de la sucursal."""
        serializer = SubcategoryUpdateSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        data = dict(serializer.validated_data)
        branch = resolve_branch(request.user, _requested_branch(request, data.pop("branch", None)))
        subcategory = subcategory_service.update_subcategory(id, branch=branch, **data)
        return Response(SubcategorySerializer(subcategory).data)


class ProductListCreateView(ReadSupervisorWriteManagerMixin, GenericAPIView):
    serializer_class = ProductSerializer
    filter_backends = []

    @extend_schema(
        operation_id="products_list",
        parameters=[
            BRANCH_PARAMETER,
            OpenApiParameter("active", OpenApiTypes.BOOL, description="Solo productos activos."),
            OpenApiParameter("category", OpenApiTypes.INT, description="Id de la categoría."),
            OpenApiParameter("subcategory", OpenApiTypes.INT, description="Id de la subcategoría."),
            OpenApiParameter("search", OpenApiTypes.STR, description="Texto dentro del nombre."),
        ],
        responses=ProductSerializer(many=True),
        tags=["products"],
    )
    def get(self, request: Request) -> Response:
        """Catálogo de productos de la sucursal, ordenado por nombre."""
        params = request.query_params
        query = ProductListQuerySerializer(data=params)
        query.is_valid(raise_exception=True)
        branch = resolve_branch(request.user, query.validated_data.get("branch"))
        products = product_service.list_products(
            branch,
            only_active=is_true(params.get("active")),
            category_id=query.validated_data.get("category"),
            subcategory_id=query.validated_data.get("subcategory"),
            search=params.get("search"),
        )
        page = self.paginate_queryset(products)
        return self.get_paginated_response(ProductSerializer(page, many=True).data)

    @extend_schema(
        operation_id="products_create",
        parameters=[BRANCH_PARAMETER],
        request=ProductSerializer,
        responses={201: ProductSerializer},
        tags=["products"],
    )
    def post(self, request: Request) -> Response:
        """Crea un producto en la sucursal con stock inicial cero."""
        serializer = ProductSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        branch = resolve_branch(request.user, _requested_branch(request))
        product = product_service.create_product(branch=branch, **serializer.validated_data)
        return Response(ProductSerializer(product).data, status=status.HTTP_201_CREATED)


class ProductDetailView(ReadSupervisorWriteManagerMixin, APIView):
    @extend_schema(
        operation_id="products_retrieve",
        parameters=[BRANCH_PARAMETER],
        responses=ProductSerializer,
        tags=["products"],
    )
    def get(self, request: Request, id: int) -> Response:
        branch = resolve_branch(request.user, request.query_params.get("branch"))
        return Response(ProductSerializer(product_service.get_product(id, branch=branch)).data)

    @extend_schema(
        operation_id="products_partial_update",
        parameters=[BRANCH_PARAMETER],
        request=ProductSerializer,
        responses=ProductSerializer,
        tags=["products"],
    )
    def patch(self, request: Request, id: int) -> Response:
        """Actualiza los campos enviados en el producto de la sucursal."""
        serializer = ProductSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        branch = resolve_branch(request.user, _requested_branch(request))
        product = product_service.update_product(id, branch=branch, **serializer.validated_data)
        return Response(ProductSerializer(product).data)


class ProductToggleActiveView(APIView):
    permission_classes = [IsManager, HasBranchAccess]

    @extend_schema(
        operation_id="products_toggle_active",
        parameters=[BRANCH_PARAMETER],
        request=None,
        responses=ProductSerializer,
        tags=["products"],
    )
    def post(self, request: Request, id: int) -> Response:
        """Activa o desactiva el producto de la sucursal."""
        branch = resolve_branch(request.user, _requested_branch(request))
        return Response(ProductSerializer(product_service.toggle_active(id, branch=branch)).data)


class InventorySettingsView(APIView):
    def get_permissions(self) -> list[BasePermission]:
        if self.request.method == "GET":
            return [IsSupervisorOrManager(), HasBranchAccess()]
        return [IsManager(), HasBranchAccess()]

    @extend_schema(
        operation_id="inventory_settings_retrieve",
        parameters=[BRANCH_PARAMETER],
        responses=InventorySettingsSerializer,
        tags=["inventory-settings"],
    )
    def get(self, request: Request) -> Response:
        """Modo vigente para calcular el stock mínimo en la sucursal."""
        branch = resolve_branch(request.user, request.query_params.get("branch"))
        return Response(
            InventorySettingsSerializer(inventory_settings_service.get_settings(branch)).data
        )

    @extend_schema(
        operation_id="inventory_settings_partial_update",
        request=InventorySettingsUpdateSerializer,
        responses=InventorySettingsSerializer,
        tags=["inventory-settings"],
    )
    def patch(self, request: Request) -> Response:
        """Cambia entre stock mínimo manual y dinámico en la sucursal."""
        serializer = InventorySettingsUpdateSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        data = dict(serializer.validated_data)
        branch = resolve_branch(request.user, _requested_branch(request, data.pop("branch", None)))
        settings = inventory_settings_service.update_settings(branch, **data)
        return Response(InventorySettingsSerializer(settings).data)


class BranchInventoryListView(GenericAPIView):
    permission_classes = [IsSupervisorOrManager, HasBranchAccess]
    serializer_class = BranchInventorySerializer
    filter_backends = []

    @extend_schema(
        operation_id="inventory_list",
        parameters=[BRANCH_PARAMETER],
        responses=BranchInventorySerializer(many=True),
        tags=["inventory"],
    )
    def get(self, request: Request) -> Response:
        """Existencias de la sucursal."""
        branch = resolve_branch(request.user, request.query_params.get("branch"))
        page = self.paginate_queryset(stock_service.get_branch_inventory(branch))
        snapshots = stock_service.with_effective_minimums(branch, page)
        return self.get_paginated_response(BranchInventorySerializer(snapshots, many=True).data)


class LowStockListView(GenericAPIView):
    permission_classes = [IsSupervisorOrManager, HasBranchAccess]
    serializer_class = BranchInventorySerializer
    filter_backends = []

    @extend_schema(
        operation_id="inventory_low_stock",
        parameters=[BRANCH_PARAMETER],
        responses=BranchInventorySerializer(many=True),
        tags=["inventory"],
    )
    def get(self, request: Request) -> Response:
        """Productos activos con stock en o por debajo del mínimo."""
        branch = resolve_branch(request.user, request.query_params.get("branch"))
        page = self.paginate_queryset(stock_service.get_low_stock(branch))
        snapshots = stock_service.with_effective_minimums(branch, page)
        return self.get_paginated_response(BranchInventorySerializer(snapshots, many=True).data)


class MinimumStockView(APIView):
    permission_classes = [IsManager, HasBranchAccess]

    @extend_schema(
        operation_id="inventory_set_minimum_stock",
        request=MinimumStockSerializer,
        responses=BranchInventorySerializer,
        tags=["inventory"],
    )
    def patch(self, request: Request, product_id: int) -> Response:
        """Define el stock mínimo manual (y respaldo dinámico) del producto en la sucursal."""
        serializer = MinimumStockSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        branch = resolve_branch(request.user, serializer.validated_data.get("branch"))
        inventory = stock_service.set_minimum_stock(
            branch, product_id, serializer.validated_data["minimum_stock"]
        )
        snapshot = stock_service.with_effective_minimums(branch, [inventory])[0]
        return Response(BranchInventorySerializer(snapshot).data)


class InventoryMovementListCreateView(GenericAPIView):
    permission_classes = [IsSupervisorOrManager, HasBranchAccess]
    serializer_class = InventoryMovementSerializer
    filter_backends = [DjangoFilterBackend]
    filterset_class = InventoryMovementFilter

    def get_queryset(self) -> QuerySet[InventoryMovement]:
        if getattr(self, "swagger_fake_view", False):
            # Al generar el esquema OpenAPI no hay usuario; drf-spectacular solo
            # necesita el modelo del queryset para documentar los filtros.
            return stock_service.list_movements("")
        branch = resolve_branch(self.request.user, self.request.query_params.get("branch"))
        return stock_service.list_movements(branch)

    @extend_schema(
        operation_id="inventory_movements_list",
        responses=InventoryMovementSerializer(many=True),
        tags=["inventory"],
    )
    def get(self, request: Request) -> Response:
        """Kardex de la sucursal, del movimiento más reciente al más antiguo."""
        page = self.paginate_queryset(self.filter_queryset(self.get_queryset()))
        return self.get_paginated_response(InventoryMovementSerializer(page, many=True).data)

    @extend_schema(
        operation_id="inventory_movements_create",
        request=InventoryMovementCreateSerializer,
        responses={201: InventoryMovementSerializer, 204: None},
        tags=["inventory"],
    )
    def post(self, request: Request) -> Response:
        """Registra una entrada, merma o ajuste.

        Responde 204 si un ajuste coincide con el stock actual y no cambia nada.
        """
        serializer = InventoryMovementCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data
        movement = stock_service.register_manual_movement(
            movement_type=data["movement_type"],
            branch=resolve_branch(request.user, data.get("branch")),
            product_id=data["product_id"],
            quantity=data["quantity"],
            user=request.user,
            notes=data.get("notes", ""),
        )
        if movement is None:
            return Response(status=status.HTTP_204_NO_CONTENT)
        return Response(InventoryMovementSerializer(movement).data, status=status.HTTP_201_CREATED)


class PurchaseInvoiceListCreateView(GenericAPIView):
    permission_classes = [IsManager, HasBranchAccess]
    serializer_class = PurchaseInvoiceSerializer
    filter_backends = []

    @extend_schema(
        operation_id="purchase_invoices_list",
        parameters=[BRANCH_PARAMETER],
        responses=PurchaseInvoiceSerializer(many=True),
        tags=["purchase-invoices"],
    )
    def get(self, request: Request) -> Response:
        """Facturas de compra registradas en la sucursal (solo MANAGER)."""
        branch = resolve_branch(request.user, request.query_params.get("branch"))
        page = self.paginate_queryset(purchase_invoice_service.list_invoices(branch))
        return self.get_paginated_response(PurchaseInvoiceSerializer(page, many=True).data)

    @extend_schema(
        operation_id="purchase_invoices_create",
        request=PurchaseInvoiceCreateSerializer,
        responses={201: PurchaseInvoiceSerializer},
        tags=["purchase-invoices"],
    )
    def post(self, request: Request) -> Response:
        """Registra una factura de compra, suma stock al Kardex y actualiza precios."""
        serializer = PurchaseInvoiceCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data
        branch = resolve_branch(request.user, data.get("branch"))
        items = tuple(
            PurchaseInvoiceItemInput(
                product_id=item["product_id"],
                quantity=item["quantity"],
                unit_cost=item["unit_cost"],
                update_cost=item.get("update_cost", True),
                new_sale_price_usd=item.get("new_sale_price_usd"),
            )
            for item in data["items"]
        )
        invoice = purchase_invoice_service.create_invoice(
            CreatePurchaseInvoiceInput(
                branch=branch,
                currency=data["currency"],
                invoice_date=data.get("invoice_date") or timezone.localdate(),
                items=items,
                supplier_name=data.get("supplier_name", ""),
                invoice_number=data.get("invoice_number", ""),
                notes=data.get("notes", ""),
            ),
            user=request.user,
        )
        return Response(PurchaseInvoiceSerializer(invoice).data, status=status.HTTP_201_CREATED)


class PurchaseInvoiceDetailView(APIView):
    permission_classes = [IsManager]

    @extend_schema(
        operation_id="purchase_invoices_retrieve",
        responses=PurchaseInvoiceSerializer,
        tags=["purchase-invoices"],
    )
    def get(self, request: Request, id: int) -> Response:
        """Detalle de una factura de compra con sus líneas y variación de costos."""
        invoice = purchase_invoice_service.get_invoice(id)
        if not can_access_branch(request.user, invoice.branch_id):
            raise BranchAccessDeniedError(
                meta={
                    "requested_branch": invoice.branch_id,
                    "assigned_branch": request.user.assigned_branch_id,
                }
            )
        return Response(PurchaseInvoiceSerializer(invoice).data)
