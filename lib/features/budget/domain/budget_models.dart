import 'package:flutter/widgets.dart';

enum BudgetStatus { onTrack, monitor, critical }

extension BudgetStatusX on BudgetStatus {
  String get key => switch (this) {
        BudgetStatus.onTrack => 'on_track',
        BudgetStatus.monitor => 'monitor',
        BudgetStatus.critical => 'critical',
      };
  String get label => switch (this) {
        BudgetStatus.onTrack => 'On track',
        BudgetStatus.monitor => 'Monitor',
        BudgetStatus.critical => 'Critical',
      };
}

class BudgetHead {
  final String id;
  final String code;
  final String name;
  final IconData icon;
  final Color color;
  final double allocated;
  final double spent;
  final double committed;
  final int crewCount;
  final String? hodName;

  const BudgetHead({
    required this.id,
    required this.code,
    required this.name,
    required this.icon,
    required this.color,
    required this.allocated,
    required this.spent,
    required this.committed,
    required this.crewCount,
    this.hodName,
  });

  double get balance => allocated - spent - committed;
  double get spentRatio => allocated == 0 ? 0 : spent / allocated;
  double get committedRatio =>
      allocated == 0 ? 0 : (spent + committed) / allocated;

  /// EAC (Estimate at Completion) = current committed + spent +
  /// projected remaining (here approximated as 1.05× current commitment).
  double get eac => (spent + committed) * 1.05;
  double get variance => eac - allocated;

  BudgetStatus get status {
    final r = committedRatio;
    if (r >= 0.9) return BudgetStatus.critical;
    if (r >= 0.75) return BudgetStatus.monitor;
    return BudgetStatus.onTrack;
  }
}

enum PoStatus {
  draft,
  pendingHod,
  pendingLp,
  pendingProducer,
  approved,
  rejected,
  grnPending,
  invoiced,
  paid,
  cancelled,
}

extension PoStatusX on PoStatus {
  String get label => switch (this) {
        PoStatus.draft => 'Draft',
        PoStatus.pendingHod => 'Pending HOD',
        PoStatus.pendingLp => 'Pending LP',
        PoStatus.pendingProducer => 'Pending Producer',
        PoStatus.approved => 'Approved',
        PoStatus.rejected => 'Rejected',
        PoStatus.grnPending => 'GRN Pending',
        PoStatus.invoiced => 'Invoiced',
        PoStatus.paid => 'Paid',
        PoStatus.cancelled => 'Cancelled',
      };

  bool get isPending => this == PoStatus.pendingHod ||
      this == PoStatus.pendingLp ||
      this == PoStatus.pendingProducer;
  bool get isApproved => this == PoStatus.approved ||
      this == PoStatus.grnPending ||
      this == PoStatus.invoiced ||
      this == PoStatus.paid;
  bool get isRejected =>
      this == PoStatus.rejected || this == PoStatus.cancelled;
}

enum PoUrgency { normal, urgent, critical }

class PurchaseOrder {
  final String id;
  final String poNumber;
  final String vendorId;
  final String vendorName;
  final String budgetHeadId;
  final String deptCode;
  final String deptName;
  final String description;
  final double amount;
  final double tdsAmount;
  final PoUrgency urgency;
  final PoStatus status;
  final String requestedBy;
  final DateTime requestedAt;
  final String? approvedBy;
  final DateTime? approvedAt;
  final String? rejectionNote;

  const PurchaseOrder({
    required this.id,
    required this.poNumber,
    required this.vendorId,
    required this.vendorName,
    required this.budgetHeadId,
    required this.deptCode,
    required this.deptName,
    required this.description,
    required this.amount,
    this.tdsAmount = 0,
    this.urgency = PoUrgency.normal,
    required this.status,
    required this.requestedBy,
    required this.requestedAt,
    this.approvedBy,
    this.approvedAt,
    this.rejectionNote,
  });

  double get netAmount => amount - tdsAmount;

  PurchaseOrder copyWith({
    PoStatus? status,
    String? approvedBy,
    DateTime? approvedAt,
    String? rejectionNote,
  }) =>
      PurchaseOrder(
        id: id,
        poNumber: poNumber,
        vendorId: vendorId,
        vendorName: vendorName,
        budgetHeadId: budgetHeadId,
        deptCode: deptCode,
        deptName: deptName,
        description: description,
        amount: amount,
        tdsAmount: tdsAmount,
        urgency: urgency,
        status: status ?? this.status,
        requestedBy: requestedBy,
        requestedAt: requestedAt,
        approvedBy: approvedBy ?? this.approvedBy,
        approvedAt: approvedAt ?? this.approvedAt,
        rejectionNote: rejectionNote ?? this.rejectionNote,
      );
}

enum VendorCategory { service, goods, talent, facility }

extension VendorCategoryX on VendorCategory {
  String get label => switch (this) {
        VendorCategory.service => 'Service',
        VendorCategory.goods => 'Goods',
        VendorCategory.talent => 'Talent',
        VendorCategory.facility => 'Facility',
      };
}

class Vendor {
  final String id;
  final String name;
  final String? gstin;
  final String? pan;
  final String? bankAccount;
  final String? ifsc;
  final VendorCategory category;
  final String? contactName;
  final String? contactPhone;
  final double totalSpent;
  final int poCount;

  const Vendor({
    required this.id,
    required this.name,
    this.gstin,
    this.pan,
    this.bankAccount,
    this.ifsc,
    required this.category,
    this.contactName,
    this.contactPhone,
    this.totalSpent = 0,
    this.poCount = 0,
  });
}

enum ExpenseCategory {
  fuel,
  meals,
  props,
  stationery,
  juniorArtists,
  extras,
  travel,
  other,
}

extension ExpenseCategoryX on ExpenseCategory {
  String get label => switch (this) {
        ExpenseCategory.fuel => 'Fuel',
        ExpenseCategory.meals => 'Meals',
        ExpenseCategory.props => 'Props',
        ExpenseCategory.stationery => 'Stationery',
        ExpenseCategory.juniorArtists => 'Junior Artists',
        ExpenseCategory.extras => 'Extras',
        ExpenseCategory.travel => 'Travel',
        ExpenseCategory.other => 'Other',
      };
}

enum ExpenseStatus { pending, approved, rejected }

class Expense {
  final String id;
  final ExpenseCategory category;
  final double amount;
  final String? vendorName;
  final String? description;
  final String? receiptUrl;
  final bool ocrExtracted;
  final String requestedBy;
  final DateTime expenseDate;
  final ExpenseStatus status;

  const Expense({
    required this.id,
    required this.category,
    required this.amount,
    this.vendorName,
    this.description,
    this.receiptUrl,
    this.ocrExtracted = false,
    required this.requestedBy,
    required this.expenseDate,
    required this.status,
  });
}

class PettyCashSummary {
  final double advance;
  final double receiptsTotal;
  final double outstanding;
  final int receiptCount;
  final List<Expense> recentExpenses;

  const PettyCashSummary({
    required this.advance,
    required this.receiptsTotal,
    required this.outstanding,
    required this.receiptCount,
    required this.recentExpenses,
  });
}

class BudgetSnapshot {
  final double totalAllocated;
  final double totalSpent;
  final double totalCommitted;
  final double contingency;
  final List<BudgetHead> departments;
  final List<PurchaseOrder> purchaseOrders;
  final List<Vendor> vendors;
  final PettyCashSummary pettyCash;

  const BudgetSnapshot({
    required this.totalAllocated,
    required this.totalSpent,
    required this.totalCommitted,
    required this.contingency,
    required this.departments,
    required this.purchaseOrders,
    required this.vendors,
    required this.pettyCash,
  });

  double get totalBalance =>
      totalAllocated - totalSpent - totalCommitted;
  double get totalEac =>
      departments.fold(0.0, (sum, d) => sum + d.eac);
  double get totalVariance => totalEac - totalAllocated;
}
