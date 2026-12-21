import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/push_notification_service.dart';
import '../../../../core/utils/update_checker.dart';
import '../../../auth/domain/models/user_role.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

/// Simple splash / launch screen.
/// Firebase is already initialized in main(); this screen only
/// shows branding for the minimum splash duration, then navigates.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeAndNavigate();
  }

  Future<void> _initializeAndNavigate() async {
    // Allow the splash UI to render first
    await Future.delayed(const Duration(milliseconds: 300));

    // Minimum splash duration for branding
    await Future.delayed(AppConstants.splashDuration);

    // Wait for the saved session so signed-in users skip Welcome.
    // Get Started is only for new devices and after logout.
    final user = await ref
        .read(authStateProvider.future)
        .timeout(const Duration(seconds: 5), onTimeout: () => null)
        .catchError((_) => null);
    if (!mounted) return;
    if (user != null) {
      await UpdateChecker.checkAndPrompt(context);
      if (!mounted) return;
    }
    // A tapped push notification that launched the app wins.
    final pendingRoute = PushNotificationService.takePendingRoute();
    if (pendingRoute != null) {
      context.go(pendingRoute);
      return;
    }
    if (user == null) {
      context.goNamed('welcome');
      return;
    }
    switch (user.role) {
      case UserRole.vendor:
        context.goNamed('vendorDashboard');
      case UserRole.admin:
        context.goNamed('adminDashboard');
      case UserRole.couple:
        context.goNamed('dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite,
              size: 72,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              l10n.appTitle,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              l10n.splashLoading,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Text(
              AppConstants.developedBy,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
