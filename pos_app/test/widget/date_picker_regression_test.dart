import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pos_app/core/theme/app_theme.dart';
import 'package:pos_app/features/sales/presentation/screens/sales_history_screen.dart';
import 'package:pos_app/features/statistics/presentation/widgets/stats_filter_bar.dart';

import '../mocks/fake_repositories.dart';

void main() {
  setUpAll(initializeDateFormatting);

  testWidgets('selector de fecha y rango abren sin error con TextScaler acotado', (tester) async {
    tester.view.physicalSize = const Size(393, 851) * 2.75;
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      overrides: sessionOverrides(
        auth: FakeAuthRepository(user: manager(assignedBranch: 'VILLA_LIBERTAD'), hasSession: true),
        branches: FakeBranchRepository([villaLibertad]),
        rate: Decimal.parse('150'),
      ),
    );
    addTearDown(container.dispose);
    await tester.runAsync(() => settledSession(container));

    Widget wrap(Widget child) => UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('es', 'VE'),
        supportedLocales: const [Locale('es', 'VE'), Locale('es')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) {
          final media = MediaQuery.of(context);
          return MediaQuery(
            data: media.copyWith(
              textScaler: TextScaler.linear(media.textScaler.scale(1).clamp(1.0, 1.15)),
            ),
            child: child!,
          );
        },
        home: child,
      ),
    );

    await tester.pumpWidget(wrap(const SalesHistoryScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.calendar_today_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    Navigator.of(tester.element(find.byType(DatePickerDialog))).pop();
    await tester.pumpAndSettle();

    await tester.pumpWidget(wrap(const Scaffold(body: StatsFilterBar())));
    await tester.pumpAndSettle();
    final customChip = find.byKey(const ValueKey('stats-range-custom'));
    await tester.ensureVisible(customChip);
    await tester.pumpAndSettle();
    await tester.tap(customChip);
    await tester.pumpAndSettle();
    expect(find.byType(DateRangePickerDialog), findsOneWidget);
  });
}
