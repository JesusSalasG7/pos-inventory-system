from decimal import Decimal

import pytest
from rest_framework.test import APIClient

from apps.auth.models import User
from apps.inventory.models import BranchInventory, InventoryMovement
from core.enums import MovementType, RateSource
from tests.factories import (
    VILLA_LIBERTAD,
    BranchInventoryFactory,
    ExchangeRateFactory,
    ProductFactory,
)

pytestmark = pytest.mark.django_db

URL = "/api/v1/purchase-invoices/"
VL = VILLA_LIBERTAD


def test_purchase_invoices_require_manager(api_client: APIClient, supervisor: User) -> None:
    api_client.force_authenticate(supervisor)
    assert api_client.get(URL).status_code == 403
    assert api_client.post(URL, {"items": []}, format="json").status_code == 403


def test_create_usd_invoice_updates_stock_kardex_and_selected_prices(
    api_client: APIClient, manager: User
) -> None:
    up = ProductFactory(
        name="Cloro",
        cost_price_usd=Decimal("1.00"),
        sale_price_usd=Decimal("2.00"),
    )
    down = ProductFactory(
        name="Jabón",
        cost_price_usd=Decimal("2.00"),
        sale_price_usd=Decimal("3.50"),
    )
    keep = ProductFactory(
        name="Escoba",
        cost_price_usd=Decimal("3.00"),
        sale_price_usd=Decimal("5.00"),
    )
    inv_up = BranchInventoryFactory(product=up, branch=VL, current_stock=Decimal("5.000"))
    inv_down = BranchInventoryFactory(product=down, branch=VL, current_stock=Decimal("1.000"))
    inv_keep = BranchInventoryFactory(product=keep, branch=VL, current_stock=Decimal("2.000"))

    api_client.force_authenticate(manager)
    response = api_client.post(
        URL,
        {
            "branch": VL,
            "supplier_name": "Distribuidora Norte",
            "invoice_number": "F-001",
            "currency": "USD",
            "items": [
                {
                    "product_id": up.pk,
                    "quantity": "10.000",
                    "unit_cost": "1.25",
                    "update_cost": True,
                    "new_sale_price_usd": "2.40",
                },
                {
                    "product_id": down.pk,
                    "quantity": "4.000",
                    "unit_cost": "1.80",
                    "update_cost": True,
                },
                {
                    "product_id": keep.pk,
                    "quantity": "3.000",
                    "unit_cost": "3.50",
                    "update_cost": False,
                },
            ],
        },
        format="json",
    )

    assert response.status_code == 201
    assert response.data["total_usd"] == "30.20"
    assert response.data["total_ves"] == "0.00"
    assert response.data["exchange_rate_used"] is None

    by_product = {row["product"]: row for row in response.data["items"]}
    assert by_product[up.pk]["cost_diff_usd"] == "0.25"
    assert by_product[up.pk]["cost_diff_percent"] == "25.00"
    assert by_product[up.pk]["cost_updated"] is True
    assert by_product[up.pk]["new_sale_price_usd"] == "2.40"

    assert by_product[down.pk]["cost_diff_usd"] == "-0.20"
    assert by_product[down.pk]["cost_diff_percent"] == "-10.00"
    assert by_product[down.pk]["cost_updated"] is True
    assert by_product[down.pk]["new_sale_price_usd"] is None

    assert by_product[keep.pk]["cost_diff_usd"] == "0.50"
    assert by_product[keep.pk]["cost_updated"] is False

    up.refresh_from_db()
    down.refresh_from_db()
    keep.refresh_from_db()
    assert (up.cost_price_usd, up.sale_price_usd) == (Decimal("1.25"), Decimal("2.40"))
    assert (down.cost_price_usd, down.sale_price_usd) == (Decimal("1.80"), Decimal("3.50"))
    assert (keep.cost_price_usd, keep.sale_price_usd) == (Decimal("3.00"), Decimal("5.00"))

    inv_up.refresh_from_db()
    inv_down.refresh_from_db()
    inv_keep.refresh_from_db()
    assert inv_up.current_stock == Decimal("15.000")
    assert inv_down.current_stock == Decimal("5.000")
    assert inv_keep.current_stock == Decimal("5.000")

    entries = InventoryMovement.objects.filter(branch_id=VL, movement_type=MovementType.ENTRY)
    assert entries.count() == 3
    assert all("F-001" in m.notes and "Distribuidora Norte" in m.notes for m in entries)


def test_create_ves_invoice_converts_with_bcv_rate_and_lists_history(
    api_client: APIClient, manager: User
) -> None:
    ExchangeRateFactory(usd_to_ves_rate=Decimal("100.0000"), source=RateSource.BCV)
    ExchangeRateFactory(usd_to_ves_rate=Decimal("1000.0000"), source=RateSource.MANUAL)
    product = ProductFactory(cost_price_usd=Decimal("1.50"), sale_price_usd=Decimal("3.00"))
    BranchInventoryFactory(product=product, branch=VL, current_stock=Decimal("0"))

    api_client.force_authenticate(manager)
    created = api_client.post(
        URL,
        {
            "branch": VL,
            "currency": "VES",
            "items": [{"product_id": product.pk, "quantity": "2", "unit_cost": "200.00"}],
        },
        format="json",
    )

    assert created.status_code == 201
    assert created.data["exchange_rate_used"] == "100.0000"
    assert created.data["total_ves"] == "400.00"
    assert created.data["total_usd"] == "4.00"
    assert created.data["items"][0]["new_cost_usd"] == "2.00"
    assert created.data["items"][0]["cost_diff_usd"] == "0.50"

    listing = api_client.get(URL, {"branch": VL})
    assert listing.status_code == 200
    assert listing.data["count"] == 1
    assert api_client.get(f"{URL}{created.data['id']}/").status_code == 200


def test_ves_invoice_without_rate_and_duplicates_are_rejected(
    api_client: APIClient, manager: User, monkeypatch: pytest.MonkeyPatch
) -> None:
    monkeypatch.setattr(
        "apps.exchange_rate.services.bcv_rate_service.get_cost_rate", lambda _branch: None
    )
    product = ProductFactory()
    api_client.force_authenticate(manager)

    no_rate = api_client.post(
        URL,
        {
            "branch": VL,
            "currency": "VES",
            "items": [{"product_id": product.pk, "quantity": "1", "unit_cost": "50"}],
        },
        format="json",
    )
    assert no_rate.status_code == 409
    assert no_rate.data["code"] == "exchange_rate_not_set"

    dup = api_client.post(
        URL,
        {
            "branch": VL,
            "currency": "USD",
            "items": [
                {"product_id": product.pk, "quantity": "1", "unit_cost": "1"},
                {"product_id": product.pk, "quantity": "2", "unit_cost": "1"},
            ],
        },
        format="json",
    )
    assert dup.status_code == 422
    assert dup.data["code"] == "duplicate_product"
    assert not BranchInventory.objects.filter(product=product, branch=VL).exists()
