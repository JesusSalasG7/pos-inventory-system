from decimal import Decimal

import pytest

from apps.inventory.services.minimum_stock import resolve_minimum_stock
from core.enums import MinimumStockMode, MinimumStockSource, UnitOfMeasure


def test_manual_mode_ignores_sales_and_keeps_exact_value() -> None:
    effective, source = resolve_minimum_stock(
        mode=MinimumStockMode.MANUAL,
        manual_minimum=Decimal("2.500"),
        unit_of_measure=UnitOfMeasure.UNIT,
        week_units=Decimal("12.000"),
        month_units=Decimal("40.000"),
    )

    assert (effective, source) == (Decimal("2.500"), MinimumStockSource.MANUAL)


def test_dynamic_mode_prefers_weekly_sales() -> None:
    effective, source = resolve_minimum_stock(
        mode=MinimumStockMode.DYNAMIC,
        manual_minimum=Decimal("1.000"),
        unit_of_measure=UnitOfMeasure.UNIT,
        week_units=Decimal("7.000"),
        month_units=Decimal("80.000"),
    )

    assert (effective, source) == (Decimal("7.000"), MinimumStockSource.WEEK)


@pytest.mark.parametrize(
    ("unit", "month_units", "expected"),
    [
        (UnitOfMeasure.UNIT, "10.000", "3.000"),  # 2.5 -> ceil 3
        (UnitOfMeasure.UNIT, "8.000", "2.000"),  # exacto -> 2
        (UnitOfMeasure.UNIT, "1.000", "1.000"),  # 0.25 -> ceil 1
        (UnitOfMeasure.LITER, "10.000", "2.500"),
        (UnitOfMeasure.KILOGRAM, "5.500", "1.375"),
        (UnitOfMeasure.LITER, "1.000", "0.250"),
    ],
)
def test_dynamic_mode_uses_monthly_average_without_weekly_sales(
    unit: UnitOfMeasure, month_units: str, expected: str
) -> None:
    effective, source = resolve_minimum_stock(
        mode=MinimumStockMode.DYNAMIC,
        manual_minimum=Decimal("9.000"),
        unit_of_measure=unit,
        week_units=Decimal("0"),
        month_units=Decimal(month_units),
    )

    assert (effective, source) == (Decimal(expected), MinimumStockSource.MONTH)


def test_dynamic_mode_falls_back_to_manual_without_sales_in_month() -> None:
    effective, source = resolve_minimum_stock(
        mode=MinimumStockMode.DYNAMIC,
        manual_minimum=Decimal("4.500"),
        unit_of_measure=UnitOfMeasure.UNIT,
        week_units=Decimal("0"),
        month_units=Decimal("0"),
    )

    assert (effective, source) == (Decimal("4.500"), MinimumStockSource.MANUAL)


def test_dynamic_mode_rounds_fractional_weekly_units_only_for_unit_measure() -> None:
    unit_min, unit_source = resolve_minimum_stock(
        mode=MinimumStockMode.DYNAMIC,
        manual_minimum=Decimal("0"),
        unit_of_measure=UnitOfMeasure.UNIT,
        week_units=Decimal("2.100"),
        month_units=Decimal("2.100"),
    )
    liter_min, liter_source = resolve_minimum_stock(
        mode=MinimumStockMode.DYNAMIC,
        manual_minimum=Decimal("0"),
        unit_of_measure=UnitOfMeasure.LITER,
        week_units=Decimal("2.125"),
        month_units=Decimal("2.125"),
    )

    assert (unit_min, unit_source) == (Decimal("3.000"), MinimumStockSource.WEEK)
    assert (liter_min, liter_source) == (Decimal("2.125"), MinimumStockSource.WEEK)
