import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/utils/update_checker.dart';
import '../../../auth/domain/models/user_role.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

/// Welcome screen shown after splash.
/// Allows language selection and provides a simple entry point.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) UpdateChecker.checkAndPrompt(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currentLocale = ref.watch(localeProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () => context.pushNamed('settings'),
                  tooltip: l10n.settings,
                ),
              ),
              const Spacer(flex: 2),
              Icon(
                Icons.favorite,
                size: 80,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 24),
              Text(
                l10n.welcomeTitle,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.welcomeSubtitle,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const Spacer(flex: 2),
              Text(
                l10n.selectLanguage,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              _LanguageChip(
                label: l10n.amharic,
                selected: currentLocale.languageCode == 'am',
                onSelected: () =>
                    ref.read(localeProvider.notifier).setLanguageCode('am'),
              ),
              const SizedBox(height: 12),
              _LanguageChip(
                label: l10n.english,
                selected: currentLocale.languageCode == 'en',
                onSelected: () =>
                    ref.read(localeProvider.notifier).setLanguageCode('en'),
              ),
              const Spacer(),
              FilledButton(
                // Disabled while the saved session is still loading,
                // so a signed-in user is never sent to login by race.
                onPressed: ref.watch(authStateProvider).isLoading
                    ? null
                    : () {
                        final user = ref.read(currentUserProvider);
                        if (user == null) {
                          context.pushNamed('login');
                          return;
                        }
                        switch (user.role) {
                          case UserRole.vendor:
                            context.goNamed('vendorDashboard');
                          case UserRole.admin:
                            context.goNamed('adminDashboard');
                          case UserRole.couple:
                            context.pushNamed('dashboard');
                        }
                      },
                child: Text(l10n.getStarted),
              ),
              const SizedBox(height: 12),
              Text(
                AppConstants.developedBy,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      showCheckmark: true,
      selectedColor: theme.colorScheme.primaryContainer,
      checkmarkColor: theme.colorScheme.onPrimaryContainer,
      labelStyle: TextStyle(
        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
  }
}
