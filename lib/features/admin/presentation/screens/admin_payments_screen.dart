import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../auth/domain/models/user_role.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../payments/domain/models/payment.dart';
import '../../../payments/domain/models/payment_method.dart';
import '../../../payments/domain/models/payment_status.dart';
import '../../../payments/presentation/providers/payment_provider.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

/// Admin fix screen: list every payment, correct one, or delete a
/// wrong record. Only users with the admin role can open it; the
/// Firestore rules also allow updates and deletes to admins only.
class AdminPaymentsScreen extends ConsumerWidget {
  const AdminPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final isAdmin = user?.role == UserRole.admin;
    final paymentsAsync = ref.watch(adminPaymentsProvider);
    final currency = NumberFormat.currency(
      locale: 'en_ET',
      symbol: 'ETB ',
      decimalDigits: 0,
    );

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.paymentsTitle)),
        body: Center(
          child: FilledButton(
            onPressed: () => context.goNamed('login'),
            child: Text(l10n.loginTitle),
          ),
        ),
      );
    }

    if (!isAdmin) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.paymentsTitle)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              l10n.adminOnly,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.paymentsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(adminPaymentsProvider),
          ),
        ],
      ),
      body: paymentsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l10n.errorGeneric)),
        data: (payments) {
          if (payments.isEmpty) {
            return Center(child: Text(l10n.paymentsEmpty));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: payments.length,
            itemBuilder: (context, i) {
              final p = payments[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(p.vendorName),
                  subtitle: Text(
                    '${_adminStatusLabel(l10n, p.status)} · '
                    '${_adminMethodLabel(l10n, p.method)} · '
                    'Payment #${p.shortId}',
                  ),
                  trailing: Text(
                    currency.format(p.baseAmountEtb),
                    style: theme.textTheme.titleSmall,
                  ),
                  onTap: () => _showAdminEditSheet(context, ref, l10n, p),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

String _adminStatusLabel(AppLocalizations l10n, PaymentStatus s) {
  switch (s) {
    case PaymentStatus.pending:
      return l10n.paymentStatusPending;
    case PaymentStatus.completed:
      return l10n.paymentStatusCompleted;
    case PaymentStatus.failed:
      return l10n.paymentStatusFailed;
    case PaymentStatus.refunded:
      return l10n.paymentStatusRefunded;
    case PaymentStatus.cancelled:
      return l10n.paymentStatusCancelled;
    case PaymentStatus.rejected:
      return l10n.paymentStatusRejected;
  }
}

String _adminMethodLabel(AppLocalizations l10n, PaymentMethod m) {
  switch (m) {
    case PaymentMethod.cash:
      return l10n.paymentMethodCash;
    case PaymentMethod.bankTransfer:
      return l10n.paymentMethodBank;
    case PaymentMethod.telebirr:
      return l10n.paymentMethodTelebirr;
    case PaymentMethod.other:
      return l10n.paymentMethodOther;
  }
}

Future<void> _showAdminEditSheet(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
  Payment payment,
) async {
  final amountCtrl = TextEditingController(
    text: payment.baseAmountEtb.toStringAsFixed(0),
  );
  final noteCtrl = TextEditingController(text: payment.note ?? '');
  PaymentMethod method = payment.method;
  PaymentStatus status = payment.status;
  bool saving = false;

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
                    'Payment #${payment.shortId}',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(payment.vendorName),
                  Text('Recorded by ${payment.createdByRole}'),
                  if (payment.createdAt != null)
                    Text(
                      '${l10n.paymentDate}: '
                      '${DateFormat.yMMMd().format(payment.createdAt!)}',
                    ),
                  if (payment.receiptImageUrl != null &&
                      payment.receiptImageUrl!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          payment.receiptImageUrl!,
                          height: 160,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.paymentBaseAmount,
                      suffixText: 'ETB',
                    ),
                    onChanged: (_) => setModal(() {}),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<PaymentMethod>(
                    value: method,
                    decoration: InputDecoration(labelText: l10n.paymentMethod),
                    items:
                        PaymentMethod.values
                            .map(
                              (m) => DropdownMenuItem(
                                value: m,
                                child: Text(_adminMethodLabel(l10n, m)),
                              ),
                            )
                            .toList(),
                    onChanged: (v) {
                      if (v != null) setModal(() => method = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<PaymentStatus>(
                    value: status,
                    decoration: InputDecoration(labelText: l10n.paymentStatus),
                    items:
                        const [
                              PaymentStatus.pending,
                              PaymentStatus.completed,
                              PaymentStatus.rejected,
                              PaymentStatus.cancelled,
                            ]
                            .map(
                              (s) => DropdownMenuItem(
                                value: s,
                                child: Text(_adminStatusLabel(l10n, s)),
                              ),
                            )
                            .toList(),
                    onChanged: (v) {
                      if (v != null) setModal(() => status = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteCtrl,
                    decoration: InputDecoration(labelText: l10n.paymentNote),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed:
                        saving
                            ? null
                            : () async {
                              final value = double.tryParse(
                                amountCtrl.text.trim().replaceAll(',', ''),
                              );
                              if (value == null || value <= 0) return;
                              setModal(() {
                                saving = true;
                              });
                              final ok = await ref
                                  .read(paymentControllerProvider.notifier)
                                  .adminUpdatePayment(
                                    original: payment,
                                    baseAmountEtb: value,
                                    method: method,
                                    status: status,
                                    note:
                                        noteCtrl.text.trim().isEmpty
                                            ? null
                                            : noteCtrl.text.trim(),
                                  );
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      ok
                                          ? l10n.paymentUpdated
                                          : l10n.errorGeneric,
                                    ),
                                  ),
                                );
                              }
                            },
                    child: Text(l10n.paymentSave),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed:
                        saving
                            ? null
                            : () async {
                              final confirm = await showDialog<bool>(
                                context: ctx,
                                builder:
                                    (dctx) => AlertDialog(
                                      content: Text(l10n.paymentDeleteConfirm),
                                      actions: [
                                        TextButton(
                                          onPressed:
                                              () => Navigator.pop(dctx, false),
                                          child: Text(l10n.paymentCancel),
                                        ),
                                        FilledButton(
                                          onPressed:
                                              () => Navigator.pop(dctx, true),
                                          child: Text(l10n.paymentDelete),
                                        ),
                                      ],
                                    ),
                              );
                              if (confirm != true) return;
                              setModal(() {
                                saving = true;
                              });
                              final ok = await ref
                                  .read(paymentControllerProvider.notifier)
                                  .adminDeletePayment(payment.id);
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      ok
                                          ? l10n.paymentDeleted
                                          : l10n.errorGeneric,
                                    ),
                                  ),
                                );
                              }
                            },
                    child: Text(l10n.paymentDelete),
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
