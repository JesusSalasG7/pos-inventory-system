from datetime import timedelta
from decimal import Decimal

import pytest
from django.utils import timezone
from rest_framework.test import APIClient

from apps.auth.models import User
from apps.cash_sessions.models import CashSession
from apps.inventory.models import Product
from apps.sales.models import Sale, SaleDetail
from core.enums import MinimumStockMode, UnitOfMeasure
from core.money import quantize_money
from tests.factories import (
    LAS_AMERICAS,
    VILLA_LIBERTAD,
    BranchInventoryFactory,
    CashSessionFactory,
    ProductFactory,
    SaleFactory,
)

pytestmark = pytest.mark.django_db

SETTINGS_URL = "/api/v1/inventory-settings/"
INVENTORY_URL = "/api/v1/inventory/"
VL = VILLA_LIBERTAD


def _sell(session: CashSession, product: Product, quantity: str, *, days_ago: int) -> None:
    sale = SaleFactory(cash_session=session)
    qty = Decimal(quantity)
    subtotal = quantize_money(qty * product.sale_price_usd)
    SaleDetail.objects.create(
        sale=sale,
        product=product,
        quantity=qty,
        unit_price_usd=product.sale_price_usd,
        unit_cost_usd=product.cost_price_usd,
        subtotal_usd=subtotal,
        subtotal_ves=Decimal("0.00"),
    )
    Sale.objects.filter(pk=sale.pk).update(
        created_at=timezone.now() - timedelta(days=days_ago),
        total_usd=subtotal,
    )


def test_inventory_settings_defaults_and_permissions(
    api_client: APIClient, supervisor: User, manager: User
) -> None:
    api_client.force_authenticate(supervisor)
    current = api_client.get(SETTINGS_URL)
    assert current.status_code == 200
    assert current.data == {"branch": VL, "minimum_stock_mode": MinimumStockMode.MANUAL}
    assert (
        api_client.patch(SETTINGS_URL, {"minimum_stock_mode": "DYNAMIC"}, format="json").status_code
        == 403
    )

    api_client.force_authenticate(manager)
    invalid = api_client.patch(
        SETTINGS_URL, {"branch": VL, "minimum_stock_mode": "INVALID"}, format="json"
    )
    assert invalid.status_code == 400

    updated = api_client.patch(
        SETTINGS_URL, {"branch": VL, "minimum_stock_mode": "DYNAMIC"}, format="json"
    )
    assert updated.status_code == 200
    assert updated.data == {"branch": VL, "minimum_stock_mode": MinimumStockMode.DYNAMIC}
    # La otra sucursal conserva su propia configuración independiente.
    assert api_client.get(SETTINGS_URL, {"branch": LAS_AMERICAS}).data == {
        "branch": LAS_AMERICAS,
        "minimum_stock_mode": MinimumStockMode.MANUAL,
    }


def test_dynamic_minimum_stock_week_month_fallback_and_branch_isolation(
    api_client: APIClient, manager: User
) -> None:
    vl_session = CashSessionFactory(branch=VL, user=manager)
    la_session = CashSessionFactory(branch=LAS_AMERICAS)

    weekly = ProductFactory(name="A_Weekly", unit_of_measure=UnitOfMeasure.UNIT)
    monthly_unit = ProductFactory(name="B_MonthlyUnit", unit_of_measure=UnitOfMeasure.UNIT)
    monthly_liter = ProductFactory(name="C_MonthlyLiter", unit_of_measure=UnitOfMeasure.LITER)
    stale = ProductFactory(name="D_Stale", unit_of_measure=UnitOfMeasure.UNIT)
    inactive = ProductFactory(name="E_Inactive", active=False, unit_of_measure=UnitOfMeasure.UNIT)

    BranchInventoryFactory(
        product=weekly, branch=VL, current_stock=Decimal("6"), minimum_stock=Decimal("1")
    )
    BranchInventoryFactory(
        product=monthly_unit, branch=VL, current_stock=Decimal("3"), minimum_stock=Decimal("0")
    )
    BranchInventoryFactory(
        product=monthly_liter, branch=VL, current_stock=Decimal("2"), minimum_stock=Decimal("0")
    )
    BranchInventoryFactory(
        product=stale, branch=VL, current_stock=Decimal("4"), minimum_stock=Decimal("5")
    )
    BranchInventoryFactory(
        product=inactive, branch=VL, current_stock=Decimal("0"), minimum_stock=Decimal("5")
    )

    # Ventas en VL:
    # - weekly: 4 hace 2 días + 2 hace 5 días = 6 en semana (20 hace 15 días se ignoran)
    _sell(vl_session, weekly, "4", days_ago=2)
    _sell(vl_session, weekly, "2", days_ago=5)
    _sell(vl_session, weekly, "20", days_ago=15)
    # - monthly_unit: sin ventas semanales; 10 hace 15 días -> 10 / 4 = 2.5 -> ceil 3
    _sell(vl_session, monthly_unit, "10", days_ago=15)
    # - monthly_liter: sin ventas semanales; 5.5 hace 20 días -> 5.5 / 4 = 1.375
    _sell(vl_session, monthly_liter, "5.5", days_ago=20)
    # - stale: solo venta de hace 45 días -> respaldo manual (5.000)
    _sell(vl_session, stale, "50", days_ago=45)
    # - inactive: vendido recientemente, pero no debe salir en low-stock
    _sell(vl_session, inactive, "10", days_ago=1)
    # Venta en otra sucursal (LAS_AMERICAS) sobre `stale`: no afecta VL
    _sell(la_session, stale, "99", days_ago=1)

    api_client.force_authenticate(manager)
    api_client.patch(SETTINGS_URL, {"branch": VL, "minimum_stock_mode": "DYNAMIC"}, format="json")

    listing = api_client.get(INVENTORY_URL, {"branch": VL})
    assert listing.status_code == 200
    by_name = {row["product_name"]: row for row in listing.data["results"]}

    assert by_name["A_Weekly"]["minimum_stock"] == "6.000"
    assert by_name["A_Weekly"]["manual_minimum_stock"] == "1.000"
    assert by_name["A_Weekly"]["minimum_stock_source"] == "WEEK"

    assert by_name["B_MonthlyUnit"]["minimum_stock"] == "3.000"
    assert by_name["B_MonthlyUnit"]["manual_minimum_stock"] == "0.000"
    assert by_name["B_MonthlyUnit"]["minimum_stock_source"] == "MONTH"

    assert by_name["C_MonthlyLiter"]["minimum_stock"] == "1.375"
    assert by_name["C_MonthlyLiter"]["manual_minimum_stock"] == "0.000"
    assert by_name["C_MonthlyLiter"]["minimum_stock_source"] == "MONTH"

    assert by_name["D_Stale"]["minimum_stock"] == "5.000"
    assert by_name["D_Stale"]["manual_minimum_stock"] == "5.000"
    assert by_name["D_Stale"]["minimum_stock_source"] == "MANUAL"

    low = api_client.get(f"{INVENTORY_URL}low-stock/", {"branch": VL})
    assert low.status_code == 200
    assert [row["product_name"] for row in low.data["results"]] == [
        "A_Weekly",
        "B_MonthlyUnit",
        "D_Stale",
    ]

    # Editar el mínimo en modo dinámico actualiza el respaldo manual sin pisar el efectivo semanal.
    patched = api_client.patch(
        f"{INVENTORY_URL}{weekly.pk}/minimum-stock/",
        {"branch": VL, "minimum_stock": "9.000"},
        format="json",
    )
    assert patched.status_code == 200
    assert patched.data["minimum_stock"] == "6.000"
    assert patched.data["manual_minimum_stock"] == "9.000"
    assert patched.data["minimum_stock_source"] == "WEEK"

    # Al volver a modo manual manda el respaldo guardado (9.000).
    api_client.patch(SETTINGS_URL, {"branch": VL, "minimum_stock_mode": "MANUAL"}, format="json")
    manual_listing = api_client.get(INVENTORY_URL, {"branch": VL})
    manual_by_name = {row["product_name"]: row for row in manual_listing.data["results"]}
    assert manual_by_name["A_Weekly"]["minimum_stock"] == "9.000"
    assert manual_by_name["A_Weekly"]["minimum_stock_source"] == "MANUAL"
