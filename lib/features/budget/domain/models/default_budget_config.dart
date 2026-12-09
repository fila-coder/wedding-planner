import 'budget_category.dart';

/// Recommended allocation percentages.
/// Stored as configuration — NOT embedded as magic numbers in business rules.
/// Percentages should sum to 1.0 (100%).
class DefaultBudgetConfig {
  DefaultBudgetConfig._();

  /// Recommended share of total budget per category (0.0 – 1.0).
  static const Map<BudgetCategory, double> recommendedPercentages = {
    BudgetCategory.venue: 0.25,
    BudgetCategory.food: 0.20,
    BudgetCategory.decorations: 0.10,
    BudgetCategory.photography: 0.08,
    BudgetCategory.videography: 0.05,
    BudgetCategory.makeup: 0.04,
    BudgetCategory.clothing: 0.08,
    BudgetCategory.transportation: 0.05,
    BudgetCategory.invitation: 0.03,
    BudgetCategory.entertainment: 0.05,
    BudgetCategory.other: 0.02,
    BudgetCategory.emergency: 0.05,
  };

  /// Build allocated ETB amounts from a total budget using recommended %.
  static Map<BudgetCategory, double> recommendedAmounts(double totalBudgetEtb) {
    return {
      for (final entry in recommendedPercentages.entries)
        entry.key: (totalBudgetEtb * entry.value),
    };
  }
}
