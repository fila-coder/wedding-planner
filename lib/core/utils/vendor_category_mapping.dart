import '../../features/budget/domain/models/budget_category.dart';
import '../../features/timeline/domain/models/task_category.dart';
import '../../features/vendors/domain/models/vendor_category.dart';

/// The timeline task category a vendor's service belongs to, if any.
///
/// A payment accepted for a vendor checks the matching task (for
/// example a decorations vendor checks "Order decorations"). Every
/// service kind has a matching task category except `other`, which
/// returns null: no task is checked.
TaskCategory? taskCategoryForVendorCategory(VendorCategory category) {
  switch (category) {
    case VendorCategory.hotels:
    case VendorCategory.weddingHalls:
    case VendorCategory.churchReligious:
      return TaskCategory.venue;
    case VendorCategory.decorations:
    case VendorCategory.flowers:
      return TaskCategory.decorations;
    case VendorCategory.photography:
      return TaskCategory.photography;
    case VendorCategory.makeup:
      return TaskCategory.makeup;
    case VendorCategory.clothing:
      return TaskCategory.clothing;
    case VendorCategory.catering:
      return TaskCategory.catering;
    case VendorCategory.invitationPrinting:
      return TaskCategory.invitations;
    case VendorCategory.videography:
      return TaskCategory.videography;
    case VendorCategory.transportation:
      return TaskCategory.transportation;
    case VendorCategory.cake:
      return TaskCategory.cake;
    case VendorCategory.musicDj:
      return TaskCategory.music;
    case VendorCategory.other:
      return null;
  }
}

/// The budget category a vendor's payment counts under.
///
/// Accepted payments are spending, so the Budget screen counts them
/// in the vendor's category (a catering payment counts as food).
BudgetCategory budgetCategoryForVendorCategory(VendorCategory category) {
  switch (category) {
    case VendorCategory.hotels:
    case VendorCategory.weddingHalls:
    case VendorCategory.churchReligious:
      return BudgetCategory.venue;
    case VendorCategory.decorations:
    case VendorCategory.flowers:
      return BudgetCategory.decorations;
    case VendorCategory.photography:
      return BudgetCategory.photography;
    case VendorCategory.videography:
      return BudgetCategory.videography;
    case VendorCategory.makeup:
      return BudgetCategory.makeup;
    case VendorCategory.clothing:
      return BudgetCategory.clothing;
    case VendorCategory.transportation:
      return BudgetCategory.transportation;
    case VendorCategory.catering:
    case VendorCategory.cake:
      return BudgetCategory.food;
    case VendorCategory.invitationPrinting:
      return BudgetCategory.invitation;
    case VendorCategory.musicDj:
      return BudgetCategory.entertainment;
    case VendorCategory.other:
      return BudgetCategory.other;
  }
}
