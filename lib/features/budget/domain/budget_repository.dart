import 'budget_models.dart';

class CreatePoInput {
  final String vendorId;
  final String budgetHeadId;
  final String description;
  final double amount;
  final PoUrgency urgency;

  const CreatePoInput({
    required this.vendorId,
    required this.budgetHeadId,
    required this.description,
    required this.amount,
    this.urgency = PoUrgency.normal,
  });
}

class CreateVendorInput {
  final String name;
  final String? gstin;
  final String? pan;
  final String? contactName;
  final String? contactPhone;
  final VendorCategory category;

  const CreateVendorInput({
    required this.name,
    this.gstin,
    this.pan,
    this.contactName,
    this.contactPhone,
    required this.category,
  });
}

class CreateExpenseInput {
  final ExpenseCategory category;
  final double amount;
  final String? vendorName;
  final String? description;
  final String? receiptUrl;
  final DateTime expenseDate;

  const CreateExpenseInput({
    required this.category,
    required this.amount,
    this.vendorName,
    this.description,
    this.receiptUrl,
    required this.expenseDate,
  });
}

abstract class BudgetRepository {
  Future<BudgetSnapshot> getSnapshot();
  Stream<BudgetSnapshot> watchSnapshot();

  Future<void> createPurchaseOrder(CreatePoInput input);
  Future<void> approvePurchaseOrder(String poId, {String? note});
  Future<void> rejectPurchaseOrder(String poId, {required String note});

  Future<void> createVendor(CreateVendorInput input);
  Future<void> updateVendor(String id, CreateVendorInput input);
  Future<void> deleteVendor(String id);

  Future<void> submitExpense(CreateExpenseInput input);
  Future<void> approveExpense(String expenseId);
  Future<void> rejectExpense(String expenseId, {required String note});
}
