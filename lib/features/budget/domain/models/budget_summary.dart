import 'budget_allocation.dart';
import 'budget_category.dart';
import 'expense.dart';

/// Aggregated view of wedding budget health.
class BudgetSummary {
  const BudgetSummary({
    required this.totalBudgetEtb,
    required this.allocations,
    required this.expenses,
    this.paymentSpentByCategory = const {},
  });

  final double totalBudgetEtb;
  final List<BudgetAllocation> allocations;
  final List<Expense> expenses;

  /// Accepted (completed) payments, grouped by budget category.
  /// Payments are spending: the couple paid for a service. Pending
  /// and rejected payments are never included here.
  final Map<BudgetCategory, double> paymentSpentByCategory;

  double get totalAllocated =>
      allocations.fold(0.0, (sum, a) => sum + a.allocatedEtb);

  double get totalSpent =>
      expenses.fold(0.0, (sum, e) => sum + e.amountEtb) +
      paymentSpentByCategory.values.fold(0.0, (sum, amount) => sum + amount);

  double get remaining => totalBudgetEtb - totalSpent;

  bool get isOverBudget => totalSpent > totalBudgetEtb;

  /// Spent amount for a single category.
  double spentFor(BudgetCategory category) {
    return expenses
            .where((e) => e.category == category)
            .fold(0.0, (sum, e) => sum + e.amountEtb) +
        (paymentSpentByCategory[category] ?? 0);
  }

  /// Allocated amount for a single category (0 if missing).
  double allocatedFor(BudgetCategory category) {
    final match = allocations.where((a) => a.category == category);
    if (match.isEmpty) return 0;
    return match.first.allocatedEtb;
  }

  /// True when category spent exceeds its allocation (if allocation > 0).
  bool isCategoryOverAllocated(BudgetCategory category) {
    final allocated = allocatedFor(category);
    if (allocated <= 0) return false;
    return spentFor(category) > allocated;
  }
}
