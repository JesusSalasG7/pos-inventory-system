"""Acceso a datos de las categorías del catálogo de una sucursal."""

from django.db.models import QuerySet

from apps.inventory.models import Category


def list_categories(branch: str, *, only_active: bool = False) -> QuerySet[Category]:
    """Lista las categorías de la sucursal ordenadas por nombre."""
    queryset = Category.objects.filter(branch_id=branch).order_by("name", "id")
    if only_active:
        queryset = queryset.filter(active=True)
    return queryset


def get_by_id(category_id: int, *, branch: str | None = None) -> Category | None:
    """Devuelve la categoría (filtrada por sucursal si se indica) o None si no existe."""
    queryset = Category.objects.filter(pk=category_id)
    if branch is not None:
        queryset = queryset.filter(branch_id=branch)
    return queryset.first()


def exists_by_name(branch: str, name: str, *, exclude_id: int | None = None) -> bool:
    """Indica si ya hay una categoría con ese nombre en la sucursal, sin distinguir mayúsculas."""
    queryset = Category.objects.filter(branch_id=branch, name__iexact=name)
    if exclude_id is not None:
        queryset = queryset.exclude(pk=exclude_id)
    return queryset.exists()


def create(*, branch: str, name: str, icon: str = "") -> Category:
    """Inserta una categoría activa en la sucursal."""
    return Category.objects.create(branch_id=branch, name=name, icon=icon)


def update(category: Category, **fields: object) -> Category:
    """Actualiza solo los campos indicados usando `update_fields`."""
    for field, value in fields.items():
        setattr(category, field, value)
    category.save(update_fields=[*fields, "updated_at"])
    return category
