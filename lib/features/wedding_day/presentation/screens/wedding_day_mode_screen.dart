import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../bookings/domain/models/booking_status.dart';
import '../providers/wedding_day_provider.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

/// Simple, large-text UI for the wedding day itself.
class WeddingDayModeScreen extends ConsumerWidget {
  const WeddingDayModeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final snapshotAsync = ref.watch(weddingDaySnapshotProvider);
    final dateFmt = DateFormat.yMMMMd();

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: Text(l10n.weddingDayModeTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(weddingDaySnapshotProvider),
          ),
        ],
      ),
      body: snapshotAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l10n.errorGeneric)),
        data: (snap) {
          if (snap == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.dashboardNoWedding,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium,
                    ),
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

          final w = snap.wedding;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              // Header
              Card(
                color: theme.colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        '${w.brideName} & ${w.groomName}',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        dateFmt.format(w.weddingDate),
                        style: theme.textTheme.titleLarge,
                      ),
                      if (w.venueName != null && w.venueName!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          w.venueName!,
                          style: theme.textTheme.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                      Text(
                        w.city,
                        style: theme.textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Ceremony & reception
              _Section(
                title: l10n.weddingDaySchedule,
                child: Column(
                  children: [
                    _BigRow(
                      icon: Icons.church_outlined,
                      label: l10n.weddingDayCeremony,
                      value: w.ceremonyTime ??
                          DateFormat.jm().format(w.weddingDate),
                    ),
                    _BigRow(
                      icon: Icons.celebration_outlined,
                      label: l10n.weddingDayReception,
                      value: w.receptionTime ?? l10n.weddingDayNotSet,
                    ),
                    _BigRow(
                      icon: Icons.place_outlined,
                      label: l10n.weddingDayVenue,
                      value: w.venueName?.isNotEmpty == true
                          ? '${w.venueName}, ${w.city}'
                          : w.city,
                    ),
                  ],
                ),
              ),

              // Important tasks
              _Section(
                title: l10n.weddingDayImportantTasks,
                child: snap.todayTasks.isEmpty
                    ? Text(l10n.weddingDayNoTasks)
                    : Column(
                        children: snap.todayTasks
                            .map(
                              (t) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.check_box_outline_blank),
                                title: Text(
                                  t.title,
                                  style: theme.textTheme.titleMedium,
                                ),
                                subtitle: t.description != null
                                    ? Text(t.description!)
                                    : null,
                              ),
                            )
                            .toList(),
                      ),
              ),

              // Vendor contacts
              _Section(
                title: l10n.weddingDayVendorContacts,
                child: snap.vendorContacts.isEmpty
                    ? Text(l10n.weddingDayNoVendors)
                    : Column(
                        children: snap.vendorContacts
                            .map(
                              (c) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.storefront),
                                title: Text(
                                  c.name,
                                  style: theme.textTheme.titleMedium,
                                ),
                                subtitle: Text(
                                  [
                                    if (c.phone != null) c.phone!,
                                    if (c.bookingStatus != null)
                                      _bookingStatus(l10n, c.bookingStatus!),
                                  ].join(' · '),
                                ),
                                trailing: c.phone != null
                                    ? IconButton(
                                        icon: const Icon(Icons.phone),
                                        onPressed: () =>
                                            _call(c.phone!),
                                      )
                                    : null,
                              ),
                            )
                            .toList(),
                      ),
              ),

              // Photography
              if (snap.photographyTasks.isNotEmpty)
                _Section(
                  title: l10n.weddingDayPhotography,
                  child: Column(
                    children: snap.photographyTasks
                        .map(
                          (t) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(t.title),
                            subtitle: t.description != null
                                ? Text(t.description!)
                                : null,
                          ),
                        )
                        .toList(),
                  ),
                ),

              // Decorations
              if (snap.decorationTasks.isNotEmpty)
                _Section(
                  title: l10n.weddingDayDecorations,
                  child: Column(
                    children: snap.decorationTasks
                        .map(
                          (t) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(t.title),
                            subtitle: t.description != null
                                ? Text(t.description!)
                                : null,
                          ),
                        )
                        .toList(),
                  ),
                ),

              // Payment reminders
              _Section(
                title: l10n.weddingDayPayments,
                child: snap.pendingPayments.isEmpty
                    ? Text(l10n.weddingDayNoPayments)
                    : Column(
                        children: snap.pendingPayments
                            .map(
                              (p) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.payments_outlined),
                                title: Text(p.vendorName),
                                subtitle: Text(
                                  NumberFormat.currency(
                                    locale: 'en_ET',
                                    symbol: 'ETB ',
                                    decimalDigits: 0,
                                  ).format(p.couplePaysEtb),
                                ),
                              ),
                            )
                            .toList(),
                      ),
              ),

              // Emergency
              _Section(
                title: l10n.weddingDayEmergency,
                child: Column(
                  children: [
                    if (w.emergencyContactName != null ||
                        w.emergencyContactPhone != null)
                      _BigRow(
                        icon: Icons.emergency_outlined,
                        label: w.emergencyContactName ??
                            l10n.weddingDayEmergency,
                        value: w.emergencyContactPhone ?? '',
                      ),
                    if (w.contactPhone != null && w.contactPhone!.isNotEmpty)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.phone_in_talk),
                        title: Text(l10n.weddingDayCouplePhone),
                        subtitle: Text(w.contactPhone!),
                        trailing: IconButton(
                          icon: const Icon(Icons.phone),
                          onPressed: () => _call(w.contactPhone!),
                        ),
                      ),
                    if ((w.emergencyContactPhone == null ||
                            w.emergencyContactPhone!.isEmpty) &&
                        (w.contactPhone == null || w.contactPhone!.isEmpty))
                      Text(l10n.weddingDayNoEmergency),
                  ],
                ),
              ),

              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => context.pushNamed('timeline'),
                icon: const Icon(Icons.checklist),
                label: Text(l10n.dashboardActionTimeline),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => context.pushNamed('myBookings'),
                icon: const Icon(Icons.event_note),
                label: Text(l10n.myBookingsTitle),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _BigRow extends StatelessWidget {
  const _BigRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.bodyMedium),
                Text(
                  value,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _bookingStatus(AppLocalizations l10n, BookingStatus s) {
  switch (s) {
    case BookingStatus.pending:
      return l10n.bookingStatusPending;
    case BookingStatus.accepted:
      return l10n.bookingStatusAccepted;
    case BookingStatus.rejected:
      return l10n.bookingStatusRejected;
    case BookingStatus.cancelled:
      return l10n.bookingStatusCancelled;
    case BookingStatus.completed:
      return l10n.bookingStatusCompleted;
  }
}

Future<void> _call(String phone) async {
  // Copy number — tel: launch needs platform-specific setup / extra package.
  await Clipboard.setData(ClipboardData(text: phone));
}
