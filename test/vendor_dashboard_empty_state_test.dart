import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_planner_ethiopia/features/auth/domain/models/app_user.dart';
import 'package:wedding_planner_ethiopia/features/auth/domain/models/user_role.dart';
import 'package:wedding_planner_ethiopia/features/auth/presentation/providers/auth_provider.dart';
import 'package:wedding_planner_ethiopia/features/bookings/domain/models/booking.dart';
import 'package:wedding_planner_ethiopia/features/bookings/presentation/providers/booking_provider.dart';
import 'package:wedding_planner_ethiopia/features/payments/domain/models/payment.dart';
import 'package:wedding_planner_ethiopia/features/payments/presentation/providers/payment_provider.dart';
import 'package:wedding_planner_ethiopia/features/vendors/domain/models/vendor.dart';
import 'package:wedding_planner_ethiopia/features/vendors/presentation/providers/vendor_provider.dart';
import 'package:wedding_planner_ethiopia/features/vendors/presentation/screens/vendor_dashboard_screen.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

const _vendorUser = AppUser(
  uid: 'u1',
  email: 'vendor@test.com',
  role: UserRole.vendor,
);

Future<void> _pumpDashboard(
  WidgetTester tester, {
  required Override ownedOverride,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentUserProvider.overrideWithValue(_vendorUser),
        ownedOverride,
        vendorBookingsProvider.overrideWith((ref) async => <Booking>[]),
        vendorPaymentsProvider.overrideWith((ref) async => <Payment>[]),
      ],
      child: const MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: VendorDashboardScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'vendor with no profile sees a Create profile button in the body',
    (tester) async {
      await _pumpDashboard(
        tester,
        ownedOverride:
            ownedVendorsProvider.overrideWith((ref) async => <Vendor>[]),
      );

      expect(
        find.text(
          'No business profile yet. Create one to appear in the marketplace.',
        ),
        findsOneWidget,
      );
      // The label appears twice: the floating button and the new
      // in-body button (FilledButton.icon builds a private subtype,
      // so find.byType(FilledButton) does not match it).
      expect(find.text('Create profile'), findsWidgets);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      // The create-profile sheet opens.
      expect(find.text('Business name'), findsWidgets);
    },
  );

  testWidgets('vendor dashboard load error shows a Retry button',
      (tester) async {
    await _pumpDashboard(
      tester,
      ownedOverride: ownedVendorsProvider.overrideWith(
        (ref) async => throw Exception('denied'),
      ),
    );

    expect(
      find.text('Could not load vendors. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
  });
}
