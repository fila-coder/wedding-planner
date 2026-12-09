import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_planner_ethiopia/features/budget/domain/models/budget_allocation.dart';
import 'package:wedding_planner_ethiopia/features/budget/domain/models/budget_category.dart';
import 'package:wedding_planner_ethiopia/features/budget/domain/models/budget_summary.dart';
import 'package:wedding_planner_ethiopia/features/budget/presentation/providers/budget_provider.dart';
import 'package:wedding_planner_ethiopia/features/budget/presentation/screens/budget_screen.dart';
import 'package:wedding_planner_ethiopia/features/wedding/domain/models/wedding.dart';
import 'package:wedding_planner_ethiopia/features/wedding/domain/models/wedding_type.dart';
import 'package:wedding_planner_ethiopia/features/wedding/presentation/providers/wedding_provider.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

void main() {
  final wedding = Wedding(
    id: 'w1',
    ownerId: 'u1',
    brideName: 'Bride',
    groomName: 'Groom',
    weddingDate: DateTime(2026, 12, 20),
    weddingType: WeddingType.hotelVenue,
    city: 'Addis Ababa',
    expectedGuests: 200,
    totalBudgetEtb: 800000,
  );
  final summary = BudgetSummary(
    totalBudgetEtb: 800000,
    allocations: BudgetCategory.all
        .map((c) => BudgetAllocation(weddingId: 'w1', category: c, allocatedEtb: 50000))
        .toList(),
    expenses: const [],
  );

  Widget app() {
    return ProviderScope(
      overrides: [
        currentWeddingProvider.overrideWith((ref) async => wedding),
        budgetSummaryProvider.overrideWith((ref) async => summary),
      ],
      child: const MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: BudgetScreen(),
      ),
    );
  }

  testWidgets('edit allocations sheet dismisses on barrier tap without error', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit allocations'));
    await tester.pumpAndSettle();
    expect(find.text('Edit allocations'), findsNWidgets(2));
    // Tap the scrim/background above the sheet.
    await tester.tapAt(const Offset(200, 30));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('edit allocations sheet dismisses on barrier tap after focusing a field', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit allocations'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField).first);
    await tester.pump();
    await tester.tapAt(const Offset(200, 30));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
  });
}
