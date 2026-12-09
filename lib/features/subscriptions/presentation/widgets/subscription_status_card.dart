import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../vendors/domain/models/vendor.dart';
import '../../domain/models/subscription_status.dart';
import '../providers/subscription_provider.dart';

/// The subscription card is hidden only for a paid (admin-verified)
/// vendor whose paid period still has more than [warningDays] left.
/// Trial, grace, pending approval, and expired vendors always see it,
/// so they can pay or see that payment is being checked.
bool subscriptionCardHidden({
  required bool hasPending,
  required DateTime? validUntil,
  required DateTime now,
  int warningDays = 7,
}) {
  if (hasPending) return false;
  if (validUntil != null && validUntil.isAfter(now)) {
    return validUntil.difference(now).inDays > warningDays;
  }
  return false;
}

/// Subscription status for one owned vendor profile, shown on the
/// vendor dashboard: trial days left, paid-until date, grace, or
/// expired, with a button to pay.
class SubscriptionStatusCard extends ConsumerWidget {
  const SubscriptionStatusCard({super.key, required this.vendor});

  final Vendor vendor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final configAsync = ref.watch(subscriptionConfigProvider);
    final subsAsync = ref.watch(vendorSubscriptionsProvider(vendor.id));
    final theme = Theme.of(context);

    return configAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (config) {
        final now = DateTime.now().toUtc();
        final until = config.listedUntil(
          createdAt: vendor.createdAt,
          validUntil: vendor.subscriptionValidUntil,
        );
        final daysLeft = until?.difference(now).inDays;
        final hasPending = subsAsync.maybeWhen(
          data: (list) => list.any(
            (s) => s.status == SubscriptionStatus.pending,
          ),
          orElse: () => false,
        );

        String statusText;
        if (hasPending) {
          statusText =
              'Payment waiting for admin approval / ክፍያ በመጠባበቅ ላይ ነው';
        } else if (vendor.subscriptionValidUntil != null &&
            vendor.subscriptionValidUntil!.isAfter(now)) {
          statusText =
              'Paid until ${DateFormat.yMMMd().format(vendor.subscriptionValidUntil!)} / ተክፍሏል';
        } else if (until != null && !now.isAfter(until)) {
          if (daysLeft != null && daysLeft <= config.graceDays) {
            statusText =
                'Grace period: $daysLeft day(s) left. Pay now to stay listed. / የእፎይታ ጊዜ';
          } else {
            statusText =
                'Free trial: ${daysLeft ?? 0} day(s) left / ነጻ ሙከራ';
          }
        } else {
          statusText =
              'Not listed. Pay to show this profile to couples again. / አሁን አይታይም';
        }

        if (subscriptionCardHidden(
          hasPending: hasPending,
          validUntil: vendor.subscriptionValidUntil,
          now: now,
        )) {
          return const SizedBox.shrink();
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${vendor.businessName} — Subscription / ምዝገባ',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(statusText),
                const SizedBox(height: 8),
                Text(
                  'Monthly ${NumberFormat.currency(locale: 'en_ET', symbol: 'ETB ', decimalDigits: 0).format(config.monthlyFeeEtb)} · '
                  'Annual ${NumberFormat.currency(locale: 'en_ET', symbol: 'ETB ', decimalDigits: 0).format(config.annualFeeEtb)}',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => context.pushNamed(
                    'subscriptionPay',
                    pathParameters: {'vendorId': vendor.id},
                  ),
                  icon: const Icon(Icons.payment_outlined),
                  label: const Text('Pay subscription / ክፍያ'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
