"""Reglas de negocio de los clientes a crédito de cada sucursal."""

from django.db import IntegrityError, transaction
from django.db.models import QuerySet
from django.utils import timezone

from apps.auth.models import User
from apps.credits.models import Customer
from apps.credits.repositories import customer_repository
from core.branch_scope import resolve_branch
from core.exceptions import DomainError, NotFoundError

EDITABLE_FIELDS = frozenset({"name", "tax_id", "phone", "credit_days", "active"})
MAX_CREDIT_DAYS = 365


def list_customers(
    user: User,
    *,
    branch: str | None = None,
    search: str | None = None,
    only_active: bool = False,
    with_debt: bool = False,
) -> QuerySet[Customer]:
    """Lista clientes de la sucursal resuelta con `resolve_branch` y sus saldos."""
    resolved = resolve_branch(user, branch)
    return customer_repository.list_customers(
        branch=resolved,
        today=timezone.localdate(),
        search=(search or "").strip() or None,
        only_active=only_active,
        with_debt=with_debt,
    )


def get_customer(customer_id: int, user: User, *, branch: str | None = None) -> Customer:
    """Devuelve el cliente de la sucursal con sus saldos o lanza `customer_not_found` (404)."""
    resolved = resolve_branch(user, branch)
    customer = customer_repository.get_with_balance(
        customer_id, branch=resolved, today=timezone.localdate()
    )
    if customer is None:
        raise _not_found(customer_id)
    return customer


def require_active(customer_id: int, *, branch: str) -> Customer:
    """Devuelve el cliente si pertenece a la sucursal y admite ventas a crédito."""
    customer = customer_repository.get_by_id(customer_id, branch=branch)
    if customer is None:
        raise _not_found(customer_id)
    if not customer.active:
        raise DomainError(
            "El cliente está inactivo.",
            code="inactive_customer",
            status_code=422,
            meta={"customer_id": customer_id},
        )
    return customer


def create_customer(
    *,
    user: User,
    branch: str,
    name: str,
    tax_id: str = "",
    phone: str = "",
    credit_days: int = 7,
) -> Customer:
    """Crea un cliente activo en la sucursal. La cédula/RIF no se repite en la misma sede."""
    name = _clean_name(name)
    tax_id = _clean_tax_id(branch, tax_id)
    validate_credit_days(credit_days)
    try:
        with transaction.atomic():
            customer = customer_repository.create(
                branch=branch,
                name=name,
                tax_id=tax_id,
                phone=phone.strip(),
                credit_days=credit_days,
                created_by=user,
            )
    except IntegrityError as exc:
        raise _tax_id_taken(tax_id) from exc
    return get_customer(customer.pk, user, branch=branch)


def update_customer(
    customer_id: int, user: User, *, branch: str | None = None, **fields: object
) -> Customer:
    """Cambia los datos del cliente de la sucursal. Nunca se borra: se desactiva con `active`."""
    unknown = fields.keys() - EDITABLE_FIELDS
    if unknown:
        raise ValueError(f"Campos no editables: {sorted(unknown)}")

    resolved = resolve_branch(user, branch)
    customer = customer_repository.get_by_id(customer_id, branch=resolved)
    if customer is None:
        raise _not_found(customer_id)
    if "name" in fields:
        fields["name"] = _clean_name(str(fields["name"]))
    if "tax_id" in fields:
        fields["tax_id"] = _clean_tax_id(resolved, str(fields["tax_id"]), exclude_id=customer.pk)
    if "phone" in fields:
        fields["phone"] = str(fields["phone"]).strip()
    if "credit_days" in fields:
        validate_credit_days(int(fields["credit_days"]))
    if fields:
        try:
            with transaction.atomic():
                customer_repository.update(customer, **fields)
        except IntegrityError as exc:
            raise _tax_id_taken(str(fields.get("tax_id", customer.tax_id))) from exc
    return get_customer(customer.pk, user, branch=resolved)


def validate_credit_days(days: int) -> None:
    """El plazo de un crédito va de 0 (vence hoy) a `MAX_CREDIT_DAYS` días."""
    if not 0 <= days <= MAX_CREDIT_DAYS:
        raise DomainError(
            f"El plazo debe estar entre 0 y {MAX_CREDIT_DAYS} días.",
            code="invalid_credit_days",
            status_code=422,
            meta={"credit_days": days, "max_credit_days": MAX_CREDIT_DAYS},
        )


def scope_branch(user: User, branch: str | None) -> str:
    """Resuelve estrictamente la sucursal de la consulta."""
    return resolve_branch(user, branch)


def _clean_name(name: str) -> str:
    name = name.strip()
    if not name:
        raise DomainError(
            "El nombre del cliente es obligatorio.",
            code="invalid_customer_name",
            status_code=422,
        )
    return name


def _clean_tax_id(branch: str, tax_id: str, *, exclude_id: int | None = None) -> str:
    tax_id = tax_id.strip().upper()
    if tax_id and customer_repository.exists_by_tax_id(branch, tax_id, exclude_id=exclude_id):
        raise _tax_id_taken(tax_id)
    return tax_id


def _tax_id_taken(tax_id: str) -> DomainError:
    return DomainError(
        "Ya existe un cliente con esa cédula o RIF.",
        code="customer_tax_id_taken",
        status_code=409,
        meta={"tax_id": tax_id},
    )


def _not_found(customer_id: int) -> NotFoundError:
    return NotFoundError(
        "El cliente no existe.", code="customer_not_found", meta={"customer_id": customer_id}
    )
