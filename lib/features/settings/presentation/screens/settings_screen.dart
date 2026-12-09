import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../auth/domain/models/user_role.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

/// Settings screen: language selection and auth account actions.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final currentLocale = ref.watch(localeProvider);
    final user = ref.watch(currentUserProvider);
    final authAction = ref.watch(authControllerProvider);
    final errorColor = Theme.of(context).colorScheme.error;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 8),
          ListTile(
            title: Text(l10n.language),
            subtitle: Text(
              currentLocale.languageCode == 'am' ? l10n.amharic : l10n.english,
            ),
          ),
          RadioListTile<String>(
            title: Text(l10n.amharic),
            value: 'am',
            groupValue: currentLocale.languageCode,
            onChanged: (value) {
              if (value != null) {
                ref.read(localeProvider.notifier).setLanguageCode(value);
              }
            },
          ),
          RadioListTile<String>(
            title: Text(l10n.english),
            value: 'en',
            groupValue: currentLocale.languageCode,
            onChanged: (value) {
              if (value != null) {
                ref.read(localeProvider.notifier).setLanguageCode(value);
              }
            },
          ),
          const Divider(),
          if (user != null) ...[
            ListTile(
              title: Text(l10n.signedInAs),
              subtitle: Text(user.email),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: Text(l10n.signOut),
              onTap: authAction.isLoading
                  ? null
                  : () async {
                      await ref.read(authControllerProvider.notifier).signOut();
                      if (context.mounted) {
                        context.goNamed('welcome');
                      }
                    },
            ),
            const Divider(),
          ] else ...[
            ListTile(
              leading: const Icon(Icons.login),
              title: Text(l10n.loginTitle),
              onTap: () => context.pushNamed('login'),
            ),
            const Divider(),
          ],
          // Role-based shortcuts
          if (user?.role == UserRole.couple || user?.role == UserRole.admin) ...[
            ListTile(
              leading: const Icon(Icons.mail_outline),
              title: Text(l10n.invitationsTitle),
              onTap: () => context.pushNamed('invitations'),
            ),
            ListTile(
              leading: const Icon(Icons.how_to_reg_outlined),
              title: Text(l10n.rsvpTitle),
              onTap: () => context.pushNamed('rsvpEntry'),
            ),
            ListTile(
              leading: const Icon(Icons.analytics_outlined),
              title: Text(l10n.rsvpDashboardTitle),
              onTap: () => context.pushNamed('rsvpDashboard'),
            ),
            ListTile(
              leading: const Icon(Icons.payments_outlined),
              title: Text(l10n.paymentsTitle),
              onTap: () => context.pushNamed('payments'),
            ),
            ListTile(
              leading: const Icon(Icons.wb_sunny_outlined),
              title: Text(l10n.weddingDayModeTitle),
              onTap: () => context.pushNamed('weddingDayMode'),
            ),
            ListTile(
              leading: const Icon(Icons.event_note_outlined),
              title: Text(l10n.myBookingsTitle),
              onTap: () => context.pushNamed('myBookings'),
            ),
          ],
          if (user?.role == UserRole.vendor || user?.role == UserRole.admin) ...[
            ListTile(
              leading: const Icon(Icons.dashboard_customize_outlined),
              title: Text(l10n.vendorDashboardTitle),
              onTap: () => context.pushNamed('vendorDashboard'),
            ),
            ListTile(
              leading: const Icon(Icons.inbox_outlined),
              title: Text(l10n.vendorBookingsTitle),
              onTap: () => context.pushNamed('vendorBookings'),
            ),
            ListTile(
              leading: const Icon(Icons.payments_outlined),
              title: Text(l10n.paymentsTitle),
              onTap: () => context.pushNamed('payments'),
            ),
          ],
          if (user?.role == UserRole.admin)
            ListTile(
              leading: const Icon(Icons.admin_panel_settings_outlined),
              title: Text(l10n.adminDashboardTitle),
              onTap: () => context.pushNamed('adminDashboard'),
            ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(l10n.privacyPolicyTitle),
            onTap: () => context.pushNamed('privacyPolicy'),
          ),
          if (user != null)
            ListTile(
              leading: Icon(
                Icons.delete_forever_outlined,
                color: errorColor,
              ),
              title: Text(
                l10n.deleteAccountTitle,
                style: TextStyle(color: errorColor),
              ),
              onTap: () => context.pushNamed('deleteAccount'),
            ),
          const Divider(),
          ListTile(
            title: Text(l10n.version),
            subtitle: const Text(AppConstants.appVersion),
          ),
          const ListTile(
            title: Text(AppConstants.developedBy),
            subtitle: Text(AppConstants.developerEmail),
          ),
        ],
      ),
    );
  }
}
