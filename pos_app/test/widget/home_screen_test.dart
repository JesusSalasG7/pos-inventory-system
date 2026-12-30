import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pos_app/core/l10n/strings.dart';
import 'package:pos_app/core/theme/app_theme.dart';
import 'package:pos_app/features/home/presentation/providers/dashboard_providers.dart';
import 'package:pos_app/features/home/presentation/screens/home_screen.dart';
import 'package:pos_app/features/sales/domain/entities/sales_summary.dart';

import '../mocks/fake_repositories.dart';
import '../mocks/test_fonts.dart';

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await initializeDateFormatting();
  });

  testWidgets('la tarjeta Vendido hoy muestra el monto en dólares sujeto a tasa BCV', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 1400) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final sales = FakeSalesRepository()
      ..summary = SalesSummary(
        salesCount: 2,
        totalUsd: dec('10.00'),
        totalVes: dec('3000.00'),
        totalBcvUsd: dec('16.00'),
      );
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: sessionOverrides(
        auth: FakeAuthRepository(user: supervisor(), hasSession: true),
        branches: FakeBranchRepository([villaLibertad]),
        rate: dec('300'),
        sales: sales,
      ),
    );
    addTearDown(container.dispose);
    await tester.runAsync(() => settledSession(container));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: AppTheme.light, home: const HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(Strings.salesToday.toUpperCase()), findsOneWidget);
    expect(find.text(r'$ 16,00'), findsOneWidget);
    expect(find.text(r'$ 10,00'), findsNothing);
    expect(find.text('Bs 3.000,00'), findsOneWidget);

    sales.summary = SalesSummary(
      salesCount: 2,
      totalUsd: dec('10.00'),
      totalVes: dec('3000.00'),
      totalBcvUsd: null,
    );
    container.invalidate(todaySalesSummaryProvider);
    await tester.pumpAndSettle();

    expect(find.text(r'$ 10,00'), findsOneWidget);
  });
}
