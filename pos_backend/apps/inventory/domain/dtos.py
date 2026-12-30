"""DTOs inmutables de resultado para los services de inventario."""

from dataclasses import dataclass
from datetime import date
from decimal import Decimal

from core.enums import Currency, MinimumStockSource


@dataclass(frozen=True)
class ProductStock:
    """Existencias de un producto en una sucursal, con su costo actual."""

    product_id: int
    product_name: str
    unit_of_measure: str
    active: bool
    current_stock: Decimal
    cost_price_usd: Decimal


@dataclass(frozen=True)
class BranchInventorySnapshot:
    """Fila de inventario con el stock mínimo efectivo y su origen ya resueltos."""

    id: int
    product_id: int
    product_name: str
    branch: str
    current_stock: Decimal
    minimum_stock: Decimal
    manual_minimum_stock: Decimal
    minimum_stock_source: MinimumStockSource


@dataclass(frozen=True)
class PurchaseInvoiceItemInput:
    """Línea de factura de compra solicitada por el cliente."""

    product_id: int
    quantity: Decimal
    unit_cost: Decimal
    update_cost: bool = True
    new_sale_price_usd: Decimal | None = None


@dataclass(frozen=True)
class CreatePurchaseInvoiceInput:
    """Datos para registrar una factura de compra y cargar sus entradas."""

    branch: str
    currency: Currency
    invoice_date: date
    items: tuple[PurchaseInvoiceItemInput, ...]
    supplier_name: str = ""
    invoice_number: str = ""
    notes: str = ""
