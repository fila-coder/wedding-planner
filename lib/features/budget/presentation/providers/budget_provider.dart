import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/vendor_category_mapping.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../payments/domain/models/payment_status.dart';
import '../../../payments/presentation/providers/payment_provider.dart';
import '../../../vendors/domain/repositories/vendor_repository.dart';
import '../../../vendors/presentation/providers/vendor_provider.dart';
import '../../../wedding/presentation/providers/wedding_provider.dart';
import '../../data/repositories/firestore_budget_repository.dart';
import '../../domain/models/budget_allocation.dart';
import '../../domain/models/budget_category.dart';
import '../../domain/models/budget_summary.dart';
import '../../domain/models/default_budget_config.dart';
import '../../domain/models/expense.dart';
import '../../domain/repositories/budget_repository.dart';

final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  return FirestoreBudgetRepository();
});

/// Combined budget summary for the current wedding.
final budgetSummaryProvider = FutureProvider<BudgetSummary?>((ref) async {
  final wedding = await ref.watch(currentWeddingProvider.future);
  if (wedding == null) return null;

  final repo = ref.watch(budgetRepositoryProvider);
  final allocations = await repo.getAllocations(wedding.id);
  final expenses = await repo.getExpenses(wedding.id);

  // If no allocations yet, surface recommended defaults without persisting.
  final effectiveAllocations =
      allocations.isEmpty
          ? DefaultBudgetConfig.recommendedAmounts(wedding.totalBudgetEtb)
              .entries
              .map(
                (e) => BudgetAllocation(
                  weddingId: wedding.id,
                  category: e.key,
                  allocatedEtb: e.value,
                ),
              )
              .toList()
          : allocations;

  // Accepted (completed) payments are spending too: the couple paid
  // for a service, so they count like expenses. Pending and rejected
  // payments count as zero. A failure reading payments must never
  // hide the budget, so it falls back to expenses only.
  final paymentSpentByCategory = await _acceptedPaymentSpending(
    ref,
    wedding.id,
  );

  return BudgetSummary(
    totalBudgetEtb: wedding.totalBudgetEtb,
    allocations: effectiveAllocations,
    expenses: expenses,
    paymentSpentByCategory: paymentSpentByCategory,
  );
});

/// Accepted payments for [weddingId], grouped by budget category.
Future<Map<BudgetCategory, double>> _acceptedPaymentSpending(
  FutureProviderRef<BudgetSummary?> ref,
  String weddingId,
) async {
  try {
    final user = ref.read(currentUserProvider);
    if (user == null) return const {};
    final payments = await ref
        .read(paymentRepositoryProvider)
        .getPaymentsForCouple(user.uid);
    final vendors = await ref
        .read(vendorRepositoryProvider)
        .listVendors(const VendorFilters());
    final categoryByVendorId = {
      for (final vendor in vendors) vendor.id: vendor.category,
    };
    final spent = <BudgetCategory, double>{};
    for (final payment in payments) {
      if (payment.weddingId != weddingId ||
          payment.status != PaymentStatus.completed) {
        continue;
      }
      final vendorCategory = categoryByVendorId[payment.vendorId];
      final category =
          vendorCategory == null
              ? BudgetCategory.other
              : budgetCategoryForVendorCategory(vendorCategory);
      spent[category] = (spent[category] ?? 0) + payment.baseAmountEtb;
    }
    return spent;
  } catch (e) {
    debugPrint('Budget accepted payments failed: $e');
    return const {};
  }
}

/// Live expenses stream for the current wedding.
final expensesStreamProvider = StreamProvider<List<Expense>>((ref) {
  final weddingAsync = ref.watch(currentWeddingProvider);
  return weddingAsync.when(
    data: (wedding) {
      if (wedding == null) return Stream.value(const <Expense>[]);
      return ref.watch(budgetRepositoryProvider).watchExpenses(wedding.id);
    },
    loading: () => Stream.value(const <Expense>[]),
    error: (_, __) => Stream.value(const <Expense>[]),
  );
});

enum BudgetActionStatus { idle, loading, success, error }

class BudgetActionState {
  const BudgetActionState({
    this.status = BudgetActionStatus.idle,
    this.errorMessage,
  });

  final BudgetActionStatus status;
  final String? errorMessage;

  bool get isLoading => status == BudgetActionStatus.loading;

  BudgetActionState copyWith({
    BudgetActionStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return BudgetActionState(
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class BudgetController extends Notifier<BudgetActionState> {
  @override
  BudgetActionState build() => const BudgetActionState();

  BudgetRepository get _repo => ref.read(budgetRepositoryProvider);

  /// Apply recommended allocation percentages and persist.
  Future<bool> applyRecommendedAllocations({
    required String weddingId,
    required double totalBudgetEtb,
  }) async {
    state = state.copyWith(
      status: BudgetActionStatus.loading,
      clearError: true,
    );
    try {
      final amounts = DefaultBudgetConfig.recommendedAmounts(totalBudgetEtb);
      final list =
          amounts.entries
              .map(
                (e) => BudgetAllocation(
                  weddingId: weddingId,
                  category: e.key,
                  allocatedEtb: e.value,
                ),
              )
              .toList();
      await _repo.saveAllocations(weddingId, list);
      state = state.copyWith(status: BudgetActionStatus.success);
      ref.invalidate(budgetSummaryProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: BudgetActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  /// Save custom allocation amounts (ETB per category).
  Future<bool> saveCustomAllocations({
    required String weddingId,
    required Map<BudgetCategory, double> amounts,
  }) async {
    state = state.copyWith(
      status: BudgetActionStatus.loading,
      clearError: true,
    );
    try {
      final list =
          amounts.entries
              .map(
                (e) => BudgetAllocation(
                  weddingId: weddingId,
                  category: e.key,
                  allocatedEtb: e.value,
                ),
              )
              .toList();
      await _repo.saveAllocations(weddingId, list);
      state = state.copyWith(status: BudgetActionStatus.success);
      ref.invalidate(budgetSummaryProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: BudgetActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> addExpense({
    required String weddingId,
    required BudgetCategory category,
    required double amountEtb,
    required DateTime date,
    String? note,
  }) async {
    state = state.copyWith(
      status: BudgetActionStatus.loading,
      clearError: true,
    );
    try {
      await _repo.addExpense(
        Expense(
          id: '',
          weddingId: weddingId,
          category: category,
          amountEtb: amountEtb,
          date: date,
          note: note,
        ),
      );
      state = state.copyWith(status: BudgetActionStatus.success);
      ref.invalidate(budgetSummaryProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: BudgetActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> deleteExpense({
    required String weddingId,
    required String expenseId,
  }) async {
    state = state.copyWith(
      status: BudgetActionStatus.loading,
      clearError: true,
    );
    try {
      await _repo.deleteExpense(weddingId, expenseId);
      state = state.copyWith(status: BudgetActionStatus.success);
      ref.invalidate(budgetSummaryProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: BudgetActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }
}

final budgetControllerProvider =
    NotifierProvider<BudgetController, BudgetActionState>(BudgetController.new);
