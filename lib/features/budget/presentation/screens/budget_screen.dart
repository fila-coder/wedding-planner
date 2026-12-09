import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../wedding/presentation/providers/wedding_provider.dart';
import '../../domain/models/budget_category.dart';
import '../../domain/models/budget_summary.dart';
import '../../domain/models/expense.dart';
import '../providers/budget_provider.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

/// Budget overview: totals, per-category allocation vs spent, expenses list.
class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final summaryAsync = ref.watch(budgetSummaryProvider);
    final weddingAsync = ref.watch(currentWeddingProvider);
    final action = ref.watch(budgetControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.budgetTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l10n.retry,
            onPressed: () => ref.invalidate(budgetSummaryProvider),
          ),
        ],
      ),
      floatingActionButton: weddingAsync.maybeWhen(
        data: (w) => w == null
            ? null
            : FloatingActionButton.extended(
                onPressed: action.isLoading
                    ? null
                    : () => _showAddExpenseSheet(context, ref, w.id, l10n),
                icon: const Icon(Icons.add),
                label: Text(l10n.budgetAddExpense),
              ),
        orElse: () => null,
      ),
      body: summaryAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(l10n.budgetLoadError, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => ref.invalidate(budgetSummaryProvider),
                  child: Text(l10n.retry),
                ),
              ],
            ),
          ),
        ),
        data: (summary) {
          if (summary == null) {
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
          return _BudgetBody(
            summary: summary,
            l10n: l10n,
            theme: theme,
            isLoading: action.isLoading,
            onApplyRecommended: () async {
              final wedding = await ref.read(currentWeddingProvider.future);
              if (wedding == null) return;
              await ref
                  .read(budgetControllerProvider.notifier)
                  .applyRecommendedAllocations(
                    weddingId: wedding.id,
                    totalBudgetEtb: wedding.totalBudgetEtb,
                  );
            },
            onEditAllocations: () =>
                _showEditAllocationsSheet(context, ref, summary, l10n),
            onDeleteExpense: (expense) async {
              final wedding = await ref.read(currentWeddingProvider.future);
              if (wedding == null) return;
              await ref.read(budgetControllerProvider.notifier).deleteExpense(
                    weddingId: wedding.id,
                    expenseId: expense.id,
                  );
            },
          );
        },
      ),
    );
  }

  Future<void> _showAddExpenseSheet(
    BuildContext context,
    WidgetRef ref,
    String weddingId,
    AppLocalizations l10n,
  ) async {
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    BudgetCategory category = BudgetCategory.other;
    DateTime date = DateTime.now();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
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
                      l10n.budgetAddExpense,
                      style: Theme.of(ctx).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<BudgetCategory>(
                      value: category,
                      decoration: InputDecoration(labelText: l10n.budgetCategory),
                      items: BudgetCategory.all
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(_categoryLabel(l10n, c)),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setModalState(() => category = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: amountController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      decoration: InputDecoration(
                        labelText: l10n.budgetExpenseAmount,
                        suffixText: 'ETB',
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.budgetExpenseDate),
                      subtitle: Text(DateFormat.yMMMd().format(date)),
                      trailing: const Icon(Icons.calendar_today_outlined),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: date,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) {
                          setModalState(() => date = picked);
                        }
                      },
                    ),
                    TextFormField(
                      controller: noteController,
                      decoration: InputDecoration(labelText: l10n.budgetExpenseNote),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () async {
                        final amount = double.tryParse(
                          amountController.text.trim().replaceAll(',', ''),
                        );
                        if (amount == null || amount <= 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.validationBudgetInvalid)),
                          );
                          return;
                        }
                        final ok = await ref
                            .read(budgetControllerProvider.notifier)
                            .addExpense(
                              weddingId: weddingId,
                              category: category,
                              amountEtb: amount,
                              date: date,
                              note: noteController.text.trim().isEmpty
                                  ? null
                                  : noteController.text.trim(),
                            );
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (ok && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.budgetExpenseAdded)),
                          );
                        }
                      },
                      child: Text(l10n.budgetSaveExpense),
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

  Future<void> _showEditAllocationsSheet(
    BuildContext context,
    WidgetRef ref,
    BudgetSummary summary,
    AppLocalizations l10n,
  ) async {
    // The sheet owns its TextEditingControllers (see _EditAllocationsSheet).
    // They must NOT be created here and disposed after the await below:
    // showModalBottomSheet's future can complete while a focused TextField
    // is still being deactivated, and disposing a controller it still uses
    // throws "TextEditingController was used after being disposed", which
    // then leaves an InheritedElement with dependents still registered
    // ("_dependents.isEmpty" assertion) when the sheet is dismissed by
    // tapping the background/scrim.
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _EditAllocationsSheet(
        summary: summary,
        l10n: l10n,
        onSave: (amounts) async {
          final wedding = await ref.read(currentWeddingProvider.future);
          if (wedding == null) return false;
          return ref
              .read(budgetControllerProvider.notifier)
              .saveCustomAllocations(
                weddingId: wedding.id,
                amounts: amounts,
              );
        },
      ),
    );

    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.budgetAllocationsSaved)),
      );
    }
  }
}


/// Edit-allocations sheet that owns its text controllers.
///
/// Controllers are created in [initState] and disposed in [dispose], after
/// the TextFields using them have been unmounted, so dismissing the sheet
/// (including tapping the background) can never use a disposed controller.
class _EditAllocationsSheet extends StatefulWidget {
  const _EditAllocationsSheet({
    required this.summary,
    required this.l10n,
    required this.onSave,
  });

  final BudgetSummary summary;
  final AppLocalizations l10n;
  final Future<bool> Function(Map<BudgetCategory, double> amounts) onSave;

  @override
  State<_EditAllocationsSheet> createState() => _EditAllocationsSheetState();
}

class _EditAllocationsSheetState extends State<_EditAllocationsSheet> {
  late final Map<BudgetCategory, TextEditingController> _controllers = {
    for (final c in BudgetCategory.all)
      c: TextEditingController(
        text: widget.summary.allocatedFor(c).toStringAsFixed(0),
      ),
  };

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.budgetEditAllocations,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: BudgetCategory.all.map((c) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TextField(
                      controller: _controllers[c],
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: _categoryLabel(l10n, c),
                        suffixText: 'ETB',
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            FilledButton(
              onPressed: () async {
                FocusScope.of(context).unfocus();
                final amounts = <BudgetCategory, double>{};
                for (final c in BudgetCategory.all) {
                  amounts[c] = double.tryParse(
                        _controllers[c]!.text.trim().replaceAll(',', ''),
                      ) ??
                      0;
                }
                final ok = await widget.onSave(amounts);
                if (context.mounted) Navigator.pop(context, ok);
              },
              child: Text(l10n.budgetSaveAllocations),
            ),
          ],
        ),
      ),
    );
  }
}

String _categoryLabel(AppLocalizations l10n, BudgetCategory c) {
  switch (c) {
    case BudgetCategory.venue:
      return l10n.budgetCatVenue;
    case BudgetCategory.food:
      return l10n.budgetCatFood;
    case BudgetCategory.decorations:
      return l10n.budgetCatDecorations;
    case BudgetCategory.photography:
      return l10n.budgetCatPhotography;
    case BudgetCategory.videography:
      return l10n.budgetCatVideography;
    case BudgetCategory.makeup:
      return l10n.budgetCatMakeup;
    case BudgetCategory.clothing:
      return l10n.budgetCatClothing;
    case BudgetCategory.transportation:
      return l10n.budgetCatTransportation;
    case BudgetCategory.invitation:
      return l10n.budgetCatInvitation;
    case BudgetCategory.entertainment:
      return l10n.budgetCatEntertainment;
    case BudgetCategory.other:
      return l10n.budgetCatOther;
    case BudgetCategory.emergency:
      return l10n.budgetCatEmergency;
  }
}

class _BudgetBody extends StatelessWidget {
  const _BudgetBody({
    required this.summary,
    required this.l10n,
    required this.theme,
    required this.isLoading,
    required this.onApplyRecommended,
    required this.onEditAllocations,
    required this.onDeleteExpense,
  });

  final BudgetSummary summary;
  final AppLocalizations l10n;
  final ThemeData theme;
  final bool isLoading;
  final VoidCallback onApplyRecommended;
  final VoidCallback onEditAllocations;
  final void Function(Expense expense) onDeleteExpense;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(
      locale: 'en_ET',
      symbol: 'ETB ',
      decimalDigits: 0,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      children: [
        if (summary.isOverBudget)
          Card(
            color: theme.colorScheme.errorContainer,
            child: ListTile(
              leading: Icon(Icons.warning_amber, color: theme.colorScheme.error),
              title: Text(
                l10n.budgetOverBudgetWarning,
                style: TextStyle(color: theme.colorScheme.onErrorContainer),
              ),
            ),
          ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _SummaryRow(
                  label: l10n.dashboardBudgetTotal,
                  value: currency.format(summary.totalBudgetEtb),
                ),
                const SizedBox(height: 8),
                _SummaryRow(
                  label: l10n.dashboardBudgetSpent,
                  value: currency.format(summary.totalSpent),
                ),
                const Divider(height: 24),
                _SummaryRow(
                  label: l10n.dashboardBudgetRemaining,
                  value: currency.format(summary.remaining),
                  emphasize: true,
                  color: summary.isOverBudget
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: isLoading ? null : onApplyRecommended,
                child: Text(l10n.budgetApplyRecommended),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: isLoading ? null : onEditAllocations,
                child: Text(l10n.budgetEditAllocations),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          l10n.budgetByCategory,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        ...BudgetCategory.all.map((c) {
          final allocated = summary.allocatedFor(c);
          final spent = summary.spentFor(c);
          final over = summary.isCategoryOverAllocated(c);
          final progress = allocated > 0 ? (spent / allocated).clamp(0.0, 1.5) : 0.0;
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _categoryLabel(l10n, c),
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      if (over)
                        Icon(Icons.warning_amber,
                            size: 18, color: theme.colorScheme.error),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${l10n.dashboardBudgetSpent}: ${currency.format(spent)}  ·  '
                    '${l10n.budgetAllocated}: ${currency.format(allocated)}',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: progress > 1 ? 1 : progress,
                    color: over ? theme.colorScheme.error : null,
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 16),
        Text(
          l10n.budgetRecentExpenses,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        if (summary.expenses.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              l10n.budgetNoExpenses,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          ...summary.expenses.map((e) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text(_categoryLabel(l10n, e.category)),
                subtitle: Text(
                  [
                    DateFormat.yMMMd().format(e.date),
                    if (e.note != null && e.note!.isNotEmpty) e.note,
                  ].join(' · '),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      currency.format(e.amountEtb),
                      style: theme.textTheme.titleSmall,
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: isLoading ? null : () => onDeleteExpense(e),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasize = false,
    this.color,
  });

  final String label;
  final String value;
  final bool emphasize;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = emphasize
        ? theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color ?? theme.colorScheme.primary,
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
