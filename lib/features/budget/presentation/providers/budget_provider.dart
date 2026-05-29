import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/budget_repository_impl.dart';
import '../../domain/budget_models.dart';
import '../../domain/budget_repository.dart';

final budgetRepositoryProvider =
    Provider<BudgetRepository>((ref) => BudgetRepositoryImpl());

class BudgetNotifier extends AsyncNotifier<BudgetSnapshot> {
  @override
  Future<BudgetSnapshot> build() async {
    final repo = ref.watch(budgetRepositoryProvider);
    final sub = repo.watchSnapshot().listen((snap) {
      state = AsyncData(snap);
    });
    ref.onDispose(sub.cancel);
    return repo.getSnapshot();
  }

  Future<void> refresh() async {
    final repo = ref.read(budgetRepositoryProvider);
    state = const AsyncLoading<BudgetSnapshot>().copyWithPrevious(state);
    state = await AsyncValue.guard(repo.getSnapshot);
  }

  // PO actions
  Future<void> createPo(CreatePoInput input) =>
      ref.read(budgetRepositoryProvider).createPurchaseOrder(input);
  Future<void> approvePo(String poId) =>
      ref.read(budgetRepositoryProvider).approvePurchaseOrder(poId);
  Future<void> rejectPo(String poId, String note) => ref
      .read(budgetRepositoryProvider)
      .rejectPurchaseOrder(poId, note: note);

  // Vendor actions
  Future<void> createVendor(CreateVendorInput input) =>
      ref.read(budgetRepositoryProvider).createVendor(input);
  Future<void> updateVendor(String id, CreateVendorInput input) =>
      ref.read(budgetRepositoryProvider).updateVendor(id, input);
  Future<void> deleteVendor(String id) =>
      ref.read(budgetRepositoryProvider).deleteVendor(id);

  // Expense actions
  Future<void> submitExpense(CreateExpenseInput input) =>
      ref.read(budgetRepositoryProvider).submitExpense(input);
  Future<void> approveExpense(String id) =>
      ref.read(budgetRepositoryProvider).approveExpense(id);
  Future<void> rejectExpense(String id, String note) =>
      ref.read(budgetRepositoryProvider).rejectExpense(id, note: note);
}

final budgetProvider =
    AsyncNotifierProvider<BudgetNotifier, BudgetSnapshot>(BudgetNotifier.new);
