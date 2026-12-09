import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../auth/domain/models/user_role.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../bookings/domain/models/booking_status.dart';
import '../../../bookings/presentation/providers/booking_provider.dart';
import '../../../wedding/domain/models/wedding.dart';
import '../../../wedding/domain/models/wedding_type.dart';
import '../../../wedding/presentation/providers/wedding_provider.dart';
import '../../../budget/presentation/providers/budget_provider.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

/// Main wedding dashboard — central hub after the wedding profile exists.
/// Module 4–5: summary, countdown, live budget overview.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final weddingAsync = ref.watch(currentWeddingProvider);

    if (user == null) {
      // Not signed in — send to login without side-effects mid-build.
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => context.goNamed('login'),
                child: Text(l10n.loginTitle),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dashboardTitle),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: (ref.watch(unreadNotificationCountProvider).valueOrNull ?? 0) > 0,
              label: Text('${ref.watch(unreadNotificationCountProvider).valueOrNull ?? 0}'),
              child: const Icon(Icons.notifications_outlined),
            ),
            tooltip: l10n.notificationsTitle,
            onPressed: () => context.pushNamed('notifications'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: l10n.settings,
            onPressed: () => context.pushNamed('settings'),
          ),
        ],
      ),
      body: weddingAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  l10n.errorGeneric,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => ref.invalidate(currentWeddingProvider),
                  child: Text(l10n.retry),
                ),
              ],
            ),
          ),
        ),
        data: (wedding) {
          if (wedding == null) {
            return _NoWeddingBody(l10n: l10n);
          }
          final budgetAsync = ref.watch(budgetSummaryProvider);
          final spent = budgetAsync.maybeWhen(
            data: (s) => s?.totalSpent ?? 0.0,
            orElse: () => 0.0,
          );
          return _DashboardBody(
            wedding: wedding,
            l10n: l10n,
            theme: theme,
            spent: spent,
          );
        },
      ),
    );
  }
}

class _NoWeddingBody extends StatelessWidget {
  const _NoWeddingBody({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_outline,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.dashboardNoWedding,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.goNamed('createWedding'),
              child: Text(l10n.createWeddingTitle),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardBody extends ConsumerWidget {
  const _DashboardBody({
    required this.wedding,
    required this.l10n,
    required this.theme,
    required this.spent,
  });

  final Wedding wedding;
  final AppLocalizations l10n;
  final ThemeData theme;
  final double spent;

  int get _daysUntil {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(
      wedding.weddingDate.year,
      wedding.weddingDate.month,
      wedding.weddingDate.day,
    );
    return day.difference(today).inDays;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCouple =
        ref.watch(currentUserProvider)?.role == UserRole.couple;
    final dateFormat = DateFormat.yMMMMd();
    final currency = NumberFormat.currency(
      locale: 'en_ET',
      symbol: 'ETB ',
      decimalDigits: 0,
    );

    final remaining = wedding.totalBudgetEtb - spent;

    final typeLabel = wedding.weddingType == WeddingType.hotelVenue
        ? l10n.weddingTypeHotel
        : l10n.weddingTypeChurch;

    return ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // Couple header
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(
                    Icons.favorite,
                    size: 40,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${wedding.brideName} & ${wedding.groomName}',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    dateFormat.format(wedding.weddingDate),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${wedding.city}${wedding.venueName != null && wedding.venueName!.isNotEmpty ? ' · ${wedding.venueName}' : ''}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    typeLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Countdown
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              child: Column(
                children: [
                  Text(
                    l10n.dashboardCountdown,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _daysUntil >= 0
                        ? '$_daysUntil'
                        : '0',
                    style: theme.textTheme.displayMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  Text(
                    l10n.dashboardDaysLeft,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Budget overview
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.dashboardBudgetOverview,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _BudgetRow(
                    label: l10n.dashboardBudgetTotal,
                    value: currency.format(wedding.totalBudgetEtb),
                    theme: theme,
                  ),
                  const SizedBox(height: 8),
                  _BudgetRow(
                    label: l10n.dashboardBudgetSpent,
                    value: currency.format(spent),
                    theme: theme,
                  ),
                  const Divider(height: 24),
                  _BudgetRow(
                    label: l10n.dashboardBudgetRemaining,
                    value: currency.format(remaining),
                    theme: theme,
                    emphasize: true,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${l10n.expectedGuests}: ${wedding.expectedGuests}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // My bookings — on the front page for couples.
          if (isCouple) ...[
            _MyBookingsSection(l10n: l10n, theme: theme),
            const SizedBox(height: 16),
          ],

          // Quick links (placeholders for future modules — no implementation)
          Text(
            l10n.dashboardQuickActions,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          _QuickActionTile(
            icon: Icons.mail_outline,
            label: l10n.invitationsTitle,
            onTap: () => context.pushNamed('invitations'),
          ),
          _QuickActionTile(
            icon: Icons.account_balance_wallet_outlined,
            label: l10n.dashboardActionBudget,
            onTap: () => context.pushNamed('budget'),
          ),
          _QuickActionTile(
            icon: Icons.payments_outlined,
            label: l10n.paymentsTitle,
            onTap: () => context.pushNamed('payments'),
          ),
          _QuickActionTile(
            icon: Icons.storefront_outlined,
            label: l10n.dashboardActionVendors,
            onTap: () => context.pushNamed('marketplace'),
          ),
          _QuickActionTile(
            icon: Icons.event_note_outlined,
            label: l10n.dashboardActionTimeline,
            onTap: () => context.pushNamed('timeline'),
          ),
          _QuickActionTile(
            icon: Icons.groups_outlined,
            label: l10n.dashboardActionGuests,
            onTap: () => context.pushNamed('guests'),
          ),
          _QuickActionTile(
            icon: Icons.wb_sunny_outlined,
            label: l10n.dashboardActionWeddingDay,
            onTap: () => context.pushNamed('weddingDayMode'),
          ),
        ],
    );
  }
}

class _BudgetRow extends StatelessWidget {
  const _BudgetRow({
    required this.label,
    required this.value,
    required this.theme,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final ThemeData theme;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final style = emphasize
        ? theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          )
        : theme.textTheme.bodyLarge;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: theme.colorScheme.primary),
        title: Text(label),
        trailing: onTap == null
            ? Icon(Icons.lock_outline, size: 18, color: theme.disabledColor)
            : const Icon(Icons.chevron_right),
        enabled: onTap != null,
        onTap: onTap,
      ),
    );
  }
}

/// The couple's bookings, shown on the dashboard front page.
/// Tapping the card or a booking opens the full My bookings page.
class _MyBookingsSection extends ConsumerWidget {
  const _MyBookingsSection({required this.l10n, required this.theme});

  final AppLocalizations l10n;
  final ThemeData theme;

  String _statusLabel(BookingStatus status) {
    switch (status) {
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(coupleBookingsProvider);
    final currency = NumberFormat.currency(
      locale: 'en_ET',
      symbol: 'ETB ',
      decimalDigits: 0,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => context.pushNamed('myBookings'),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.myBookingsTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
            const SizedBox(height: 8),
            bookingsAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (_, __) => Text(l10n.bookingLoadError),
              data: (bookings) {
                if (bookings.isEmpty) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.bookingEmpty),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => context.pushNamed('marketplace'),
                        child: Text(l10n.dashboardActionVendors),
                      ),
                    ],
                  );
                }
                final upcoming = [...bookings]
                  ..sort(
                    (a, b) => a.requestedDate.compareTo(b.requestedDate),
                  );
                return Column(
                  children: [
                    for (final booking in upcoming.take(3))
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: Text(booking.vendorName),
                        subtitle: Text(
                          '${DateFormat.yMMMd().format(booking.requestedDate)}'
                          '${booking.requestedTime != null && booking.requestedTime!.isNotEmpty ? ' · ${booking.requestedTime}' : ''}'
                          '${booking.priceEtb != null ? ' · ${currency.format(booking.priceEtb)}' : ''}',
                        ),
                        trailing: Text(
                          _statusLabel(booking.status),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: booking.status.isSettled
                                ? theme.colorScheme.primary
                                : booking.status == BookingStatus.pending
                                    ? theme.colorScheme.tertiary
                                    : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        onTap: () => context.pushNamed('myBookings'),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
