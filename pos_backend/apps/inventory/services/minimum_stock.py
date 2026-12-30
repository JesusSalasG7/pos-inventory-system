"""Cálculo puro del stock mínimo efectivo (manual o dinámico)."""

from decimal import ROUND_CEILING, Decimal

from core.enums import MinimumStockMode, MinimumStockSource, UnitOfMeasure
from core.money import QUANTITY_QUANTUM, quantize_quantity

WEEK_WINDOW_DAYS = 7
MONTH_WINDOW_DAYS = 30
WEEKS_PER_MONTH = Decimal("4")


def resolve_minimum_stock(
    *,
    mode: str,
    manual_minimum: Decimal,
    unit_of_measure: str,
    week_units: Decimal = Decimal("0"),
    month_units: Decimal = Decimal("0"),
) -> tuple[Decimal, MinimumStockSource]:
    """Devuelve `(minimum_stock_efectivo, origen)` para un producto.

    - En modo `MANUAL` devuelve el valor manual guardado sin modificarlo.
    - En modo `DYNAMIC`:
      - Si hubo ventas en los últimos 7 días, usa ese total semanal.
      - Si no hubo ventas en 7 días pero sí en los últimos 30, usa `mes ÷ 4`.
      - Si no hubo ventas ni en el mes, usa el valor manual como respaldo.
    - Solo al calcular un valor dinámico se redondea: hacia arriba al entero
      para productos por unidad (`UNIT`) y a 3 decimales para litros/kilos.
    """
    if mode != MinimumStockMode.DYNAMIC:
        return manual_minimum, MinimumStockSource.MANUAL

    if week_units > 0:
        raw, source = week_units, MinimumStockSource.WEEK
    elif month_units > 0:
        raw, source = month_units / WEEKS_PER_MONTH, MinimumStockSource.MONTH
    else:
        return manual_minimum, MinimumStockSource.MANUAL

    if unit_of_measure == UnitOfMeasure.UNIT:
        rounded = raw.quantize(Decimal("1"), rounding=ROUND_CEILING).quantize(QUANTITY_QUANTUM)
    else:
        rounded = quantize_quantity(raw)
    return rounded, source
