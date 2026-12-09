import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../wedding/presentation/providers/wedding_provider.dart';
import '../../domain/models/guest.dart';
import '../../domain/models/guest_rsvp_status.dart';
import '../../domain/models/guest_side.dart';
import '../providers/guest_provider.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

class GuestListScreen extends ConsumerWidget {
  const GuestListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final weddingAsync = ref.watch(currentWeddingProvider);
    final guestsAsync = ref.watch(filteredGuestsProvider);
    final stats = ref.watch(guestStatsProvider);
    final filter = ref.watch(guestListFilterProvider);
    final action = ref.watch(guestControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.guestsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(weddingGuestsProvider),
          ),
        ],
      ),
      floatingActionButton: weddingAsync.maybeWhen(
        data: (w) => w == null
            ? null
            : FloatingActionButton.extended(
                onPressed: action.isLoading
                    ? null
                    : () => _showGuestSheet(context, ref, l10n),
                icon: const Icon(Icons.person_add_alt_1),
                label: Text(l10n.guestAdd),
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

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _Stat(label: l10n.guestStatTotal, value: '${stats.total}'),
                        _Stat(
                          label: l10n.guestStatAttending,
                          value: '${stats.attending}',
                        ),
                        _Stat(
                          label: l10n.guestStatPending,
                          value: '${stats.pending}',
                        ),
                        _Stat(
                          label: l10n.guestStatHeadcount,
                          value: '${stats.headcount}',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: SegmentedButton<GuestListFilter>(
                  segments: [
                    ButtonSegment(
                      value: GuestListFilter.all,
                      label: Text(l10n.guestFilterAll),
                    ),
                    ButtonSegment(
                      value: GuestListFilter.bride,
                      label: Text(l10n.guestSideBride),
                    ),
                    ButtonSegment(
                      value: GuestListFilter.groom,
                      label: Text(l10n.guestSideGroom),
                    ),
                  ],
                  selected: {filter},
                  onSelectionChanged: (s) {
                    ref
                        .read(guestListFilterProvider.notifier)
                        .setFilter(s.first);
                  },
                ),
              ),
              Expanded(
                child: guestsAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, __) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(l10n.guestsLoadError),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () =>
                              ref.invalidate(weddingGuestsProvider),
                          child: Text(l10n.retry),
                        ),
                      ],
                    ),
                  ),
                  data: (guests) {
                    if (guests.isEmpty) {
                      return Center(
                        child: Text(
                          l10n.guestsEmpty,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                      itemCount: guests.length,
                      itemBuilder: (context, i) {
                        final g = guests[i];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Text(
                                g.name.isNotEmpty
                                    ? g.name[0].toUpperCase()
                                    : '?',
                              ),
                            ),
                            title: Text(g.name),
                            subtitle: Text(
                              [
                                _sideLabel(l10n, g.side),
                                _rsvpLabel(l10n, g.rsvpStatus),
                                if (g.phone != null) g.phone!,
                                if (g.plusOnes > 0)
                                  '+${g.plusOnes}',
                              ].join(' · '),
                            ),
                            trailing: PopupMenuButton<String>(
                              enabled: !action.isLoading,
                              onSelected: (value) async {
                                if (value == 'edit') {
                                  await _showGuestSheet(
                                    context,
                                    ref,
                                    l10n,
                                    existing: g,
                                  );
                                } else if (value == 'delete') {
                                  await ref
                                      .read(guestControllerProvider.notifier)
                                      .deleteGuest(g);
                                } else if (value.startsWith('rsvp_')) {
                                  final status = GuestRsvpStatus.fromString(
                                    value.substring(5),
                                  );
                                  await ref
                                      .read(guestControllerProvider.notifier)
                                      .updateGuest(
                                        g.copyWith(rsvpStatus: status),
                                      );
                                }
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text(l10n.guestEdit),
                                ),
                                PopupMenuItem(
                                  value: 'rsvp_attending',
                                  child: Text(l10n.guestRsvpAttending),
                                ),
                                PopupMenuItem(
                                  value: 'rsvp_declined',
                                  child: Text(l10n.guestRsvpDeclined),
                                ),
                                PopupMenuItem(
                                  value: 'rsvp_maybe',
                                  child: Text(l10n.guestRsvpMaybe),
                                ),
                                PopupMenuItem(
                                  value: 'rsvp_pending',
                                  child: Text(l10n.guestRsvpPending),
                                ),
                                const PopupMenuDivider(),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text(l10n.guestDelete),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(value, style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
        )),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

Future<void> _showGuestSheet(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n, {
  Guest? existing,
}) async {
  final nameCtrl = TextEditingController(text: existing?.name ?? '');
  final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
  final emailCtrl = TextEditingController(text: existing?.email ?? '');
  final notesCtrl = TextEditingController(text: existing?.notes ?? '');
  final plusCtrl =
      TextEditingController(text: '${existing?.plusOnes ?? 0}');
  GuestSide side = existing?.side ?? GuestSide.both;
  GuestRsvpStatus rsvp = existing?.rsvpStatus ?? GuestRsvpStatus.pending;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModal) {
          return Padding(
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 24,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    existing == null ? l10n.guestAdd : l10n.guestEdit,
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(labelText: l10n.guestName),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<GuestSide>(
                    value: side,
                    decoration: InputDecoration(labelText: l10n.guestSide),
                    items: GuestSide.values
                        .map(
                          (s) => DropdownMenuItem(
                            value: s,
                            child: Text(_sideLabel(l10n, s)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setModal(() => side = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<GuestRsvpStatus>(
                    value: rsvp,
                    decoration:
                        InputDecoration(labelText: l10n.guestRsvpStatus),
                    items: GuestRsvpStatus.values
                        .map(
                          (s) => DropdownMenuItem(
                            value: s,
                            child: Text(_rsvpLabel(l10n, s)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setModal(() => rsvp = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(labelText: l10n.guestPhone),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(labelText: l10n.guestEmail),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: plusCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: InputDecoration(labelText: l10n.guestPlusOnes),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: notesCtrl,
                    decoration: InputDecoration(labelText: l10n.guestNotes),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () async {
                      if (nameCtrl.text.trim().isEmpty) return;
                      final plus = int.tryParse(plusCtrl.text.trim()) ?? 0;
                      bool ok;
                      if (existing == null) {
                        ok = await ref
                            .read(guestControllerProvider.notifier)
                            .addGuest(
                              name: nameCtrl.text,
                              side: side,
                              rsvpStatus: rsvp,
                              phone: phoneCtrl.text,
                              email: emailCtrl.text,
                              plusOnes: plus,
                              notes: notesCtrl.text,
                            );
                      } else {
                        ok = await ref
                            .read(guestControllerProvider.notifier)
                            .updateGuest(
                              existing.copyWith(
                                name: nameCtrl.text.trim(),
                                side: side,
                                rsvpStatus: rsvp,
                                phone: phoneCtrl.text.trim().isEmpty
                                    ? null
                                    : phoneCtrl.text.trim(),
                                email: emailCtrl.text.trim().isEmpty
                                    ? null
                                    : emailCtrl.text.trim(),
                                plusOnes: plus,
                                notes: notesCtrl.text.trim().isEmpty
                                    ? null
                                    : notesCtrl.text.trim(),
                              ),
                            );
                      }
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (ok && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              existing == null
                                  ? l10n.guestAdded
                                  : l10n.guestUpdated,
                            ),
                          ),
                        );
                      }
                    },
                    child: Text(l10n.guestSave),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

String _sideLabel(AppLocalizations l10n, GuestSide s) {
  switch (s) {
    case GuestSide.bride:
      return l10n.guestSideBride;
    case GuestSide.groom:
      return l10n.guestSideGroom;
    case GuestSide.both:
      return l10n.guestSideBoth;
  }
}

String _rsvpLabel(AppLocalizations l10n, GuestRsvpStatus s) {
  switch (s) {
    case GuestRsvpStatus.pending:
      return l10n.guestRsvpPending;
    case GuestRsvpStatus.attending:
      return l10n.guestRsvpAttending;
    case GuestRsvpStatus.declined:
      return l10n.guestRsvpDeclined;
    case GuestRsvpStatus.maybe:
      return l10n.guestRsvpMaybe;
  }
}
