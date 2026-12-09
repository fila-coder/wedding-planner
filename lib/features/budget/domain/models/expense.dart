import 'budget_category.dart';

/// An actual expense recorded against the wedding budget.
class Expense {
  const Expense({
    required this.id,
    required this.weddingId,
    required this.category,
    required this.amountEtb,
    required this.date,
    this.note,
    this.createdAt,
  });

  final String id;
  final String weddingId;
  final BudgetCategory category;
  final double amountEtb;
  final DateTime date;
  final String? note;
  final DateTime? createdAt;

  Map<String, dynamic> toMap() => {
        'weddingId': weddingId,
        'category': category.firestoreValue,
        'amountEtb': amountEtb,
        'date': date.toIso8601String(),
        'note': note,
        'createdAt': createdAt?.toIso8601String(),
      };

  factory Expense.fromMap(String id, Map<String, dynamic> map) {
    return Expense(
      id: id,
      weddingId: map['weddingId'] as String? ?? '',
      category: BudgetCategory.fromString(map['category'] as String?),
      amountEtb: (map['amountEtb'] as num?)?.toDouble() ?? 0,
      date: map['date'] != null
          ? DateTime.tryParse(map['date'] as String) ?? DateTime.now()
          : DateTime.now(),
      note: map['note'] as String?,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String)
          : null,
    );
  }
}
