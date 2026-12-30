"""Tests de anulación (eliminación lógica) de ventas del día actual."""

from datetime import timedelta
from decimal import Decimal

import pytest
from django.utils import timezone
from rest_framework.test import APIClient

from apps.auth.models import User
from apps.cash_sessions.models import CashSession
from apps.cash_sessions.services import cash_count_service, cash_session_service
from apps.credits.domain.dtos import CreditPaymentInput
from apps.credits.models import Credit
from apps.credits.services import credit_service, customer_service
from apps.inventory.models import BranchInventory, InventoryMovement
from apps.sales.domain.dtos import CreateSaleInput, PaymentInput, SaleItemInput
from apps.sales.models import Sale
from apps.sales.repositories import sales_stats_repository
from apps.sales.services import sale_service, sales_report_service
from core.enums import Currency, MovementType, PaymentMethod
from tests.factories import (
    LAS_AMERICAS,
    VILLA_LIBERTAD,
    BranchInventoryFactory,
    CashSessionFactory,
    CustomerFactory,
    ExchangeRateFactory,
    ProductFactory,
    UserFactory,
)

pytestmark = pytest.mark.django_db


def _stocked(price: str, stock: str = "10.000", branch: str = VILLA_LIBERTAD) -> BranchInventory:
    return BranchInventoryFactory(
        branch_id=branch,
        product=ProductFactory(sale_price_usd=Decimal(price)),
        current_stock=Decimal(stock),
    )


def _create_cash_sale(
    user: User, inventory: BranchInventory, quantity: str = "2.500", price: str = "4.00"
) -> Sale:
    total = (Decimal(quantity) * Decimal(price)).quantize(Decimal("0.01"))
    return sale_service.create_sale(
        CreateSaleInput(
            items=(SaleItemInput(inventory.product_id, Decimal(quantity)),),
            payments=(PaymentInput(PaymentMethod.CASH_USD, Currency.USD, total),),
        ),
        user,
    )


@pytest.fixture
def session(supervisor: User) -> CashSession:
    ExchangeRateFactory(usd_to_ves_rate=Decimal("150.0000"))
    return CashSessionFactory(user=supervisor)


def test_delete_today_sale_restores_stock_and_excludes_from_reports(
    supervisor: User, session: CashSession
) -> None:
    liquid = _stocked("4.00", stock="10.000")
    sale = _create_cash_sale(supervisor, liquid, quantity="2.500", price="4.00")
    liquid.refresh_from_db()
    assert liquid.current_stock == Decimal("7.500")

    client = APIClient()
    client.force_authenticate(supervisor)
    response = client.delete(f"/api/v1/sales/{sale.pk}/")

    assert response.status_code == 204
    sale.refresh_from_db()
    assert sale.cancelled_at is not None
    assert sale.cancelled_by_id == supervisor.pk

    liquid.refresh_from_db()
    assert liquid.current_stock == Decimal("10.000")
    restore_mov = InventoryMovement.objects.get(sale=sale, movement_type=MovementType.ADJUSTMENT)
    assert restore_mov.quantity == Decimal("2.500")
    assert restore_mov.stock_before == Decimal("7.500")
    assert restore_mov.stock_after == Decimal("10.000")
    assert restore_mov.user_id == supervisor.pk

    assert client.get("/api/v1/sales/").data["count"] == 0
    summary = client.get("/api/v1/sales/reports/summary/").data
    assert summary["sales_count"] == 0
    assert Decimal(summary["total_usd"]) == Decimal("0.00")
    assert Decimal(summary["total_ves"]) == Decimal("0.00")

    count = cash_count_service.build_summary(session)
    assert count.cash_sales_usd == Decimal("0.00")
    assert count.expected_cash_usd == session.opening_float

    report = sales_report_service.build_session_report(session.pk)
    assert report.sales_count == 0
    assert report.products == ()

    now = timezone.now()
    stats = sales_stats_repository.totals(
        branch=VILLA_LIBERTAD, start=now - timedelta(days=1), end=now + timedelta(days=1)
    )
    assert stats["sales_count"] == 0
    assert stats["units"] == Decimal("0.000")


def test_delete_sale_twice_returns_conflict_without_double_restore(
    supervisor: User, session: CashSession
) -> None:
    liquid = _stocked("4.00", stock="10.000")
    sale = _create_cash_sale(supervisor, liquid, quantity="2.000", price="4.00")

    client = APIClient()
    client.force_authenticate(supervisor)
    assert client.delete(f"/api/v1/sales/{sale.pk}/").status_code == 204
    second = client.delete(f"/api/v1/sales/{sale.pk}/")

    assert second.status_code == 409
    assert second.data["code"] == "sale_already_cancelled"
    liquid.refresh_from_db()
    assert liquid.current_stock == Decimal("10.000")


def test_delete_sale_from_previous_day_is_rejected(supervisor: User, session: CashSession) -> None:
    liquid = _stocked("4.00", stock="10.000")
    sale = _create_cash_sale(supervisor, liquid, quantity="1.000", price="4.00")
    Sale.objects.filter(pk=sale.pk).update(created_at=timezone.now() - timedelta(days=1))

    client = APIClient()
    client.force_authenticate(supervisor)
    response = client.delete(f"/api/v1/sales/{sale.pk}/")

    assert response.status_code == 422
    assert response.data["code"] == "sale_not_from_today"
    liquid.refresh_from_db()
    assert liquid.current_stock == Decimal("9.000")


def test_delete_sale_from_closed_session_is_rejected(
    supervisor: User, session: CashSession
) -> None:
    liquid = _stocked("4.00", stock="10.000")
    sale = _create_cash_sale(supervisor, liquid, quantity="1.000", price="4.00")
    cash_session_service.close_session(
        session_id=session.pk,
        user=supervisor,
        counted_amount_usd=Decimal("4.00"),
        counted_amount_ves=Decimal("0.00"),
    )

    client = APIClient()
    client.force_authenticate(supervisor)
    response = client.delete(f"/api/v1/sales/{sale.pk}/")

    assert response.status_code == 409
    assert response.data["code"] == "session_already_closed"
    liquid.refresh_from_db()
    assert liquid.current_stock == Decimal("9.000")


def test_delete_credit_sale_without_payments_cancels_credit(
    supervisor: User, session: CashSession
) -> None:
    customer = CustomerFactory()
    liquid = _stocked("10.00", stock="5.000")
    sale = sale_service.create_sale(
        CreateSaleInput(
            items=(SaleItemInput(liquid.product_id, Decimal("1.000")),),
            payments=(PaymentInput(PaymentMethod.CREDIT, Currency.USD, Decimal("10.00")),),
            customer_id=customer.pk,
        ),
        supervisor,
    )

    client = APIClient()
    client.force_authenticate(supervisor)
    assert client.delete(f"/api/v1/sales/{sale.pk}/").status_code == 204

    credit = Credit.objects.get(sale=sale)
    assert credit.cancelled_at is not None
    assert credit_service.list_credits(supervisor, branch=VILLA_LIBERTAD).count() == 0
    refreshed = customer_service.get_customer(customer.pk, supervisor, branch=VILLA_LIBERTAD)
    assert refreshed.balance_usd == Decimal("0.00")
    liquid.refresh_from_db()
    assert liquid.current_stock == Decimal("5.000")


def test_delete_credit_sale_with_payments_is_rejected(
    supervisor: User, session: CashSession
) -> None:
    customer = CustomerFactory()
    liquid = _stocked("10.00", stock="5.000")
    sale = sale_service.create_sale(
        CreateSaleInput(
            items=(SaleItemInput(liquid.product_id, Decimal("1.000")),),
            payments=(PaymentInput(PaymentMethod.CREDIT, Currency.USD, Decimal("10.00")),),
            customer_id=customer.pk,
        ),
        supervisor,
    )
    credit_service.register_payment(
        CreditPaymentInput(
            customer_id=customer.pk,
            method=PaymentMethod.CASH_USD,
            currency=Currency.USD,
            amount=Decimal("4.00"),
        ),
        supervisor,
    )

    client = APIClient()
    client.force_authenticate(supervisor)
    response = client.delete(f"/api/v1/sales/{sale.pk}/")

    assert response.status_code == 409
    assert response.data["code"] == "sale_credit_has_payments"
    credit = Credit.objects.get(sale=sale)
    assert credit.cancelled_at is None
    liquid.refresh_from_db()
    assert liquid.current_stock == Decimal("4.000")


def test_permissions_for_delete_sale(supervisor: User, manager: User, session: CashSession) -> None:
    other_supervisor = UserFactory(assigned_branch_id=VILLA_LIBERTAD)
    foreign_supervisor = UserFactory(assigned_branch_id=LAS_AMERICAS)
    liquid = _stocked("5.00", stock="10.000")
    sale = _create_cash_sale(supervisor, liquid, quantity="1.000", price="5.00")

    client = APIClient()
    client.force_authenticate(foreign_supervisor)
    assert client.delete(f"/api/v1/sales/{sale.pk}/").status_code == 403

    client.force_authenticate(other_supervisor)
    denied = client.delete(f"/api/v1/sales/{sale.pk}/")
    assert denied.status_code == 403
    assert denied.data["code"] == "not_session_owner"

    client.force_authenticate(manager)
    assert client.delete(f"/api/v1/sales/{sale.pk}/").status_code == 204
    liquid.refresh_from_db()
    assert liquid.current_stock == Decimal("10.000")
