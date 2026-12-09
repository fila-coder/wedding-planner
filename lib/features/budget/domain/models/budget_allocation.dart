import 'budget_category.dart';

/// Planned amount for one budget category within a wedding.
class BudgetAllocation {
  const BudgetAllocation({
    required this.weddingId,
    required this.category,
    required this.allocatedEtb,
    this.updatedAt,
  });

  final String weddingId;
  final BudgetCategory category;
  final double allocatedEtb;
  final DateTime? updatedAt;

  Map<String, dynamic> toMap() => {
        'weddingId': weddingId,
        'category': category.firestoreValue,
        'allocatedEtb': allocatedEtb,
        'updatedAt': updatedAt?.toIso8601String(),
      };

  factory BudgetAllocation.fromMap(Map<String, dynamic> map) {
    return BudgetAllocation(
      weddingId: map['weddingId'] as String? ?? '',
      category: BudgetCategory.fromString(map['category'] as String?),
      allocatedEtb: (map['allocatedEtb'] as num?)?.toDouble() ?? 0,
      updatedAt: map['updatedAt'] != null
          ? DateTime.tryParse(map['updatedAt'] as String)
          : null,
    );
  }

  BudgetAllocation copyWith({
    String? weddingId,
    BudgetCategory? category,
    double? allocatedEtb,
    DateTime? updatedAt,
  }) {
    return BudgetAllocation(
      weddingId: weddingId ?? this.weddingId,
      category: category ?? this.category,
      allocatedEtb: allocatedEtb ?? this.allocatedEtb,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
