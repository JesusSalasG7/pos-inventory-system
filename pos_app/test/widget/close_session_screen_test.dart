import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/core/domain/enums.dart';
import 'package:pos_app/core/l10n/strings.dart';
import 'package:pos_app/core/theme/app_theme.dart';
import 'package:pos_app/features/cash_session/domain/entities/session_sales_report.dart';
import 'package:pos_app/features/cash_session/presentation/providers/current_session_provider.dart';
import 'package:pos_app/features/cash_session/presentation/screens/close_session_screen.dart';

import '../mocks/fake_repositories.dart';
import '../mocks/test_fonts.dart';

void main() {
  setUpAll(loadAppFonts);

  late FakeCashSessionRepository cash;
  late ProviderContainer container;

  Future<void> pumpClose(WidgetTester tester, {String? rate = '150'}) async {
    tester.view.physicalSize = const Size(393, 1400) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    cash = FakeCashSessionRepository(rate: dec('150'))..cashSalesVes = dec('3000');
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: sessionOverrides(
        auth: FakeAuthRepository(user: supervisor(), hasSession: true),
        branches: FakeBranchRepository([villaLibertad]),
        rate: rate == null ? null : dec(rate),
        cash: cash,
      ),
    );
    addTearDown(container.dispose);
    // La preparación usa futuros reales: fuera del reloj simulado del test.
    final session = (await tester.runAsync(() async {
      await settledSession(container);
      await container.read(currentSessionProvider.future);
      return container.read(currentSessionProvider.notifier).open(openingFloat: dec('120'));
    }))!;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light,
          home: Navigator(
            onGenerateRoute: (_) =>
                MaterialPageRoute<void>(builder: (_) => CloseSessionScreen(sessionId: session.id)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  testWidgets('muestra lo esperado en cada moneda', (tester) async {
    await pumpClose(tester);

    expect(find.text(r'$ 120,00'), findsWidgets);
    expect(find.text('Bs 3.000,00'), findsWidgets);
    expect(find.text(Strings.electronicNote), findsOneWidget);
  });

  testWidgets('muestra el equivalente en dólares (BCV) de punto y pago móvil', (tester) async {
    await pumpClose(tester);
    cash
      ..electronicSalesVes = dec('6000')
      ..electronicSalesBcvUsd = dec('40')
      ..creditElectronicVes = dec('1500')
      ..creditElectronicBcvUsd = dec('10');
    container.invalidate(sessionSummaryProvider(cash.current!.id));
    await tester.pumpAndSettle();

    expect(find.text(r'$ 40,00'), findsOneWidget);
    expect(find.text('Bs 6.000,00'), findsOneWidget);
    expect(find.text(r'$ 10,00'), findsOneWidget);
    expect(find.text('Bs 1.500,00'), findsOneWidget);

    cash
      ..electronicSalesBcvUsd = null
      ..creditElectronicBcvUsd = null;
    container.invalidate(sessionSummaryProvider(cash.current!.id));
    await tester.pumpAndSettle();

    expect(find.text('—'), findsNWidgets(2));
  });

  testWidgets('estima la diferencia en vivo: faltante en rojo, sobrante en verde', (tester) async {
    await pumpClose(tester);

    await tester.enterText(field(Strings.countedUsd), '120');
    await tester.enterText(field(Strings.countedVes), '2700');
    await tester.pump();
    expect(find.text('${Strings.shortage}  \$ 2,00'), findsOneWidget);

    await tester.enterText(field(Strings.countedVes), '3000');
    await tester.pump();
    expect(find.text('${Strings.balanced}  \$ 0,00'), findsOneWidget);

    await tester.enterText(field(Strings.countedUsd), '125,5');
    await tester.pump();
    expect(find.text('${Strings.surplus}  \$ 5,50'), findsOneWidget);
  });

  testWidgets('no cierra sin los dos montos contados', (tester) async {
    await pumpClose(tester);

    await tester.tap(find.widgetWithText(FilledButton, Strings.closeCash));
    await tester.pumpAndSettle();

    expect(find.text(Strings.amountRequired), findsNWidgets(2));
    expect(find.text(Strings.closeCashConfirmTitle), findsNothing);
    expect(cash.current, isNotNull);
  });

  testWidgets('pide confirmación y muestra la diferencia definitiva del backend', (tester) async {
    await pumpClose(tester);
    // El backend cierra con otra tasa: su diferencia no coincide con la estimada.
    cash.rate = dec('100');

    await tester.enterText(field(Strings.countedUsd), '120');
    await tester.enterText(field(Strings.countedVes), '2700');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, Strings.closeCash));
    await tester.pumpAndSettle();

    expect(find.text(Strings.closeCashConfirmTitle), findsOneWidget);
    expect(cash.current, isNotNull);

    await tester.tap(find.widgetWithText(FilledButton, Strings.closeCash).last);
    await tester.pumpAndSettle();

    expect(find.text(Strings.cashClosedTitle), findsOneWidget);
    expect(find.text('${Strings.shortage}  \$ 3,00'), findsOneWidget);
    expect(cash.current, isNull);
    expect(container.read(currentSessionProvider).value, isNull);
  });

  testWidgets('al cerrar muestra el resumen de ventas con inversión y ganancia', (tester) async {
    await pumpClose(tester);
    cash.salesReport = SessionSalesReport(
      salesCount: 2,
      totalUsd: dec('12.00'),
      totalVes: dec('2025.00'),
      costUsd: dec('8.00'),
      costVes: dec('1350.00'),
      profitUsd: dec('4.00'),
      profitVes: dec('675.00'),
      payments: [
        PaymentTotal(method: PaymentMethod.cashUsd, currency: Currency.usd, amount: dec('3.00')),
        PaymentTotal(
          method: PaymentMethod.mobilePayment,
          currency: Currency.ves,
          amount: dec('1575.00'),
        ),
      ],
      products: [
        ProductSales(
          productId: 2,
          productName: 'Escoba',
          quantity: dec('2'),
          salesUsd: dec('9.00'),
          salesVes: dec('1575.00'),
          costUsd: dec('6.00'),
          costVes: dec('1050.00'),
          profitUsd: dec('3.00'),
          profitVes: dec('525.00'),
        ),
      ],
    );

    await tester.enterText(field(Strings.countedUsd), '120');
    await tester.enterText(field(Strings.countedVes), '3000');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, Strings.closeCash));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, Strings.closeCash).last);
    await tester.pumpAndSettle();

    // Ventas totales en las dos monedas y cantidad de ventas.
    expect(find.text(r'$ 12,00'), findsWidgets);
    expect(find.text('Bs 2.025,00'), findsWidgets);
    expect(find.text(Strings.salesCount(2)), findsOneWidget);
    // Cobrado por forma de pago, cada una en su moneda.
    expect(find.text(Strings.paymentMethod(PaymentMethod.cashUsd)), findsOneWidget);
    expect(find.text(r'$ 3,00'), findsWidgets);
    expect(find.text('Bs 1.575,00'), findsWidgets);
    // Inversión y ganancia.
    expect(find.text('− ${Strings.investment}'), findsOneWidget);
    expect(find.text('Bs 1.350,00'), findsOneWidget);
    expect(find.text(r'$ 4,00'), findsOneWidget);
    expect(find.text('Bs 675,00'), findsOneWidget);
    // Desglose por producto, con su costo en bolívares.
    expect(find.text('Escoba'), findsOneWidget);
    expect(find.text(Strings.costAmount('Bs 1.050,00')), findsOneWidget);
    expect(find.text('Bs 525,00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('un turno sin ventas lo dice en vez de mostrar tablas vacías', (tester) async {
    await pumpClose(tester);

    await tester.enterText(field(Strings.countedUsd), '120');
    await tester.enterText(field(Strings.countedVes), '3000');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, Strings.closeCash));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, Strings.closeCash).last);
    await tester.pumpAndSettle();

    expect(find.text(Strings.noSalesInSession), findsOneWidget);
    expect(find.text(Strings.investmentAndProfit.toUpperCase()), findsNothing);
  });

  testWidgets('sin tasa activa no se puede cerrar', (tester) async {
    await pumpClose(tester, rate: null);

    expect(find.text(Strings.noRateForCount), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, Strings.closeCash)).onPressed,
      isNull,
    );
  });
}
