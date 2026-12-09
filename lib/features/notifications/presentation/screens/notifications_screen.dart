import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../domain/models/app_notification.dart';
import '../../domain/models/notification_type.dart';
import '../providers/notification_provider.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final async = ref.watch(notificationsProvider);
    final hintsAsync = ref.watch(upcomingTaskDeadlineHintsProvider);
    final action = ref.watch(notificationControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notificationsTitle),
        actions: [
          TextButton(
            onPressed: action.isLoading
                ? null
                : () => ref
                    .read(notificationControllerProvider.notifier)
                    .markAllRead(),
            child: Text(l10n.notificationsMarkAllRead),
          ),
        ],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(l10n.notificationsLoadError),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => ref.invalidate(notificationsProvider),
                child: Text(l10n.retry),
              ),
            ],
          ),
        ),
        data: (items) {
          final hints = hintsAsync.valueOrNull ?? const <AppNotification>[];
          if (items.isEmpty && hints.isEmpty) {
            return Center(
              child: Text(
                l10n.notificationsEmpty,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              if (hints.isNotEmpty) ...[
                Text(
                  l10n.notificationsUpcomingDeadlines,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                ...hints.map((n) => _NotificationTile(
                      notification: n,
                      l10n: l10n,
                      isHint: true,
                      onTap: null,
                    )),
                const SizedBox(height: 16),
                Text(
                  l10n.notificationsInbox,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              if (items.isEmpty)
                Text(
                  l10n.notificationsEmpty,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              else
                ...items.map(
                  (n) => _NotificationTile(
                    notification: n,
                    l10n: l10n,
                    isHint: false,
                    onTap: n.isRead
                        ? null
                        : () => ref
                            .read(notificationControllerProvider.notifier)
                            .markRead(n.id),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.l10n,
    required this.isHint,
    this.onTap,
  });

  final AppNotification notification;
  final AppLocalizations l10n;
  final bool isHint;
  final VoidCallback? onTap;

  IconData _icon(NotificationType t) {
    switch (t) {
      case NotificationType.bookingUpdate:
        return Icons.event_available;
      case NotificationType.paymentReminder:
        return Icons.payments_outlined;
      case NotificationType.taskDeadline:
        return Icons.flag_outlined;
      case NotificationType.rsvpUpdate:
        return Icons.mail_outline;
      case NotificationType.vendorMessage:
        return Icons.storefront_outlined;
      case NotificationType.system:
        return Icons.info_outline;
    }
  }

  String _typeLabel(NotificationType t) {
    switch (t) {
      case NotificationType.bookingUpdate:
        return l10n.notificationTypeBooking;
      case NotificationType.paymentReminder:
        return l10n.notificationTypePayment;
      case NotificationType.taskDeadline:
        return l10n.notificationTypeTask;
      case NotificationType.rsvpUpdate:
        return l10n.notificationTypeRsvp;
      case NotificationType.vendorMessage:
        return l10n.notificationTypeVendor;
      case NotificationType.system:
        return l10n.notificationTypeSystem;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateStr = notification.createdAt == null
        ? ''
        : DateFormat.yMMMd().add_jm().format(notification.createdAt!);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: !isHint && !notification.isRead
          ? theme.colorScheme.primaryContainer.withOpacity(0.35)
          : null,
      child: ListTile(
        leading: Icon(_icon(notification.type)),
        title: Text(
          notification.title,
          style: TextStyle(
            fontWeight:
                notification.isRead ? FontWeight.normal : FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notification.body),
            const SizedBox(height: 4),
            Text(
              [
                _typeLabel(notification.type),
                if (dateStr.isNotEmpty) dateStr,
              ].join(' · '),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        isThreeLine: true,
        onTap: onTap,
      ),
    );
  }
}
