"""Reglas de negocio del catálogo de productos de cada sucursal."""

from collections.abc import Iterable
from decimal import Decimal

from django.db import transaction
from django.db.models import QuerySet

from apps.inventory.models import Product
from apps.inventory.repositories import branch_inventory_repository, product_repository
from apps.inventory.services import category_service, subcategory_service
from core.enums import UnitOfMeasure
from core.exceptions import DomainError, InactiveProductError, NotFoundError

EDITABLE_FIELDS = frozenset(
    {
        "name",
        "category_id",
        "subcategory_id",
        "unit_of_measure",
        "cost_price_usd",
        "sale_price_usd",
    }
)
PRICE_FIELDS = ("cost_price_usd", "sale_price_usd")


def list_products(
    branch: str,
    *,
    only_active: bool = False,
    category_id: int | None = None,
    subcategory_id: int | None = None,
    search: str | None = None,
) -> QuerySet[Product]:
    """Lista el catálogo de la sucursal aplicando los filtros recibidos."""
    return product_repository.list_products(
        branch,
        only_active=only_active,
        category_id=category_id,
        subcategory_id=subcategory_id,
        search=search,
    )


def get_product(product_id: int, *, branch: str) -> Product:
    """Devuelve el producto de la sucursal o lanza NotFoundError `product_not_found` (404)."""
    product = product_repository.get_by_id(product_id, branch=branch)
    if product is None:
        raise NotFoundError(
            "El producto no existe.",
            code="product_not_found",
            meta={"product_id": product_id, "branch": branch},
        )
    return product


def get_active_products(branch: str, product_ids: Iterable[int]) -> dict[int, Product]:
    """Devuelve los productos activos de la sucursal indexados por id.

    Si falta alguno de los ids solicitados (no existe en la sucursal o está
    inactivo) lanza InactiveProductError con los ids faltantes en `meta`.
    """
    requested = set(product_ids)
    products = product_repository.get_active_by_ids(branch, requested)
    missing = sorted(requested - products.keys())
    if missing:
        raise InactiveProductError(meta={"product_ids": missing})
    return products


def create_product(
    *,
    branch: str,
    name: str,
    category_id: int,
    unit_of_measure: UnitOfMeasure,
    cost_price_usd: Decimal,
    sale_price_usd: Decimal,
    subcategory_id: int | None = None,
) -> Product:
    """Crea un producto dentro de una sucursal con su fila de inventario en cero."""
    name = _clean_name(branch, name)
    category_service.require_active(category_id, branch=branch)
    if subcategory_id is not None:
        subcategory_service.require_active_in_category(subcategory_id, category_id, branch=branch)
    _require_non_negative_prices(cost_price_usd=cost_price_usd, sale_price_usd=sale_price_usd)

    with transaction.atomic():
        product = product_repository.create(
            branch=branch,
            name=name,
            category_id=category_id,
            subcategory_id=subcategory_id,
            unit_of_measure=unit_of_measure,
            cost_price_usd=cost_price_usd,
            sale_price_usd=sale_price_usd,
        )
        branch_inventory_repository.create_for_branches(product, [branch])
    return product


def update_product(product_id: int, *, branch: str, **fields: object) -> Product:
    """Actualiza datos del producto de la sucursal. No afecta ventas pasadas ni otras sedes."""
    unknown = fields.keys() - EDITABLE_FIELDS
    if unknown:
        raise ValueError(f"Campos no editables: {sorted(unknown)}")

    product = get_product(product_id, branch=branch)
    if "name" in fields:
        fields["name"] = _clean_name(branch, str(fields["name"]), exclude_id=product.pk)
    # Un producto puede conservar una categoría desactivada, pero no pasar a una.
    if "category_id" in fields and fields["category_id"] != product.category_id:
        category_service.require_active(int(fields["category_id"]), branch=branch)
    _resolve_subcategory(product, fields)
    _require_non_negative_prices(**{f: fields[f] for f in PRICE_FIELDS if f in fields})
    if not fields:
        return product
    return product_repository.update(product, **fields)


def toggle_active(product_id: int, *, branch: str) -> Product:
    """Invierte el estado activo/inactivo del producto de la sucursal."""
    product = get_product(product_id, branch=branch)
    return product_repository.set_active(product, not product.active)


def _resolve_subcategory(product: Product, fields: dict[str, object]) -> None:
    """Deja en `fields` una subcategoría coherente con la categoría y sucursal del producto."""
    category_id = int(fields.get("category_id", product.category_id))
    category_changed = category_id != product.category_id
    if "subcategory_id" not in fields:
        if category_changed and product.subcategory_id is not None:
            fields["subcategory_id"] = None
        return
    subcategory_id = fields["subcategory_id"]
    if subcategory_id is None:
        return
    if category_changed or subcategory_id != product.subcategory_id:
        subcategory_service.require_active_in_category(
            int(subcategory_id), category_id, branch=product.branch_id
        )


def _clean_name(branch: str, name: str, *, exclude_id: int | None = None) -> str:
    name = name.strip()
    if not name:
        raise DomainError(
            "El nombre del producto es obligatorio.", code="invalid_name", status_code=422
        )
    if product_repository.exists_by_name(branch, name, exclude_id=exclude_id):
        raise DomainError(
            "Ya existe un producto con ese nombre.",
            code="product_name_taken",
            status_code=409,
            meta={"name": name},
        )
    return name


def _require_non_negative_prices(**prices: Decimal) -> None:
    for field, value in prices.items():
        if value < 0:
            raise DomainError(
                "El precio no puede ser negativo.",
                code="invalid_price",
                status_code=422,
                meta={"field": field, "value": str(value)},
            )
