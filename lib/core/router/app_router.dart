import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/welcome/presentation/screens/welcome_screen.dart';
import '../../features/settings/presentation/screens/delete_account_screen.dart';
import '../../features/settings/presentation/screens/privacy_policy_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/phone_sign_in_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/role_selection_screen.dart';
import '../../features/wedding/presentation/screens/create_wedding_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/budget/presentation/screens/budget_screen.dart';
import '../../features/vendors/presentation/screens/marketplace_screen.dart';
import '../../features/vendors/presentation/screens/vendor_detail_screen.dart';
import '../../features/vendors/presentation/screens/vendor_dashboard_screen.dart';
import '../../features/bookings/presentation/screens/create_booking_screen.dart';
import '../../features/bookings/presentation/screens/my_bookings_screen.dart';
import '../../features/timeline/presentation/screens/timeline_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/guests/presentation/screens/guest_list_screen.dart';
import '../../features/invitations/presentation/screens/invitations_screen.dart';
import '../../features/invitations/presentation/screens/rsvp_screen.dart';
import '../../features/invitations/presentation/screens/rsvp_dashboard_screen.dart';
import '../../features/payments/presentation/screens/payments_screen.dart';
import '../../features/subscriptions/presentation/screens/subscription_pay_screen.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/admin/presentation/screens/admin_payments_screen.dart';
import '../../features/printing/presentation/screens/print_orders_screen.dart';
import '../../features/wedding_day/presentation/screens/wedding_day_mode_screen.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  debugLogDiagnostics: true,
  routes: [
    GoRoute(path: '/', name: 'splash', builder: (c, s) => const SplashScreen()),
    GoRoute(
      path: '/welcome',
      name: 'welcome',
      builder: (c, s) => const WelcomeScreen(),
    ),
    GoRoute(
      path: '/settings',
      name: 'settings',
      builder: (c, s) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/delete-account',
      name: 'deleteAccount',
      builder: (c, s) => const DeleteAccountScreen(),
    ),
    GoRoute(
      path: '/privacy-policy',
      name: 'privacyPolicy',
      builder: (c, s) => const PrivacyPolicyScreen(),
    ),
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (c, s) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      name: 'register',
      builder: (c, s) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/phone-sign-in',
      name: 'phoneSignIn',
      builder: (c, s) => const PhoneSignInScreen(),
    ),
    GoRoute(
      path: '/choose-role',
      name: 'chooseRole',
      builder: (c, s) => const RoleSelectionScreen(),
    ),
    GoRoute(
      path: '/create-wedding',
      name: 'createWedding',
      builder: (c, s) => const CreateWeddingScreen(),
    ),
    GoRoute(
      path: '/dashboard',
      name: 'dashboard',
      builder: (c, s) => const DashboardScreen(),
    ),
    GoRoute(
      path: '/budget',
      name: 'budget',
      builder: (c, s) => const BudgetScreen(),
    ),
    GoRoute(
      path: '/marketplace',
      name: 'marketplace',
      builder: (c, s) => const MarketplaceScreen(),
    ),
    GoRoute(
      path: '/vendors/:vendorId',
      name: 'vendorDetail',
      builder:
          (c, s) =>
              VendorDetailScreen(vendorId: s.pathParameters['vendorId'] ?? ''),
    ),
    GoRoute(
      path: '/vendors/:vendorId/book',
      name: 'createBooking',
      builder:
          (c, s) =>
              CreateBookingScreen(vendorId: s.pathParameters['vendorId'] ?? ''),
    ),
    GoRoute(
      path: '/bookings',
      name: 'myBookings',
      builder: (c, s) => const MyBookingsScreen(),
    ),
    GoRoute(
      path: '/vendor-bookings',
      name: 'vendorBookings',
      builder: (c, s) => const VendorBookingsScreen(),
    ),
    GoRoute(
      path: '/timeline',
      name: 'timeline',
      builder: (c, s) => const TimelineScreen(),
    ),
    GoRoute(
      path: '/notifications',
      name: 'notifications',
      builder: (c, s) => const NotificationsScreen(),
    ),
    GoRoute(
      path: '/guests',
      name: 'guests',
      builder: (c, s) => const GuestListScreen(),
    ),
    GoRoute(
      path: '/invitations',
      name: 'invitations',
      builder: (c, s) => const InvitationsScreen(),
    ),
    GoRoute(
      path: '/rsvp-dashboard',
      name: 'rsvpDashboard',
      builder: (c, s) => const RsvpDashboardScreen(),
    ),
    GoRoute(
      path: '/payments',
      name: 'payments',
      builder: (c, s) {
        final extra = s.extra as Map<String, String?>?;
        return PaymentsScreen(
          prefillVendorId: extra?['vendorId'],
          prefillBookingId: extra?['bookingId'],
        );
      },
    ),
    GoRoute(
      path: '/subscription-pay/:vendorId',
      name: 'subscriptionPay',
      builder:
          (c, s) => SubscriptionPayScreen(
            vendorId: s.pathParameters['vendorId'] ?? '',
          ),
    ),
    GoRoute(
      path: '/vendor-dashboard',
      name: 'vendorDashboard',
      builder: (c, s) => const VendorDashboardScreen(),
    ),
    GoRoute(
      path: '/admin',
      name: 'adminDashboard',
      builder: (c, s) => const AdminDashboardScreen(),
    ),
    GoRoute(
      path: '/admin/payments',
      name: 'adminPayments',
      builder: (c, s) => const AdminPaymentsScreen(),
    ),
    GoRoute(
      path: '/print-orders',
      name: 'printOrders',
      builder: (c, s) => const PrintOrdersScreen(),
    ),
    GoRoute(
      path: '/wedding-day',
      name: 'weddingDayMode',
      builder: (c, s) => const WeddingDayModeScreen(),
    ),
    GoRoute(
      path: '/rsvp',
      name: 'rsvpEntry',
      builder: (c, s) => const RsvpScreen(),
    ),
    GoRoute(
      path: '/rsvp/:code',
      name: 'rsvp',
      builder: (c, s) => RsvpScreen(initialCode: s.pathParameters['code']),
    ),
  ],
  errorBuilder: (context, state) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l10n.pageNotFound, textAlign: TextAlign.center),
        ),
      ),
    );
  },
);
