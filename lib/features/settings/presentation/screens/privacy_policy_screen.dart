import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

/// Privacy policy, shown in the app from Settings. The same text is
/// shipped as `firebase/privacy.html` for the Play Store
/// privacy-policy URL.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.privacyPolicyTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        children: [
          Text(
            l10n.privacyPolicyTitle,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.privacyLastUpdated,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Text(l10n.privacyIntro),
          _PolicySection(
            title: l10n.privacyCollectTitle,
            body: l10n.privacyCollectBody,
          ),
          _PolicySection(
            title: l10n.privacyPhotosTitle,
            body: l10n.privacyPhotosBody,
          ),
          _PolicySection(
            title: l10n.privacySharingTitle,
            body: l10n.privacySharingBody,
          ),
          _PolicySection(
            title: l10n.privacyPaymentsTitle,
            body: l10n.privacyPaymentsBody,
          ),
          _PolicySection(
            title: l10n.privacyDeleteTitle,
            body: l10n.privacyDeleteBody,
          ),
          _PolicySection(
            title: l10n.privacyContactTitle,
            body: l10n.privacyContactBody,
          ),
          const SizedBox(height: 8),
          const Text('Erkab Designs'),
          const SelectableText(AppConstants.developerEmail),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  const _PolicySection({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(body),
        ],
      ),
    );
  }
}
