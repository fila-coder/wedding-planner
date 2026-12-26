import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/image_upload_service.dart';

import '../../../guests/domain/models/guest.dart';
import '../../../guests/presentation/providers/guest_provider.dart';
import '../../../wedding/presentation/providers/wedding_provider.dart';
import '../../domain/models/invitation_status.dart';
import '../providers/invitation_provider.dart';
import 'invitation_qr_screen.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

class InvitationsScreen extends ConsumerWidget {
  const InvitationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final weddingAsync = ref.watch(currentWeddingProvider);
    final invitesAsync = ref.watch(weddingInvitationsProvider);
    final action = ref.watch(invitationControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.invitationsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(weddingInvitationsProvider),
          ),
        ],
      ),
      floatingActionButton: weddingAsync.maybeWhen(
        data: (w) => w == null
            ? null
            : FloatingActionButton.extended(
                onPressed: action.isLoading
                    ? null
                    : () => _showCreateOptions(context, ref, l10n),
                icon: const Icon(Icons.add),
                label: Text(l10n.invitationCreate),
              ),
        orElse: () => null,
      ),
      body: weddingAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l10n.errorGeneric)),
        data: (wedding) {
          if (wedding == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(l10n.dashboardNoWedding, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => context.goNamed('createWedding'),
                      child: Text(l10n.createWeddingTitle),
                    ),
                  ],
                ),
              ),
            );
          }

          return invitesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => Center(child: Text(l10n.invitationsLoadError)),
            data: (invites) {
              if (invites.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.invitationsEmpty,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                itemCount: invites.length,
                itemBuilder: (context, i) {
                  final inv = invites[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                InvitationQrScreen(invitation: inv),
                          ),
                        );
                      },
                      title: Text(
                        inv.guestName ?? l10n.invitationGeneral,
                      ),
                      subtitle: Text(
                        [
                          '${l10n.invitationCode}: ${inv.code}',
                          _statusLabel(l10n, inv.status),
                          if (inv.respondedStatus != null)
                            inv.respondedStatus!,
                        ].join(' · '),
                      ),
                      isThreeLine: true,
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) async {
                          if (value == 'qr') {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    InvitationQrScreen(invitation: inv),
                              ),
                            );
                          } else if (value == 'copy') {
                            final text = _inviteMessage(
                              l10n,
                              wedding.brideName,
                              wedding.groomName,
                              inv.code,
                            );
                            await Clipboard.setData(ClipboardData(text: text));
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(l10n.invitationCopied)),
                              );
                            }
                          } else if (value == 'sent') {
                            await ref
                                .read(invitationControllerProvider.notifier)
                                .markSent(inv);
                          } else if (value == 'rsvp') {
                            context.pushNamed(
                              'rsvp',
                              pathParameters: {'code': inv.code},
                            );
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'qr',
                            child: Text(l10n.invitationShowQr),
                          ),
                          PopupMenuItem(
                            value: 'copy',
                            child: Text(l10n.invitationCopyMessage),
                          ),
                          PopupMenuItem(
                            value: 'sent',
                            child: Text(l10n.invitationMarkSent),
                          ),
                          PopupMenuItem(
                            value: 'rsvp',
                            child: Text(l10n.invitationOpenRsvp),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

String _statusLabel(AppLocalizations l10n, InvitationStatus s) {
  switch (s) {
    case InvitationStatus.draft:
      return l10n.invitationStatusDraft;
    case InvitationStatus.sent:
      return l10n.invitationStatusSent;
    case InvitationStatus.opened:
      return l10n.invitationStatusOpened;
    case InvitationStatus.responded:
      return l10n.invitationStatusResponded;
  }
}

String _inviteMessage(
  AppLocalizations l10n,
  String bride,
  String groom,
  String code,
) {
  return l10n.invitationShareTemplate(bride, groom, code);
}

/// Optional invitation-card photo: pick one image and upload it to
/// Cloudinary. Returns null when the user cancels the picker or the
/// upload fails (the invitation is still created, without a photo).
Future<String?> _optionalInvitationPhoto(
  BuildContext context,
  AppLocalizations l10n,
) async {
  final uploader = ImageUploadService();
  final file = await uploader.pickSingleImage();
  if (file == null) return null;
  try {
    return await uploader.uploadXFile(
      file: file,
      folder: 'weddings/invitations',
    );
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.imageUploadFailed)),
      );
    }
    return null;
  }
}

Future<void> _showCreateOptions(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
) async {
  // Wait for the guest list: reading valueOrNull here raced the load
  // and showed only the general invitation when guests existed.
  final guests = await ref
      .read(weddingGuestsProvider.future)
      .catchError((_) => const <Guest>[]);
  if (!context.mounted) return;

  await showModalBottomSheet<void>(
    context: context,
    builder: (ctx) {
      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.mail_outline),
              title: Text(l10n.invitationCreateGeneral),
              onTap: () async {
                Navigator.pop(ctx);
                final photoUrl = await _optionalInvitationPhoto(
                  context,
                  l10n,
                );
                final inv = await ref
                    .read(invitationControllerProvider.notifier)
                    .createGeneral(photoUrl: photoUrl);
                if (inv != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${l10n.invitationCreated}: ${inv.code}',
                      ),
                    ),
                  );
                }
              },
            ),
            if (guests.isNotEmpty)
              ...guests.take(20).map(
                    (g) => ListTile(
                      leading: const Icon(Icons.person_outline),
                      title: Text(g.name),
                      subtitle: Text(l10n.invitationCreateForGuest),
                      onTap: () async {
                        Navigator.pop(ctx);
                        final inv = await ref
                            .read(invitationControllerProvider.notifier)
                            .createForGuest(g);
                        if (inv != null && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${l10n.invitationCreated}: ${inv.code}',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ),
          ],
          ),
        ),
      );
    },
  );
}
