/// Enumeraciones del backend (`pos_backend/core/enums.py`).
///
/// `apiValue` es el valor exacto que viaja por la API. Los enums ampliables
/// del backend tienen un valor `other` para no romper la app si aparece uno nuevo.
library;

enum UserRole {
  manager('MANAGER'),
  supervisor('SUPERVISOR');

  const UserRole(this.apiValue);
  final String apiValue;

  static UserRole fromApi(String value) =>
      values.firstWhere((e) => e.apiValue == value, orElse: () => supervisor);
}

enum UnitOfMeasure {
  liter('LITER'),
  kilogram('KILOGRAM'),
  unit('UNIT');

  const UnitOfMeasure(this.apiValue);
  final String apiValue;

  /// Las unidades a granel admiten cantidades con decimales.
  bool get allowsDecimals => this != unit;

  static UnitOfMeasure fromApi(String value) =>
      values.firstWhere((e) => e.apiValue == value, orElse: () => unit);
}

enum MovementType {
  entry('ENTRY'),
  sale('SALE'),
  waste('WASTE'),
  adjustment('ADJUSTMENT');

  const MovementType(this.apiValue);
  final String apiValue;

  static MovementType fromApi(String value) =>
      values.firstWhere((e) => e.apiValue == value, orElse: () => adjustment);
}

/// Origen de una tasa de cambio registrada en el backend.
enum RateSource {
  /// La registró un MANAGER a mano.
  manual('MANUAL'),

  /// La registró la sincronización automática con el BCV.
  bcv('BCV');

  const RateSource(this.apiValue);
  final String apiValue;

  static RateSource fromApi(String value) =>
      values.firstWhere((e) => e.apiValue == value, orElse: () => manual);
}

/// Con qué tasa calcula el negocio sus bolívares.
enum RateMode {
  /// La tasa activa sigue sola a la del BCV.
  bcv('BCV'),

  /// Manda la tasa que fija el gerente; el BCV no la reemplaza.
  manual('MANUAL');

  const RateMode(this.apiValue);
  final String apiValue;

  static RateMode fromApi(String value) =>
      values.firstWhere((e) => e.apiValue == value, orElse: () => bcv);
}

enum Currency {
  usd('USD'),
  ves('VES');

  const Currency(this.apiValue);
  final String apiValue;

  static Currency fromApi(String value) =>
      values.firstWhere((e) => e.apiValue == value, orElse: () => ves);
}

/// Cómo se determina el stock mínimo que dispara la alerta de reposición.
enum MinimumStockMode {
  /// Usa el valor manual guardado en cada producto de la sucursal.
  manual('MANUAL'),

  /// Usa las ventas de los últimos 7 días o, sin movimiento semanal, el promedio del mes.
  dynamicMode('DYNAMIC');

  const MinimumStockMode(this.apiValue);
  final String apiValue;

  static MinimumStockMode fromApi(String value) =>
      values.firstWhere((e) => e.apiValue == value, orElse: () => manual);
}

/// Origen del stock mínimo efectivo devuelto por el backend para un producto.
enum MinimumStockSource {
  manual('MANUAL'),
  week('WEEK'),
  month('MONTH');

  const MinimumStockSource(this.apiValue);
  final String apiValue;

  static MinimumStockSource fromApi(String value) =>
      values.firstWhere((e) => e.apiValue == value, orElse: () => manual);
}

enum PaymentMethod {
  cashUsd('CASH_USD', Currency.usd, acceptsReference: false),
  cashVes('CASH_VES', Currency.ves, acceptsReference: false),
  mobilePayment('MOBILE_PAYMENT', Currency.ves, acceptsReference: true),
  posCard('POS_CARD', Currency.ves, acceptsReference: true),

  /// El cliente se lleva los productos sin pagar: abre una deuda en USD.
  /// No es dinero en caja y no sirve para abonar una deuda.
  credit('CREDIT', Currency.usd, acceptsReference: false);

  const PaymentMethod(this.apiValue, this.currency, {required this.acceptsReference});
  final String apiValue;

  /// Moneda en la que el backend liquida el método.
  final Currency currency;

  /// Métodos electrónicos: admiten anotar la referencia del banco o del punto
  /// (`approval_reference`). Es opcional.
  final bool acceptsReference;

  bool get isCash => this == cashUsd || this == cashVes;

  /// Métodos con los que entra dinero: todos menos el crédito.
  static const List<PaymentMethod> money = [cashUsd, cashVes, mobilePayment, posCard];

  static PaymentMethod fromApi(String value) =>
      values.firstWhere((e) => e.apiValue == value, orElse: () => cashVes);
}
