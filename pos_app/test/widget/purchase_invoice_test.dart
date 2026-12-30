import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pos_app/core/domain/category.dart';
import 'package:pos_app/core/domain/enums.dart';
import 'package:pos_app/core/l10n/strings.dart';
import 'package:pos_app/core/network/paginated.dart';
import 'package:pos_app/core/theme/app_theme.dart';
import 'package:pos_app/features/exchange_rate/domain/entities/exchange_rate.dart';
import 'package:pos_app/features/exchange_rate/presentation/providers/active_rate_provider.dart';
import 'package:pos_app/features/exchange_rate/presentation/providers/rate_history_provider.dart';
import 'package:pos_app/features/inventory/domain/entities/product.dart';
import 'package:pos_app/features/inventory/presentation/providers/inventory_providers.dart';
import 'package:pos_app/features/purchases/data/repositories/purchase_invoice_repository_impl.dart';
import 'package:pos_app/features/purchases/domain/entities/purchase_invoice.dart';
import 'package:pos_app/features/purchases/domain/repositories/purchase_invoice_repository.dart';
import 'package:pos_app/features/purchases/presentation/screens/purchase_invoice_form_screen.dart';
import 'package:pos_app/features/purchases/presentation/widgets/cost_trend_badge.dart';

import '../mocks/fake_repositories.dart';
import '../mocks/test_fonts.dart';

class _FakePurchaseInvoiceRepository implements PurchaseInvoiceRepository {
  PurchaseInvoiceDraft? lastDraft;

  @override
  Future<Paginated<PurchaseInvoice>> fetchInvoices({
    required String branchCode,
    required int page,
  }) async => const Paginated(count: 0, results: []);

  @override
  Future<PurchaseInvoice> createInvoice(PurchaseInvoiceDraft draft) async {
    lastDraft = draft;
    return PurchaseInvoice(
      id: 1,
      branchCode: draft.branchCode,
      supplierName: draft.supplierName,
      invoiceNumber: draft.invoiceNumber,
      invoiceDate: draft.invoiceDate,
      currency: draft.currency,
      totalUsd: Decimal.parse('12.50'),
      totalVes: Decimal.zero,
      notes: draft.notes,
      createdById: 1,
      createdAt: DateTime.utc(2026, 12, 29, 21),
      items: const [],
    );
  }
}

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await initializeDateFormatting();
  });

  group('compareCosts', () {
    test('detecta subida, bajada, sin cambio y costo previo cero', () {
      final up = compareCosts(previousCost: dec('1.00'), newCost: dec('1.25'));
      expect(up.trend, CostTrend.up);
      expect(up.diff, dec('0.25'));
      expect(up.percent, dec('25.0'));

      final down = compareCosts(previousCost: dec('2.00'), newCost: dec('1.80'));
      expect(down.trend, CostTrend.down);
      expect(down.diff, dec('-0.20'));
      expect(down.percent, dec('-10.0'));

      final same = compareCosts(previousCost: dec('1.50'), newCost: dec('1.50'));
      expect(same.trend, CostTrend.unchanged);

      final fromZero = compareCosts(previousCost: Decimal.zero, newCost: dec('3.00'));
      expect(fromZero.trend, CostTrend.up);
      expect(fromZero.percent, isNull);
    });
  });

  testWidgets('formulario de factura agrega producto, compara costo y calcula total', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 1800) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final chlorine = Product(
      id: 1,
      name: 'Cloro concentrado',
      category: const ProductCategory(id: 1, name: 'Limpieza'),
      unit: UnitOfMeasure.liter,
      costPriceUsd: dec('1.00'),
      salePriceUsd: dec('2.00'),
      active: true,
    );
    final inventory = FakeInventoryRepository()
      ..seed('VILLA_LIBERTAD', [stocked(chlorine, '5', minimum: '10')]);
    final invoices = _FakePurchaseInvoiceRepository();

    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        ...sessionOverrides(
          auth: FakeAuthRepository(user: manager(assignedBranch: 'VILLA_LIBERTAD'), hasSession: true),
          branches: FakeBranchRepository([villaLibertad]),
          rate: dec('100'),
          inventory: inventory,
        ),
        bcvRateProvider.overrideWith(
          (_) async => BcvRate(rate: dec('100'), updatedAt: DateTime.utc(2026, 12, 29, 12)),
        ),
        purchaseInvoiceRepositoryProvider.overrideWithValue(invoices),
      ],
    );
    addTearDown(container.dispose);
    await tester.runAsync(() async {
      await settledSession(container);
      await container.read(activeRateProvider.future);
      await container.read(inventoryCatalogProvider.future);
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('es', 'VE'),
          supportedLocales: const [Locale('es', 'VE'), Locale('es')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: const PurchaseInvoiceFormScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(Strings.addProductToInvoice));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cloro concentrado'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, Strings.quantity), '10');
    await tester.enterText(
      find.widgetWithText(TextFormField, Strings.unitCostInCurrency(Currency.usd)),
      '1,25',
    );
    await tester.pumpAndSettle();

    expect(find.text(r'Subió +$ 0,25 (+25,0%)'), findsOneWidget);
    expect(find.text(r'$ 12,50'), findsOneWidget);
    expect(find.text(Strings.costChangeSummary(1, 0)), findsOneWidget);
  });

  testWidgets('en VES usa la tasa BCV del día y muestra costo actual en Bs', (tester) async {
    tester.view.physicalSize = const Size(393, 1800) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final chlorine = Product(
      id: 1,
      name: 'Cloro concentrado',
      category: const ProductCategory(id: 1, name: 'Limpieza'),
      unit: UnitOfMeasure.liter,
      costPriceUsd: dec('1.00'),
      salePriceUsd: dec('2.00'),
      active: true,
    );
    final inventory = FakeInventoryRepository()
      ..seed('VILLA_LIBERTAD', [stocked(chlorine, '5', minimum: '10')]);
    final invoices = _FakePurchaseInvoiceRepository();

    final container = ProviderContainer(
      overrides: [
        ...sessionOverrides(
          auth: FakeAuthRepository(user: manager(assignedBranch: 'VILLA_LIBERTAD'), hasSession: true),
          branches: FakeBranchRepository([villaLibertad]),
          // Tasa activa manual distinta de la BCV: en facturas en Bs debe mandar BCV (950).
          rate: dec('1000'),
          inventory: inventory,
        ),
        bcvRateProvider.overrideWith(
          (_) async => BcvRate(rate: dec('950'), updatedAt: DateTime.utc(2026, 12, 29, 12)),
        ),
        purchaseInvoiceRepositoryProvider.overrideWithValue(invoices),
      ],
    );
    addTearDown(container.dispose);
    await tester.runAsync(() async {
      await settledSession(container);
      await container.read(activeRateProvider.future);
      await container.read(bcvRateProvider.future);
      await container.read(inventoryCatalogProvider.future);
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('es', 'VE'),
          supportedLocales: const [Locale('es', 'VE'), Locale('es')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: const PurchaseInvoiceFormScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('VES (Bs)'));
    await tester.pumpAndSettle();
    expect(find.text(r'Tasa BCV del día: Bs/$ 950,00'), findsOneWidget);

    await tester.tap(find.text(Strings.addProductToInvoice));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cloro concentrado'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Bs 950,00'), findsWidgets);

    await tester.enterText(find.widgetWithText(TextFormField, Strings.quantity), '2');
    await tester.enterText(
      find.widgetWithText(TextFormField, Strings.unitCostInCurrency(Currency.ves)),
      '1900',
    );
    await tester.pumpAndSettle();

    expect(find.text(Strings.equivalentCostUsd(r'$ 2,00', 'L')), findsOneWidget);
    expect(find.text(r'Subió +$ 1,00 (+100,0%)'), findsOneWidget);
    expect(find.text(r'$ 4,00'), findsOneWidget);
  });
}
