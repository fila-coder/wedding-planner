import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wedding_planner_ethiopia/main.dart';

void main() {
  testWidgets('App builds under ProviderScope', (tester) async {
    // Firebase may not be configured in test; app should still construct.
    await tester.pumpWidget(const ProviderScope(child: WeddingPlannerApp()));
    // Let the splash screen's delays elapse so no timer is left pending
    // when the test ends (300ms + 2s splash duration).
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(find.byType(ProviderScope), findsOneWidget);
  });
}
