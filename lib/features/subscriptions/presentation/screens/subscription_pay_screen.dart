import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

import '../../../../core/utils/image_upload_service.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../payments/domain/models/payment_method.dart';
import '../../../vendors/presentation/providers/vendor_provider.dart';
import '../../domain/models/subscription_plan.dart';
import '../../domain/models/subscription_status.dart';
import '../../domain/models/vendor_subscription.dart';
import '../providers/subscription_provider.dart';

/// Vendor subscription payment.
///
/// The vendor pays Erkab outside the app (Telebirr / bank transfer)
/// using the details from `platform_config/subscription`, then
/// submits the transaction ID and an optional receipt screenshot.
/// The payment stays pending until an admin approves it.
class SubscriptionPayScreen extends ConsumerStatefulWidget {
  const SubscriptionPayScreen({super.key, required this.vendorId});

  final String vendorId;

  @override
  ConsumerState<SubscriptionPayScreen> createState() =>
      _SubscriptionPayScreenState();
}

class _SubscriptionPayScreenState extends ConsumerState<SubscriptionPayScreen> {
  final _txCtrl = TextEditingController();
  var _plan = SubscriptionPlan.monthly;
  var _method = PaymentMethod.telebirr;
  String? _receiptUrl;
  var _uploading = false;
  var _submitting = false;

  @override
  void dispose() {
    _txCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final vendorAsync = ref.watch(vendorDetailProvider(widget.vendorId));
    final configAsync = ref.watch(subscriptionConfigProvider);
    final subsAsync = ref.watch(vendorSubscriptionsProvider(widget.vendorId));
    final user = ref.watch(currentUserProvider);
    final currency = NumberFormat.currency(
      locale: 'en_ET',
      symbol: 'ETB ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.subscriptionPayTitle),
      ),
      body: vendorAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.subscriptionPayLoadError),
          ),
        ),
        data: (vendor) {
          if (vendor == null) {
            return Center(child: Text(l10n.subscriptionVendorNotFound));
          }
          if (user == null || vendor.ownerId != user.uid) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.subscriptionOwnerOnly,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          final pending = subsAsync.maybeWhen<List<VendorSubscription>>(
            data: (list) => list
                .where((s) => s.status == SubscriptionStatus.pending)
                .toList(),
            orElse: () => const [],
          );
          final hasPending = pending.isNotEmpty;
          final latest = subsAsync.maybeWhen(
            data: (list) => list.isEmpty ? null : list.first,
            orElse: () => null,
          );

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Text(
                vendor.businessName,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                vendor.isListed
                    ? l10n.subscriptionListed
                    : l10n.subscriptionNotListed,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.subscriptionVisibilityNote,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              if (vendor.subscriptionValidUntil != null) ...[
                const SizedBox(height: 4),
                Text(
                  l10n.subscriptionPaidUntil(
                    DateFormat.yMMMd().format(vendor.subscriptionValidUntil!),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (hasPending)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.subscriptionPendingTitle,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.subscriptionPendingTransaction(
                            pending.first.transactionId,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(l10n.subscriptionPendingWait),
                      ],
                    ),
                  ),
                ),
              if (latest != null &&
                  latest.status == SubscriptionStatus.rejected) ...[
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      l10n.subscriptionRejected(
                        latest.rejectionReason != null
                            ? ' Reason: ${latest.rejectionReason}'
                            : '',
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text(
                l10n.subscriptionChoosePlan,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              configAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => Text(l10n.subscriptionLoadPricesError),
                data: (config) {
                  return Column(
                    children: [
                      RadioListTile<SubscriptionPlan>(
                        title: Text(
                          l10n.subscriptionPlanMonthly(
                            currency.format(config.monthlyFeeEtb),
                          ),
                        ),
                        subtitle: Text(l10n.subscriptionPlanMonthlyCovers),
                        value: SubscriptionPlan.monthly,
                        groupValue: _plan,
                        onChanged: hasPending
                            ? null
                            : (v) {
                                if (v != null) setState(() => _plan = v);
                              },
                      ),
                      RadioListTile<SubscriptionPlan>(
                        title: Text(
                          l10n.subscriptionPlanAnnual(
                            currency.format(config.annualFeeEtb),
                          ),
                        ),
                        subtitle: Text(l10n.subscriptionPlanAnnualCovers),
                        value: SubscriptionPlan.annual,
                        groupValue: _plan,
                        onChanged: hasPending
                            ? null
                            : (v) {
                                if (v != null) setState(() => _plan = v);
                              },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.subscriptionPayErkabHere,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      if (!config.hasPaymentDetails)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(l10n.subscriptionDetailsNotSet),
                          ),
                        )
                      else ...[
                        if (config.telebirrNumber.isNotEmpty)
                          _PaymentDetailTile(
                            label: 'Telebirr',
                            number: config.telebirrNumber,
                            name: config.telebirrName,
                          ),
                        if (config.cbeAccountNumber.isNotEmpty)
                          _PaymentDetailTile(
                            label: 'CBE',
                            number: config.cbeAccountNumber,
                            name: config.cbeAccountName,
                          ),
                        if (config.boaAccountNumber.isNotEmpty)
                          _PaymentDetailTile(
                            label: 'Bank of Abyssinia (BOA)',
                            number: config.boaAccountNumber,
                            name: config.boaAccountName,
                          ),
                      ],
                      const SizedBox(height: 16),
                      Text(
                        l10n.subscriptionHowDidYouPay,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      RadioListTile<PaymentMethod>(
                        title: Text(l10n.paymentMethodTelebirr),
                        value: PaymentMethod.telebirr,
                        groupValue: _method,
                        onChanged: hasPending
                            ? null
                            : (v) {
                                if (v != null) setState(() => _method = v);
                              },
                      ),
                      RadioListTile<PaymentMethod>(
                        title: Text(l10n.subscriptionMethodBankTransfer),
                        value: PaymentMethod.bankTransfer,
                        groupValue: _method,
                        onChanged: hasPending
                            ? null
                            : (v) {
                                if (v != null) setState(() => _method = v);
                              },
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _txCtrl,
                        enabled: !hasPending,
                        decoration: InputDecoration(
                          labelText: l10n.subscriptionTransactionIdLabel,
                          hintText: l10n.subscriptionTransactionIdHint,
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: hasPending || _uploading
                            ? null
                            : () async {
                                final uploader = ImageUploadService();
                                final file =
                                    await uploader.pickSingleImage();
                                if (file == null) return;
                                setState(() => _uploading = true);
                                try {
                                  final url = await uploader.uploadXFile(
                                    file: file,
                                    folder: 'subscriptions/receipts',
                                  );
                                  setState(() {
                                    _receiptUrl = url;
                                    _uploading = false;
                                  });
                                } catch (_) {
                                  setState(() => _uploading = false);
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          l10n.subscriptionReceiptUploadFailed,
                                        ),
                                      ),
                                    );
                                  }
                                }
                              },
                        icon: const Icon(Icons.receipt_long_outlined),
                        label: Text(l10n.subscriptionAddReceipt),
                      ),
                      if (_uploading)
                        const Padding(
                          padding: EdgeInsets.all(12),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      if (_receiptUrl != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(l10n.subscriptionReceiptAdded),
                              ),
                              TextButton(
                                onPressed: () =>
                                    setState(() => _receiptUrl = null),
                                child: Text(l10n.subscriptionRemove),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: hasPending ||
                                _submitting ||
                                !config.hasPaymentDetails
                            ? null
                            : () async {
                                if (_txCtrl.text.trim().isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        l10n.subscriptionEnterTransactionId,
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                setState(() => _submitting = true);
                                final messenger =
                                    ScaffoldMessenger.of(context);
                                final ok = await ref
                                    .read(subscriptionControllerProvider.notifier)
                                    .submitPayment(
                                      vendorId: vendor.id,
                                      vendorName: vendor.businessName,
                                      plan: _plan,
                                      method: _method,
                                      transactionId: _txCtrl.text,
                                      receiptUrl: _receiptUrl,
                                    );
                                if (!mounted) return;
                                setState(() => _submitting = false);
                                if (ok) {
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text(l10n.subscriptionSubmitted),
                                    ),
                                  );
                                  if (context.mounted) Navigator.pop(context);
                                } else {
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text(l10n.subscriptionSubmitFailed),
                                    ),
                                  );
                                }
                              },
                        child: _submitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                l10n.subscriptionSubmitPayment(
                                  currency.format(config.feeFor(_plan)),
                                ),
                              ),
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

class _PaymentDetailTile extends StatelessWidget {
  const _PaymentDetailTile({
    required this.label,
    required this.number,
    required this.name,
  });

  final String label;
  final String number;
  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text('$label: $number'),
        subtitle: Text(name),
        trailing: IconButton(
          icon: const Icon(Icons.copy),
          tooltip: l10n.subscriptionCopyNumber,
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: number));
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                content: Text(l10n.subscriptionNumberCopied(label)),
              ),
              );
            }
          },
        ),
      ),
    );
  }
}
