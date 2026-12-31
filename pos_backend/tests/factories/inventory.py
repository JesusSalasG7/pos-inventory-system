from decimal import Decimal

import factory

from apps.inventory.models import BranchInventory, Category, Product, Subcategory
from core.enums import UnitOfMeasure

from .branches import VILLA_LIBERTAD, BranchCodeMixin


class CategoryFactory(BranchCodeMixin, factory.django.DjangoModelFactory):
    class Meta:
        model = Category
        django_get_or_create = ("branch", "name")

    branch = VILLA_LIBERTAD
    # Por defecto todos los productos de los tests comparten esta categoría en la sede principal.
    name = "Líquidos"


class SubcategoryFactory(factory.django.DjangoModelFactory):
    class Meta:
        model = Subcategory

    category = factory.SubFactory(CategoryFactory)
    name = factory.Sequence(lambda n: f"Subcategory {n}")


class ProductFactory(BranchCodeMixin, factory.django.DjangoModelFactory):
    class Meta:
        model = Product

    branch = VILLA_LIBERTAD
    name = factory.Sequence(lambda n: f"Product {n}")
    category = factory.SubFactory(CategoryFactory, branch=factory.SelfAttribute("..branch"))
    unit_of_measure = UnitOfMeasure.LITER
    cost_price_usd = Decimal("1.00")
    sale_price_usd = Decimal("1.50")


class BranchInventoryFactory(BranchCodeMixin, factory.django.DjangoModelFactory):
    class Meta:
        model = BranchInventory

    branch = VILLA_LIBERTAD
    product = factory.SubFactory(ProductFactory, branch=factory.SelfAttribute("..branch"))
    current_stock = Decimal("10.000")
    minimum_stock = Decimal("2.000")
