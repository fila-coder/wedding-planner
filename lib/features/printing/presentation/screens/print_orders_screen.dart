import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../admin/domain/models/invitation_template.dart';
import '../../../admin/presentation/providers/admin_provider.dart';
import '../../../auth/domain/models/user_role.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../vendors/domain/models/vendor.dart';
import '../../../wedding/presentation/providers/wedding_provider.dart';
import '../../domain/models/print_order_status.dart';
import '../providers/print_order_provider.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

class PrintOrdersScreen extends ConsumerWidget {
  const PrintOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final isVendor = user?.role == UserRole.vendor;
    final ordersAsync = isVendor
        ? ref.watch(vendorPrintOrdersProvider)
        : ref.watch(couplePrintOrdersProvider);
    final action = ref.watch(printOrderControllerProvider);
    final weddingAsync = ref.watch(currentWeddingProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.printOrdersTitle)),
      floatingActionButton: (!isVendor)
          ? FloatingActionButton.extended(
              onPressed: action.isLoading
                  ? null
                  : () => _showCreateSheet(context, ref, l10n),
              icon: const Icon(Icons.print),
              label: Text(l10n.printOrderCreate),
            )
          : null,
      body: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l10n.printOrdersLoadError)),
        data: (orders) {
          if (!isVendor && weddingAsync.valueOrNull == null) {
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
          if (orders.isEmpty) {
            return Center(
              child: Text(
                l10n.printOrdersEmpty,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            itemCount: orders.length,
            itemBuilder: (context, i) {
              final o = orders[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(o.vendorName),
                  subtitle: Text(
                    [
                      _status(l10n, o.status),
                      '${l10n.printQuantity}: ${o.quantity}',
                      if (o.templateTitle != null) o.templateTitle!,
                    ].join(' · '),
                  ),
                  isThreeLine: true,
                  trailing: isVendor && o.status == PrintOrderStatus.requested
                      ? PopupMenuButton<PrintOrderStatus>(
                          onSelected: (s) {
                            ref
                                .read(printOrderControllerProvider.notifier)
                                .updateStatus(orderId: o.id, status: s);
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: PrintOrderStatus.accepted,
                              child: Text(l10n.printStatusAccepted),
                            ),
                            PopupMenuItem(
                              value: PrintOrderStatus.inProgress,
                              child: Text(l10n.printStatusInProgress),
                            ),
                            PopupMenuItem(
                              value: PrintOrderStatus.completed,
                              child: Text(l10n.printStatusCompleted),
                            ),
                            PopupMenuItem(
                              value: PrintOrderStatus.cancelled,
                              child: Text(l10n.printStatusCancelled),
                            ),
                          ],
                        )
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

String _status(AppLocalizations l10n, PrintOrderStatus s) {
  switch (s) {
    case PrintOrderStatus.requested:
      return l10n.printStatusRequested;
    case PrintOrderStatus.accepted:
      return l10n.printStatusAccepted;
    case PrintOrderStatus.inProgress:
      return l10n.printStatusInProgress;
    case PrintOrderStatus.completed:
      return l10n.printStatusCompleted;
    case PrintOrderStatus.cancelled:
      return l10n.printStatusCancelled;
  }
}

Future<void> _showCreateSheet(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
) async {
  final qtyCtrl = TextEditingController(text: '100');
  final notesCtrl = TextEditingController();
  Vendor? vendor;
  InvitationTemplate? template;

  final vendors =
      ref.read(invitationPrintingVendorsProvider).valueOrNull ?? [];
  final templates =
      ref.read(invitationTemplatesProvider(true)).valueOrNull ?? [];

  // Ensure data loaded
  await ref.read(invitationPrintingVendorsProvider.future).catchError((_) => <Vendor>[]);
  await ref.read(invitationTemplatesProvider(true).future).catchError((_) => <InvitationTemplate>[]);
  final vendors2 =
      ref.read(invitationPrintingVendorsProvider).valueOrNull ?? [];
  final templates2 =
      ref.read(invitationTemplatesProvider(true)).valueOrNull ?? [];

  if (!context.mounted) return;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModal) {
          final vList = vendors2.isNotEmpty ? vendors2 : vendors;
          final tList = templates2.isNotEmpty ? templates2 : templates;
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
                    l10n.printOrderCreate,
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.printOrderHint,
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<Vendor>(
                    value: vendor,
                    decoration: InputDecoration(
                      labelText: l10n.printSelectVendor,
                    ),
                    items: vList
                        .map(
                          (v) => DropdownMenuItem(
                            value: v,
                            child: Text(v.businessName),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setModal(() => vendor = v),
                  ),
                  if (vList.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        l10n.printNoPrintingVendors,
                        style: TextStyle(
                          color: Theme.of(ctx).colorScheme.error,
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  if (tList.isNotEmpty)
                    DropdownButtonFormField<InvitationTemplate>(
                      value: template,
                      decoration: InputDecoration(
                        labelText: l10n.printSelectTemplate,
                      ),
                      items: tList
                          .map(
                            (t) => DropdownMenuItem(
                              value: t,
                              child: Text(t.title),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setModal(() => template = v),
                    ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: qtyCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.printQuantity,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: notesCtrl,
                    decoration: InputDecoration(labelText: l10n.paymentNote),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () async {
                      if (vendor == null) return;
                      final qty = int.tryParse(qtyCtrl.text.trim()) ?? 0;
                      if (qty <= 0) return;
                      final ok = await ref
                          .read(printOrderControllerProvider.notifier)
                          .createOrder(
                            vendorId: vendor!.id,
                            vendorName: vendor!.businessName,
                            quantity: qty,
                            templateId: template?.id,
                            templateTitle: template?.title,
                            notes: notesCtrl.text.trim().isEmpty
                                ? null
                                : notesCtrl.text.trim(),
                            estimatedPriceEtb: vendor!.minPriceEtb != null
                                ? vendor!.minPriceEtb! * qty
                                : null,
                          );
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (ok && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.printOrderCreated)),
                        );
                      }
                    },
                    child: Text(l10n.printOrderSubmit),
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
