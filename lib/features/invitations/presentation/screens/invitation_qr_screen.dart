import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/constants/invitation_link_config.dart';
import '../../../wedding/presentation/providers/wedding_provider.dart';
import '../../domain/models/invitation.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

/// Shows QR code + shareable invitation link for one invitation.
class InvitationQrScreen extends ConsumerWidget {
  const InvitationQrScreen({super.key, required this.invitation});

  final Invitation invitation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final wedding = ref.watch(currentWeddingProvider).valueOrNull;
    final link = InvitationLinkConfig.linkForCode(invitation.code);
    final bride = wedding?.brideName ?? '…';
    final groom = wedding?.groomName ?? '…';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.invitationQrTitle)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Digital invitation card
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    l10n.invitationCardHeading,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$bride & $groom',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (wedding != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      MaterialLocalizations.of(context).formatFullDate(
                        wedding.weddingDate,
                      ),
                      style: theme.textTheme.bodyLarge,
                    ),
                    Text(
                      wedding.city,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (invitation.guestName != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      '${l10n.invitationForGuest}: ${invitation.guestName}',
                      style: theme.textTheme.titleSmall,
                    ),
                  ],
                  if (invitation.photoUrl != null &&
                      invitation.photoUrl!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        invitation.photoUrl!,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                    child: QrImageView(
                      data: link,
                      version: QrVersions.auto,
                      size: 200,
                      backgroundColor: Colors.white,
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: Color(0xFF000000),
                      ),
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: Color(0xFF000000),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.invitationScanHint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(l10n.invitationCode, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          SelectableText(
            invitation.code,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 16),
          Text(l10n.invitationLink, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          SelectableText(
            link,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: link));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.invitationLinkCopied)),
                );
              }
            },
            icon: const Icon(Icons.link),
            label: Text(l10n.invitationCopyLink),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              final message = l10n.invitationShareTemplate(
                bride,
                groom,
                invitation.code,
              );
              final full = '$message\n$link';
              await Clipboard.setData(ClipboardData(text: full));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.invitationCopied)),
                );
              }
            },
            icon: const Icon(Icons.copy_all),
            label: Text(l10n.invitationCopyMessage),
          ),
        ],
      ),
    );
  }
}
