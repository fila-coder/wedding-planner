import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/push_notification_service.dart';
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

    if (!mounted) return;
    // A tapped push notification that launched the app wins over
    // the normal welcome route.
    final pendingRoute = PushNotificationService.takePendingRoute();
    if (pendingRoute != null) {
      context.go(pendingRoute);
    } else {
      context.goNamed('welcome');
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
            Icon(Icons.favorite, size: 72, color: theme.colorScheme.primary),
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
            Text(l10n.splashLoading, style: theme.textTheme.bodyMedium),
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
