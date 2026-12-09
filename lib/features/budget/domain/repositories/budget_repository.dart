import '../models/budget_allocation.dart';
import '../models/expense.dart';

abstract class BudgetRepository {
  Future<List<BudgetAllocation>> getAllocations(String weddingId);

  Future<void> saveAllocations(
    String weddingId,
    List<BudgetAllocation> allocations,
  );

  Future<List<Expense>> getExpenses(String weddingId);

  Stream<List<Expense>> watchExpenses(String weddingId);

  Future<Expense> addExpense(Expense expense);

  Future<void> deleteExpense(String weddingId, String expenseId);
}
