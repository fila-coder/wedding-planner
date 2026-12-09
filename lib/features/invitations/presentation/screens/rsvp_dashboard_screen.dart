import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../guests/presentation/providers/guest_provider.dart';
import '../../../wedding/presentation/providers/wedding_provider.dart';
import '../../domain/models/invitation.dart';
import '../../domain/models/invitation_status.dart';
import '../../domain/models/rsvp_response.dart';
import '../providers/invitation_provider.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

/// Couple-facing RSVP overview: invitation + guest response stats.
class RsvpDashboardScreen extends ConsumerWidget {
  const RsvpDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final weddingAsync = ref.watch(currentWeddingProvider);
    final summary = ref.watch(rsvpSummaryProvider);
    final invitesAsync = ref.watch(weddingInvitationsProvider);
    final generalResponsesAsync = ref.watch(weddingRsvpResponsesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.rsvpDashboardTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(weddingInvitationsProvider);
              ref.invalidate(weddingGuestsProvider);
            },
          ),
        ],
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

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Text(
                l10n.rsvpFromInvitations,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 12,
                    children: [
                      _Stat(l10n.rsvpStatTotalInvites, '${summary.invitationsTotal}'),
                      _Stat(l10n.rsvpStatResponded, '${summary.responded}'),
                      _Stat(l10n.rsvpStatOpened, '${summary.opened}'),
                      _Stat(l10n.rsvpStatPendingInvites, '${summary.pending}'),
                      _Stat(l10n.guestRsvpAttending, '${summary.attending}'),
                      _Stat(l10n.guestRsvpDeclined, '${summary.declined}'),
                      _Stat(l10n.guestRsvpMaybe, '${summary.maybe}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.rsvpFromGuests,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 12,
                    children: [
                      _Stat(l10n.guestStatAttending, '${summary.guestAttending}'),
                      _Stat(l10n.guestStatPending, '${summary.guestPending}'),
                      _Stat(l10n.guestRsvpDeclined, '${summary.guestDeclined}'),
                      _Stat(l10n.guestStatHeadcount, '${summary.headcount}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.pushNamed('invitations'),
                      child: Text(l10n.invitationsTitle),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.pushNamed('guests'),
                      child: Text(l10n.guestsTitle),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                l10n.rsvpResponses,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              invitesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => Text(l10n.invitationsLoadError),
                data: (invites) {
                  final responses = invites
                      .where((i) => i.status == InvitationStatus.responded)
                      .toList();
                  if (responses.isEmpty) {
                    return Text(
                      l10n.rsvpNoResponses,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    );
                  }
                  return Column(
                    children: responses
                        .map((i) => _ResponseTile(invitation: i, l10n: l10n))
                        .toList(),
                  );
                },
              ),
              const SizedBox(height: 24),
              generalResponsesAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
                data: (answers) {
                  if (answers.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.invitationGeneral,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...answers.map(
                        (a) => _GeneralResponseTile(response: a),
                      ),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 100,
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(label, style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _ResponseTile extends StatelessWidget {
  const _ResponseTile({required this.invitation, required this.l10n});

  final Invitation invitation;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final name = invitation.responderName ??
        invitation.guestName ??
        l10n.invitationGeneral;
    final status = invitation.respondedStatus ?? '—';
    final plus = invitation.plusOnes;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.how_to_reg),
        title: Text(name),
        subtitle: Text(
          [
            status,
            if (plus != null && plus > 0) '+$plus',
            invitation.code,
          ].join(' · '),
        ),
      ),
    );
  }
}

/// One saved answer to a general invitation. Newest first (the provider
/// sorts that way); the date is the ISO date only, no new l10n keys.
class _GeneralResponseTile extends StatelessWidget {
  const _GeneralResponseTile({required this.response});

  final RsvpResponse response;

  @override
  Widget build(BuildContext context) {
    final date = response.createdAt?.toIso8601String().substring(0, 10);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.how_to_reg),
        title: Text(response.responderName),
        subtitle: Text(
          [
            response.status.firestoreValue,
            if (response.plusOnes > 0) '+${response.plusOnes}',
            if (date != null) date,
          ].join(' · '),
        ),
      ),
    );
  }
}
