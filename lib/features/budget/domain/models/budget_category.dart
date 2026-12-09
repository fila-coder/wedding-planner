/// Budget categories for wedding spending.
/// Extensible — add categories without rewriting core budget logic.
enum BudgetCategory {
  venue,
  food,
  decorations,
  photography,
  videography,
  makeup,
  clothing,
  transportation,
  invitation,
  entertainment,
  other,
  emergency;

  String get firestoreValue {
    switch (this) {
      case BudgetCategory.venue:
        return 'venue';
      case BudgetCategory.food:
        return 'food';
      case BudgetCategory.decorations:
        return 'decorations';
      case BudgetCategory.photography:
        return 'photography';
      case BudgetCategory.videography:
        return 'videography';
      case BudgetCategory.makeup:
        return 'makeup';
      case BudgetCategory.clothing:
        return 'clothing';
      case BudgetCategory.transportation:
        return 'transportation';
      case BudgetCategory.invitation:
        return 'invitation';
      case BudgetCategory.entertainment:
        return 'entertainment';
      case BudgetCategory.other:
        return 'other';
      case BudgetCategory.emergency:
        return 'emergency';
    }
  }

  static BudgetCategory fromString(String? value) {
    switch (value) {
      case 'venue':
        return BudgetCategory.venue;
      case 'food':
        return BudgetCategory.food;
      case 'decorations':
        return BudgetCategory.decorations;
      case 'photography':
        return BudgetCategory.photography;
      case 'videography':
        return BudgetCategory.videography;
      case 'makeup':
        return BudgetCategory.makeup;
      case 'clothing':
        return BudgetCategory.clothing;
      case 'transportation':
        return BudgetCategory.transportation;
      case 'invitation':
        return BudgetCategory.invitation;
      case 'entertainment':
        return BudgetCategory.entertainment;
      case 'emergency':
        return BudgetCategory.emergency;
      case 'other':
      default:
        return BudgetCategory.other;
    }
  }

  static const List<BudgetCategory> all = BudgetCategory.values;
}
