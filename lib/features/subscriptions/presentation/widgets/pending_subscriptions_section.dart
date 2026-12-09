import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../payments/domain/models/payment_method.dart';
import '../../domain/models/vendor_subscription.dart';
import '../providers/subscription_provider.dart';

/// Admin-only list of pending subscription payments, with
/// Approve / Reject. Shown on the admin dashboard. Approval is
/// the only way a vendor's listing is extended.
class PendingSubscriptionsSection extends ConsumerWidget {
  const PendingSubscriptionsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingAsync = ref.watch(pendingSubscriptionsProvider);
    final action = ref.watch(subscriptionControllerProvider);
    final currency = NumberFormat.currency(
      locale: 'en_ET',
      symbol: 'ETB ',
      decimalDigits: 0,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Subscription payments waiting / የምዝገባ ክፍያዎች በመጠባበቅ ላይ',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        const SizedBox(height: 8),
        pendingAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => const Text('Could not load pending payments.'),
          data: (list) {
            if (list.isEmpty) {
              return const Text('No payments waiting for approval.');
            }
            return Column(
              children: list
                  .map(
                    (sub) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sub.vendorName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${sub.plan.label} · ${currency.format(sub.amountEtb)} · ${_methodLabel(sub.method)}',
                            ),
                            Text('Transaction: ${sub.transactionId}'),
                            if (sub.submittedAt != null)
                              Text(
                                'Submitted: ${DateFormat.yMMMd().format(sub.submittedAt!)}',
                              ),
                            if (sub.receiptUrl != null) ...[
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  sub.receiptUrl!,
                                  height: 120,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      const Icon(Icons.broken_image),
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton(
                                    onPressed: action.isLoading
                                        ? null
                                        : () async {
                                            final ok = await ref
                                                .read(
                                                  subscriptionControllerProvider
                                                      .notifier,
                                                )
                                                .approve(sub);
                                            if (ok && context.mounted) {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    '${sub.vendorName} approved.',
                                                  ),
                                                ),
                                              );
                                            }
                                          },
                                    child: const Text('Approve / አጽድቅ'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: action.isLoading
                                        ? null
                                        : () => _confirmReject(
                                              context,
                                              ref,
                                              sub,
                                            ),
                                    child: const Text('Reject / ውድቅ አድርግ'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

String _methodLabel(PaymentMethod method) {
  switch (method) {
    case PaymentMethod.telebirr:
      return 'Telebirr';
    case PaymentMethod.bankTransfer:
      return 'Bank transfer';
    case PaymentMethod.cash:
      return 'Cash';
    case PaymentMethod.other:
      return 'Other';
  }
}

Future<void> _confirmReject(
  BuildContext context,
  WidgetRef ref,
  VendorSubscription sub,
) async {
  final reasonCtrl = TextEditingController();
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Reject this payment?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'The vendor will be able to submit a new payment.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: reasonCtrl,
            decoration: const InputDecoration(
              labelText: 'Reason (optional) / ምክንያት',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Reject'),
        ),
      ],
    ),
  );
  if (confirmed == true && context.mounted) {
    await ref.read(subscriptionControllerProvider.notifier).reject(
          sub,
          reason: reasonCtrl.text,
        );
  }
}
