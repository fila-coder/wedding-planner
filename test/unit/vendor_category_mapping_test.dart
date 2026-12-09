import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_planner_ethiopia/core/utils/vendor_category_mapping.dart';
import 'package:wedding_planner_ethiopia/features/budget/domain/models/budget_category.dart';
import 'package:wedding_planner_ethiopia/features/timeline/domain/models/task_category.dart';
import 'package:wedding_planner_ethiopia/features/vendors/domain/models/vendor_category.dart';

void main() {
  test('task mapping covers the main service kinds', () {
    expect(
      taskCategoryForVendorCategory(VendorCategory.decorations),
      TaskCategory.decorations,
    );
    expect(
      taskCategoryForVendorCategory(VendorCategory.weddingHalls),
      TaskCategory.venue,
    );
    expect(
      taskCategoryForVendorCategory(VendorCategory.invitationPrinting),
      TaskCategory.invitations,
    );
    expect(taskCategoryForVendorCategory(VendorCategory.videography),
        TaskCategory.videography);
    expect(taskCategoryForVendorCategory(VendorCategory.musicDj),
        TaskCategory.music);
    expect(taskCategoryForVendorCategory(VendorCategory.other), isNull);
  });

  test('budget mapping covers every vendor category', () {
    for (final category in VendorCategory.values) {
      expect(budgetCategoryForVendorCategory(category), isA<BudgetCategory>());
    }
    expect(
      budgetCategoryForVendorCategory(VendorCategory.catering),
      BudgetCategory.food,
    );
    expect(
      budgetCategoryForVendorCategory(VendorCategory.musicDj),
      BudgetCategory.entertainment,
    );
    expect(
      budgetCategoryForVendorCategory(VendorCategory.other),
      BudgetCategory.other,
    );
  });
}
