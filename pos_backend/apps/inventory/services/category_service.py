"""Reglas de negocio de las categorías del catálogo de cada sucursal."""

from django.db import IntegrityError, transaction
from django.db.models import QuerySet

from apps.inventory.models import Category
from apps.inventory.repositories import category_repository
from core.exceptions import DomainError, NotFoundError

EDITABLE_FIELDS = frozenset({"name", "icon", "active"})


def list_categories(branch: str, *, only_active: bool = False) -> QuerySet[Category]:
    """Lista las categorías de la sucursal ordenadas por nombre."""
    return category_repository.list_categories(branch, only_active=only_active)


def get_category(category_id: int, *, branch: str) -> Category:
    """Devuelve la categoría de la sucursal o lanza NotFoundError `category_not_found` (404)."""
    category = category_repository.get_by_id(category_id, branch=branch)
    if category is None:
        raise NotFoundError(
            "La categoría no existe.",
            code="category_not_found",
            meta={"category_id": category_id, "branch": branch},
        )
    return category


def require_active(category_id: int, *, branch: str) -> Category:
    """Devuelve la categoría si pertenece a la sucursal y admite productos nuevos.

    Lanza `category_not_found` (404) si no existe en la sucursal e
    `inactive_category` (422) si está desactivada.
    """
    category = get_category(category_id, branch=branch)
    if not category.active:
        raise DomainError(
            "La categoría está inactiva.",
            code="inactive_category",
            status_code=422,
            meta={"category_id": category_id},
        )
    return category


def create_category(*, branch: str, name: str, icon: str = "") -> Category:
    """Crea una categoría activa en la sucursal. El nombre no se repite en la misma sede."""
    name = _clean_name(branch, name)
    try:
        with transaction.atomic():
            return category_repository.create(branch=branch, name=name, icon=icon.strip())
    except IntegrityError as exc:
        raise _name_taken(name) from exc


def update_category(category_id: int, *, branch: str, **fields: object) -> Category:
    """Cambia el nombre, el sticker o el estado de la categoría de la sucursal."""
    unknown = fields.keys() - EDITABLE_FIELDS
    if unknown:
        raise ValueError(f"Campos no editables: {sorted(unknown)}")

    category = get_category(category_id, branch=branch)
    if "name" in fields:
        fields["name"] = _clean_name(branch, str(fields["name"]), exclude_id=category.pk)
    if "icon" in fields:
        fields["icon"] = str(fields["icon"]).strip()
    if not fields:
        return category
    try:
        with transaction.atomic():
            return category_repository.update(category, **fields)
    except IntegrityError as exc:
        raise _name_taken(str(fields.get("name", category.name))) from exc


def _clean_name(branch: str, name: str, *, exclude_id: int | None = None) -> str:
    name = name.strip()
    if not name:
        raise DomainError(
            "El nombre de la categoría es obligatorio.",
            code="invalid_category_name",
            status_code=422,
        )
    if category_repository.exists_by_name(branch, name, exclude_id=exclude_id):
        raise _name_taken(name)
    return name


def _name_taken(name: str) -> DomainError:
    return DomainError(
        "Ya existe una categoría con ese nombre.",
        code="category_name_taken",
        status_code=409,
        meta={"name": name},
    )
