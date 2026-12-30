"""Enumeraciones de dominio compartidas por todas las apps."""

from django.db import models


class Role(models.TextChoices):
    MANAGER = "MANAGER", "Gerente"
    SUPERVISOR = "SUPERVISOR", "Supervisor"


class UnitOfMeasure(models.TextChoices):
    LITER = "LITER", "Litro"
    KILOGRAM = "KILOGRAM", "Kilogramo"
    UNIT = "UNIT", "Unidad"


class MovementType(models.TextChoices):
    ENTRY = "ENTRY", "Entrada"
    SALE = "SALE", "Venta"
    WASTE = "WASTE", "Merma"
    ADJUSTMENT = "ADJUSTMENT", "Ajuste"


class PaymentMethod(models.TextChoices):
    POS_CARD = "POS_CARD", "Punto de venta"
    CASH_VES = "CASH_VES", "Efectivo VES"
    CASH_USD = "CASH_USD", "Efectivo USD"
    MOBILE_PAYMENT = "MOBILE_PAYMENT", "Pago móvil"
    # Lo que el cliente se lleva sin pagar: abre una deuda en USD (app `credits`).
    # No es dinero en caja; solo vale en una venta, nunca en un abono.
    CREDIT = "CREDIT", "Crédito"


class RateSource(models.TextChoices):
    """Origen de una tasa de cambio registrada."""

    MANUAL = "MANUAL", "Manual"
    BCV = "BCV", "BCV"


class RateMode(models.TextChoices):
    """Con qué tasa se calculan los bolívares del negocio."""

    # La tasa activa sigue sola a la del BCV.
    BCV = "BCV", "BCV automática"
    # La tasa activa es la que fija un MANAGER; el BCV no la reemplaza.
    MANUAL = "MANUAL", "Tasa propia"


class Currency(models.TextChoices):
    VES = "VES", "Bolívares"
    USD = "USD", "Dólares"


class MinimumStockMode(models.TextChoices):
    """Cómo se determina el stock mínimo que dispara la alerta de reposición."""

    # Usa el valor manual guardado en cada producto de la sucursal.
    MANUAL = "MANUAL", "Manual"
    # Usa las ventas de los últimos 7 días o, sin movimiento semanal, el promedio del mes.
    DYNAMIC = "DYNAMIC", "Dinámico"


class MinimumStockSource(models.TextChoices):
    """Origen del stock mínimo efectivo devuelto para un producto."""

    MANUAL = "MANUAL", "Manual"
    WEEK = "WEEK", "Últimos 7 días"
    MONTH = "MONTH", "Promedio semanal del mes"
