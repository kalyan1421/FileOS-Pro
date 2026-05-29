import 'dart:async';

import '../../../core/services/supabase_service.dart';
import '../domain/budget_models.dart';
import '../domain/budget_repository.dart';
import 'budget_mock_data.dart';

/// Budget repository.
///
/// Phase 3 ships the in-memory mock implementation. Mutations update the
/// in-memory cache and emit on the watch stream so the UI feels live. When
/// Supabase is configured (Phase 4+), the same interface will be backed by
/// the `budget_heads`, `purchase_orders`, `vendors`, `expenses` tables.
class BudgetRepositoryImpl implements BudgetRepository {
  BudgetSnapshot _snapshot = BudgetMockData.build();
  final _controller = StreamController<BudgetSnapshot>.broadcast();

  void _emit() => _controller.add(_snapshot);

  @override
  Future<BudgetSnapshot> getSnapshot() async {
    if (!SupabaseService.isInitialized) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      return _snapshot;
    }
    // TODO(phase-supabase): SELECT from budget_heads, vendors, purchase_orders,
    // expenses joined by project_id; assemble snapshot.
    return _snapshot;
  }

  @override
  Stream<BudgetSnapshot> watchSnapshot() async* {
    yield await getSnapshot();
    yield* _controller.stream;
  }

  // ── PURCHASE ORDERS ────────────────────────────────────────────────

  @override
  Future<void> createPurchaseOrder(CreatePoInput input) async {
    final vendor =
        _snapshot.vendors.firstWhere((v) => v.id == input.vendorId);
    final dept =
        _snapshot.departments.firstWhere((d) => d.id == input.budgetHeadId);

    final initialStatus = _initialStatus(input.amount);
    final newPo = PurchaseOrder(
      id: 'po-${DateTime.now().microsecondsSinceEpoch}',
      poNumber: 'PO-${_nextPoSequence()}',
      vendorId: vendor.id,
      vendorName: vendor.name,
      budgetHeadId: dept.id,
      deptCode: dept.code,
      deptName: dept.name,
      description: input.description,
      amount: input.amount,
      urgency: input.urgency,
      status: initialStatus,
      requestedBy: 'You',
      requestedAt: DateTime.now(),
    );

    _snapshot = _withPurchaseOrders([newPo, ..._snapshot.purchaseOrders]);
    _emit();
  }

  @override
  Future<void> approvePurchaseOrder(String poId, {String? note}) async {
    _snapshot = _withPurchaseOrders([
      for (final po in _snapshot.purchaseOrders)
        if (po.id == poId)
          po.copyWith(
            status: PoStatus.approved,
            approvedBy: 'You',
            approvedAt: DateTime.now(),
          )
        else
          po,
    ]);
    _emit();
  }

  @override
  Future<void> rejectPurchaseOrder(String poId, {required String note}) async {
    _snapshot = _withPurchaseOrders([
      for (final po in _snapshot.purchaseOrders)
        if (po.id == poId)
          po.copyWith(
            status: PoStatus.rejected,
            approvedBy: 'You',
            approvedAt: DateTime.now(),
            rejectionNote: note,
          )
        else
          po,
    ]);
    _emit();
  }

  // ── VENDORS ────────────────────────────────────────────────────────

  @override
  Future<void> createVendor(CreateVendorInput input) async {
    final v = Vendor(
      id: 'v-${DateTime.now().microsecondsSinceEpoch}',
      name: input.name,
      gstin: input.gstin,
      pan: input.pan,
      category: input.category,
      contactName: input.contactName,
      contactPhone: input.contactPhone,
    );
    _snapshot = _withVendors([..._snapshot.vendors, v]);
    _emit();
  }

  @override
  Future<void> updateVendor(String id, CreateVendorInput input) async {
    _snapshot = _withVendors([
      for (final v in _snapshot.vendors)
        if (v.id == id)
          Vendor(
            id: v.id,
            name: input.name,
            gstin: input.gstin,
            pan: input.pan,
            category: input.category,
            contactName: input.contactName,
            contactPhone: input.contactPhone,
            totalSpent: v.totalSpent,
            poCount: v.poCount,
          )
        else
          v,
    ]);
    _emit();
  }

  @override
  Future<void> deleteVendor(String id) async {
    _snapshot =
        _withVendors(_snapshot.vendors.where((v) => v.id != id).toList());
    _emit();
  }

  // ── EXPENSES ───────────────────────────────────────────────────────

  @override
  Future<void> submitExpense(CreateExpenseInput input) async {
    final newExpense = Expense(
      id: 'e-${DateTime.now().microsecondsSinceEpoch}',
      category: input.category,
      amount: input.amount,
      vendorName: input.vendorName,
      description: input.description,
      receiptUrl: input.receiptUrl,
      ocrExtracted: input.receiptUrl != null,
      requestedBy: 'You',
      expenseDate: input.expenseDate,
      status: ExpenseStatus.pending,
    );

    final pc = _snapshot.pettyCash;
    final receipts = [newExpense, ...pc.recentExpenses];
    final receiptsTotal =
        receipts.fold<double>(0, (s, e) => s + e.amount);
    final updated = PettyCashSummary(
      advance: pc.advance,
      receiptsTotal: receiptsTotal,
      outstanding: pc.advance - receiptsTotal,
      receiptCount: receipts.length,
      recentExpenses: receipts.take(20).toList(),
    );

    _snapshot = _withPettyCash(updated);
    _emit();
  }

  @override
  Future<void> approveExpense(String expenseId) async {
    final pc = _snapshot.pettyCash;
    final updated = PettyCashSummary(
      advance: pc.advance,
      receiptsTotal: pc.receiptsTotal,
      outstanding: pc.outstanding,
      receiptCount: pc.receiptCount,
      recentExpenses: [
        for (final e in pc.recentExpenses)
          if (e.id == expenseId)
            Expense(
              id: e.id,
              category: e.category,
              amount: e.amount,
              vendorName: e.vendorName,
              description: e.description,
              receiptUrl: e.receiptUrl,
              ocrExtracted: e.ocrExtracted,
              requestedBy: e.requestedBy,
              expenseDate: e.expenseDate,
              status: ExpenseStatus.approved,
            )
          else
            e,
      ],
    );
    _snapshot = _withPettyCash(updated);
    _emit();
  }

  @override
  Future<void> rejectExpense(String expenseId, {required String note}) async {
    final pc = _snapshot.pettyCash;
    final updated = PettyCashSummary(
      advance: pc.advance,
      receiptsTotal: pc.receiptsTotal,
      outstanding: pc.outstanding,
      receiptCount: pc.receiptCount,
      recentExpenses: [
        for (final e in pc.recentExpenses)
          if (e.id == expenseId)
            Expense(
              id: e.id,
              category: e.category,
              amount: e.amount,
              vendorName: e.vendorName,
              description: e.description,
              receiptUrl: e.receiptUrl,
              ocrExtracted: e.ocrExtracted,
              requestedBy: e.requestedBy,
              expenseDate: e.expenseDate,
              status: ExpenseStatus.rejected,
            )
          else
            e,
      ],
    );
    _snapshot = _withPettyCash(updated);
    _emit();
  }

  // ── helpers ────────────────────────────────────────────────────────

  PoStatus _initialStatus(double amount) {
    if (amount < 10000) return PoStatus.approved;
    if (amount < 100000) return PoStatus.pendingLp;
    return PoStatus.pendingProducer;
  }

  String _nextPoSequence() {
    final maxNum = _snapshot.purchaseOrders.fold<int>(0, (max, po) {
      final parts = po.poNumber.split('-');
      if (parts.length < 3) return max;
      final n = int.tryParse(parts.last) ?? 0;
      return n > max ? n : max;
    });
    return '2026-${(maxNum + 1).toString().padLeft(4, '0')}';
  }

  BudgetSnapshot _withPurchaseOrders(List<PurchaseOrder> pos) =>
      BudgetSnapshot(
        totalAllocated: _snapshot.totalAllocated,
        totalSpent: _snapshot.totalSpent,
        totalCommitted: _snapshot.totalCommitted,
        contingency: _snapshot.contingency,
        departments: _snapshot.departments,
        purchaseOrders: pos,
        vendors: _snapshot.vendors,
        pettyCash: _snapshot.pettyCash,
      );

  BudgetSnapshot _withVendors(List<Vendor> vendors) => BudgetSnapshot(
        totalAllocated: _snapshot.totalAllocated,
        totalSpent: _snapshot.totalSpent,
        totalCommitted: _snapshot.totalCommitted,
        contingency: _snapshot.contingency,
        departments: _snapshot.departments,
        purchaseOrders: _snapshot.purchaseOrders,
        vendors: vendors,
        pettyCash: _snapshot.pettyCash,
      );

  BudgetSnapshot _withPettyCash(PettyCashSummary pc) => BudgetSnapshot(
        totalAllocated: _snapshot.totalAllocated,
        totalSpent: _snapshot.totalSpent,
        totalCommitted: _snapshot.totalCommitted,
        contingency: _snapshot.contingency,
        departments: _snapshot.departments,
        purchaseOrders: _snapshot.purchaseOrders,
        vendors: _snapshot.vendors,
        pettyCash: pc,
      );
}
