import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/features/calculator/domain/calculator_math.dart';

Decimal d(String value) => Decimal.parse(value);

void main() {
  group('CalculatorMath.convert', () {
    test('convierte USD a VES y viceversa con redondeo a 2 decimales', () {
      expect(
        CalculatorMath.convert(
          amount: d('12.50'),
          rate: d('872.3927'),
          direction: ConversionDirection.usdToVes,
        ),
        d('10904.91'),
      );
      expect(
        CalculatorMath.convert(
          amount: d('1000'),
          rate: d('150'),
          direction: ConversionDirection.vesToUsd,
        ),
        d('6.67'),
      );
      expect(
        CalculatorMath.convert(
          amount: Decimal.zero,
          rate: d('150'),
          direction: ConversionDirection.usdToVes,
        ),
        d('0.00'),
      );
    });

    test('devuelve null con monto nulo/negativo o tasa ausente/no positiva', () {
      expect(
        CalculatorMath.convert(
          amount: null,
          rate: d('150'),
          direction: ConversionDirection.usdToVes,
        ),
        isNull,
      );
      expect(
        CalculatorMath.convert(
          amount: d('-5'),
          rate: d('150'),
          direction: ConversionDirection.usdToVes,
        ),
        isNull,
      );
      expect(
        CalculatorMath.convert(amount: d('5'), rate: null, direction: ConversionDirection.usdToVes),
        isNull,
      );
      expect(
        CalculatorMath.convert(
          amount: d('5'),
          rate: Decimal.zero,
          direction: ConversionDirection.usdToVes,
        ),
        isNull,
      );
      expect(
        CalculatorMath.convert(
          amount: d('5'),
          rate: d('-100'),
          direction: ConversionDirection.vesToUsd,
        ),
        isNull,
      );
    });
  });

  group('CalculatorMath comparaciones y tabla rápida', () {
    test('calcula diferencia de tasa y de conversión frente al BCV', () {
      expect(CalculatorMath.rateDifference(rate: d('165.25'), bcvRate: d('150')), d('15.25'));
      expect(CalculatorMath.rateDifference(rate: Decimal.zero, bcvRate: d('150')), isNull);
      expect(
        CalculatorMath.conversionDifference(
          amount: d('10'),
          rate: d('160'),
          bcvRate: d('150'),
          direction: ConversionDirection.usdToVes,
        ),
        d('100.00'),
      );
      expect(
        CalculatorMath.conversionDifference(
          amount: d('1600'),
          rate: d('160'),
          bcvRate: d('100'),
          direction: ConversionDirection.vesToUsd,
        ),
        d('-6.00'),
      );
    });

    test('genera tabla de referencia rápida para ambas direcciones', () {
      final usdRows = CalculatorMath.quickReferenceTable(
        rate: d('150'),
        direction: ConversionDirection.usdToVes,
      );
      expect(usdRows.length, CalculatorMath.quickUsdAmounts.length);
      expect(usdRows.first.input, d('1'));
      expect(usdRows.first.output, d('150.00'));
      expect(usdRows.last.input, d('100'));
      expect(usdRows.last.output, d('15000.00'));

      final vesRows = CalculatorMath.quickReferenceTable(
        rate: d('100'),
        direction: ConversionDirection.vesToUsd,
      );
      expect(vesRows.length, CalculatorMath.quickVesAmounts.length);
      expect(vesRows.first.input, d('100'));
      expect(vesRows.first.output, d('1.00'));

      expect(
        CalculatorMath.quickReferenceTable(
          rate: Decimal.zero,
          direction: ConversionDirection.usdToVes,
        ),
        isEmpty,
      );
    });
  });

  test('ConversionDirection.flipped invierte la dirección', () {
    expect(ConversionDirection.usdToVes.flipped, ConversionDirection.vesToUsd);
    expect(ConversionDirection.vesToUsd.flipped, ConversionDirection.usdToVes);
  });
}
