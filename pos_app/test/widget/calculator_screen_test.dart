import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pos_app/core/l10n/strings.dart';
import 'package:pos_app/core/storage/rate_notice_storage.dart';
import 'package:pos_app/core/theme/app_theme.dart';
import 'package:pos_app/core/widgets/decimal_input_field.dart';
import 'package:pos_app/features/calculator/presentation/screens/calculator_screen.dart';
import 'package:pos_app/features/exchange_rate/domain/entities/exchange_rate.dart';
import 'package:pos_app/features/exchange_rate/presentation/providers/active_rate_provider.dart';
import 'package:pos_app/features/more/presentation/screens/more_screen.dart';

import '../mocks/fake_repositories.dart';
import '../mocks/test_fonts.dart';

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await initializeDateFormatting();
  });

  late FakeExchangeRateRepository rates;
  late InMemoryRateNoticeStorage noticeStorage;

  Future<ProviderContainer> pumpScreen(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(393, 2400) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: sessionOverrides(
        auth: FakeAuthRepository(user: supervisor(), hasSession: true),
        branches: FakeBranchRepository([villaLibertad]),
        rates: rates,
        rateNotice: noticeStorage,
      ),
    );
    addTearDown(container.dispose);

    await tester.runAsync(() async {
      await settledSession(container);
      await container.read(activeRateProvider.future);
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: AppTheme.light, home: screen),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    return container;
  }

  setUp(() {
    noticeStorage = InMemoryRateNoticeStorage();
    rates = FakeExchangeRateRepository(dec('150'))
      ..bcv = BcvRate(rate: dec('100'), updatedAt: DateTime.utc(2026, 12, 30));
  });

  testWidgets('convierte USD a Bs con la tasa del BCV e invierte a Bs → USD', (tester) async {
    await pumpScreen(tester, const CalculatorScreen());

    expect(find.text('Bs/\$ 100,00'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, '12,5');
    await tester.pumpAndSettle();
    expect(find.text('Bs 1.250,00'), findsOneWidget);

    await tester.tap(find.byTooltip(Strings.calculatorSwap));
    await tester.pumpAndSettle();

    expect(find.text(Strings.calculatorAmountInVes), findsOneWidget);
    expect(find.text(r'$ 12,50'), findsOneWidget);
  });

  testWidgets('usa tasa propia, compara contra BCV y la recuerda localmente sin tocar el backend', (
    tester,
  ) async {
    final container = await pumpScreen(tester, const CalculatorScreen());

    await tester.tap(find.text(Strings.calculatorRateCustom));
    await tester.pumpAndSettle();

    // Con tasa propia vacía y sin monto, muestra guion en lugar de Bs 0,00.
    expect(find.text('—'), findsOneWidget);

    final fields = find.byType(DecimalInputField);
    await tester.enterText(fields.at(0), '120');
    await tester.enterText(fields.at(1), '10');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.text('Bs 1.200,00'), findsNWidgets(2));
    expect(find.text(Strings.calculatorWithBcv('Bs 1.000,00')), findsOneWidget);
    expect(find.text(Strings.calculatorDiffWithBcv('+Bs 200,00')), findsOneWidget);

    // Nunca modifica la tasa activa del backend.
    expect(rates.rate, Decimal.parse('150'));
    expect(noticeStorage.jsonCache['calculator_custom_rate'], '120.0000');

    // Al recrear la pantalla, la tasa propia sigue guardada.
    expect(container.read(activeRateProvider).value, Decimal.parse('150'));
  });

  testWidgets('muestra error si falla BCV y permite pasar a tasa propia', (tester) async {
    rates
      ..bcv = null
      ..bcvFailure = offline;
    await pumpScreen(tester, const CalculatorScreen());

    expect(find.text(offline.message), findsOneWidget);
    expect(find.text(Strings.calculatorWaitingBcv), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, Strings.calculatorRateCustom).last);
    await tester.pumpAndSettle();

    expect(find.text(Strings.calculatorLocalOnlyNote), findsOneWidget);
  });

  testWidgets('carga la tasa propia guardada previamente en el dispositivo', (tester) async {
    noticeStorage.jsonCache['calculator_custom_rate'] = '135.5000';
    await pumpScreen(tester, const CalculatorScreen());

    await tester.tap(find.text(Strings.calculatorRateCustom));
    await tester.pumpAndSettle();

    expect(find.text('135,5'), findsOneWidget);
    await tester.tap(find.widgetWithText(ActionChip, r'$ 10'));
    await tester.pumpAndSettle();

    expect(find.text('Bs 1.355,00'), findsNWidgets(2));
  });

  testWidgets('la pestaña Más muestra Calculadora incluso para un supervisor', (tester) async {
    await pumpScreen(tester, const MoreScreen());
    expect(find.text(Strings.calculatorTitle), findsOneWidget);
  });
}
