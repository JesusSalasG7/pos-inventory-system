import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pos_app/core/domain/enums.dart';
import 'package:pos_app/core/errors/error_messages.dart';
import 'package:pos_app/core/errors/failure.dart';
import 'package:pos_app/core/l10n/strings.dart';
import 'package:pos_app/core/storage/branch_preference_storage.dart';
import 'package:pos_app/core/theme/app_theme.dart';
import 'package:pos_app/features/exchange_rate/presentation/providers/active_rate_provider.dart';
import 'package:pos_app/features/sales/domain/entities/sale.dart';
import 'package:pos_app/features/sales/presentation/screens/sale_detail_screen.dart';

import '../mocks/fake_repositories.dart';
import '../mocks/test_fonts.dart';

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await initializeDateFormatting();
  });

  late FakeSalesRepository sales;
  bool? result;

  Sale makeSale(DateTime createdAt) => Sale(
    id: 42,
    cashSessionId: 1,
    userId: 1,
    branchCode: 'VILLA_LIBERTAD',
    customerTaxId: '',
    customerName: 'Ana Pérez',
    exchangeRateAtInvoice: dec('150'),
    totalUsd: dec('7.50'),
    totalVes: dec('1125.00'),
    createdAt: createdAt,
    details: [
      SaleDetail(
        id: 1,
        productId: 1,
        quantity: dec('1'),
        unitPriceUsd: dec('7.50'),
        subtotalUsd: dec('7.50'),
        subtotalVes: dec('1125.00'),
      ),
    ],
    payments: [
      SalePayment(
        id: 1,
        method: PaymentMethod.cashUsd,
        currency: Currency.usd,
        amount: dec('7.50'),
        approvalReference: '',
      ),
    ],
  );

  Future<void> pump(WidgetTester tester, Sale sale) async {
    tester.view.physicalSize = const Size(393, 900) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    result = null;
    sales.sales.add(sale);
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: sessionOverrides(
        auth: FakeAuthRepository(user: manager(), hasSession: true),
        branches: FakeBranchRepository([villaLibertad]),
        preference: InMemoryBranchPreferenceStorage('VILLA_LIBERTAD'),
        rate: dec('150'),
        inventory: FakeInventoryRepository(),
        sales: sales,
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
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  result = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(builder: (_) => SaleDetailScreen(sale: sale)),
                  );
                },
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
  }

  setUp(() {
    sales = FakeSalesRepository();
  });

  testWidgets('permite eliminar una venta del día actual tras confirmar', (tester) async {
    await pump(tester, makeSale(DateTime.now().toUtc()));

    expect(find.text(Strings.deleteSale), findsOneWidget);
    await tester.tap(find.text(Strings.deleteSale));
    await tester.pumpAndSettle();

    expect(find.text(Strings.deleteSaleTitle), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, Strings.deleteSale));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(sales.deletedSaleIds, [42]);
    expect(result, isTrue);
    expect(find.text(Strings.saleDeleted), findsOneWidget);
  });

  testWidgets('no muestra el botón eliminar en ventas de días anteriores', (tester) async {
    await pump(tester, makeSale(DateTime.now().toUtc().subtract(const Duration(days: 1))));

    expect(find.text(Strings.deleteSale), findsNothing);
  });

  testWidgets('muestra el error del backend si no se puede eliminar', (tester) async {
    sales.deleteFailure = Failure(
      code: 'session_already_closed',
      message: ErrorMessages.forCode('session_already_closed'),
    );
    await pump(tester, makeSale(DateTime.now().toUtc()));

    await tester.tap(find.text(Strings.deleteSale));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, Strings.deleteSale));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(result, isNull);
    expect(find.text(ErrorMessages.forCode('session_already_closed')), findsOneWidget);
  });
}
