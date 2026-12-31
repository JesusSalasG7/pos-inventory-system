import 'package:decimal/decimal.dart';
import 'package:pos_app/core/currency/currency_converter.dart';
import 'package:pos_app/core/currency/money.dart';

/// Origen de la tasa que usa la calculadora.
enum CalculatorRateSource { bcv, custom }

/// Sentido de la conversión en la calculadora.
enum ConversionDirection {
  usdToVes,
  vesToUsd;

  ConversionDirection get flipped => this == usdToVes ? vesToUsd : usdToVes;
}

/// Fila de la tabla de equivalencias rápidas.
typedef CalculatorReferenceRow = ({Decimal input, Decimal output});

/// Cálculos puros de la calculadora USD ↔ VES. Opera solo con `Decimal`
/// (nunca `double`) y reutiliza [CurrencyConverter] para coincidir con la app.
abstract final class CalculatorMath {
  static final List<Decimal> quickUsdAmounts = [
    Decimal.fromInt(1),
    Decimal.fromInt(5),
    Decimal.fromInt(10),
    Decimal.fromInt(20),
    Decimal.fromInt(50),
    Decimal.fromInt(100),
  ];

  static final List<Decimal> quickVesAmounts = [
    Decimal.fromInt(100),
    Decimal.fromInt(500),
    Decimal.fromInt(1000),
    Decimal.fromInt(5000),
    Decimal.fromInt(10000),
  ];

  /// Convierte [amount] usando [rate] y [direction]. Devuelve `null` si falta
  /// el monto, es negativo o la tasa no es mayor que cero.
  static Decimal? convert({
    required Decimal? amount,
    required Decimal? rate,
    required ConversionDirection direction,
  }) {
    if (amount == null || amount < Decimal.zero) return null;
    if (rate == null || rate <= Decimal.zero) return null;
    return switch (direction) {
      ConversionDirection.usdToVes => CurrencyConverter.usdToVes(amount, rate),
      ConversionDirection.vesToUsd => CurrencyConverter.vesToUsd(amount, rate),
    };
  }

  /// Diferencia entre una tasa propia y la del BCV (`rate - bcvRate`).
  static Decimal? rateDifference({required Decimal? rate, required Decimal? bcvRate}) {
    if (rate == null || rate <= Decimal.zero) return null;
    if (bcvRate == null || bcvRate <= Decimal.zero) return null;
    return quantizeRate(rate - bcvRate);
  }

  /// Diferencia en la moneda de salida entre convertir con [rate] y con [bcvRate].
  static Decimal? conversionDifference({
    required Decimal? amount,
    required Decimal? rate,
    required Decimal? bcvRate,
    required ConversionDirection direction,
  }) {
    final customResult = convert(amount: amount, rate: rate, direction: direction);
    final bcvResult = convert(amount: amount, rate: bcvRate, direction: direction);
    if (customResult == null || bcvResult == null) return null;
    return quantizeMoney(customResult - bcvResult);
  }

  /// Lista de equivalencias rápidas según la moneda de entrada.
  static List<CalculatorReferenceRow> quickReferenceTable({
    required Decimal? rate,
    required ConversionDirection direction,
  }) {
    if (rate == null || rate <= Decimal.zero) return const [];
    final inputs = direction == ConversionDirection.usdToVes ? quickUsdAmounts : quickVesAmounts;
    return [
      for (final input in inputs)
        (input: input, output: convert(amount: input, rate: rate, direction: direction)!),
    ];
  }
}
