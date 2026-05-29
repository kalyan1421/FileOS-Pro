import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/f_badge.dart';
import '../../../../core/widgets/f_button.dart';
import '../../../../core/widgets/f_card.dart';
import '../../../../core/widgets/f_error_view.dart';
import '../../../../core/widgets/f_loading.dart';
import '../../../../core/widgets/f_section_header.dart';
import '../../../../core/widgets/f_snackbar.dart';
import '../../../../core/widgets/f_text_field.dart';
import '../../domain/budget_models.dart';
import '../../domain/budget_repository.dart';
import '../providers/budget_provider.dart';
import 'widgets/budget_page_scaffold.dart';

class PettyCashScreen extends ConsumerWidget {
  const PettyCashScreen({super.key});

  Future<void> _openReceiptSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.bg2,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      isScrollControlled: true,
      builder: (_) => const _SubmitReceiptSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(budgetProvider);

    return BudgetPageScaffold(
      trailing: FButton(
        label: 'Submit receipt',
        icon: AppIcons.receipt,
        onTap: () => _openReceiptSheet(context),
      ),
      child: snapshot.when(
        loading: () => const FLoading(message: 'Loading petty cash…'),
        error: (e, st) => FErrorView(
          title: 'Petty cash unavailable',
          message: e.toString(),
          onRetry: () => ref.read(budgetProvider.notifier).refresh(),
        ),
        data: (snap) => _PettyCashBody(pc: snap.pettyCash),
      ),
    );
  }
}

class _PettyCashBody extends ConsumerWidget {
  final PettyCashSummary pc;
  const _PettyCashBody({required this.pc});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () => ref.read(budgetProvider.notifier).refresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          _BalanceCard(pc: pc),
          const SizedBox(height: 16),
          _OcrInfoCard(),
          const SizedBox(height: 16),
          _RecentExpensesCard(pc: pc),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final PettyCashSummary pc;
  const _BalanceCard({required this.pc});

  @override
  Widget build(BuildContext context) {
    final pending = pc.recentExpenses
        .where((e) => e.status == ExpenseStatus.pending)
        .length;
    return FCard(
      borderAccentColor: AppColors.gold,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('Today\'s petty cash', style: AppTextStyles.h2),
              const SizedBox(width: 10),
              FBadge(
                pc.outstanding < 0 ? 'OVER ADVANCE' : 'ACTIVE',
                variant: pc.outstanding < 0
                    ? BadgeVariant.error
                    : BadgeVariant.success,
              ),
              const Spacer(),
              if (pending > 0)
                FBadge('$pending PENDING APPROVAL',
                    variant: BadgeVariant.warning),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _Money(
                label: 'Advance',
                amount: pc.advance,
                color: AppColors.accent,
              ),
              const SizedBox(width: 14),
              _Money(
                label: 'Receipts',
                amount: pc.receiptsTotal,
                color: AppColors.gold,
              ),
              const SizedBox(width: 14),
              _Money(
                label: 'Outstanding',
                amount: pc.outstanding,
                color: pc.outstanding < 0 ? AppColors.red : AppColors.green,
              ),
              const SizedBox(width: 14),
              _Money(
                label: 'Receipts count',
                amount: pc.receiptCount.toDouble(),
                color: AppColors.deptPurple,
                format: (v) => v.toInt().toString(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Money extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final String Function(double)? format;

  const _Money({
    required this.label,
    required this.amount,
    required this.color,
    this.format,
  });

  @override
  Widget build(BuildContext context) {
    final formatted = format != null
        ? format!(amount)
        : Formatters.rupee(amount);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.bg3,
          borderRadius: AppRadius.md_,
          border: Border(
            top: BorderSide(color: color, width: 2),
            left: const BorderSide(color: AppColors.b1),
            right: const BorderSide(color: AppColors.b1),
            bottom: const BorderSide(color: AppColors.b1),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label.toUpperCase(),
                style: AppTextStyles.labelXs.copyWith(letterSpacing: 0.6)),
            const SizedBox(height: 4),
            Text(formatted, style: AppTextStyles.metricMd.copyWith(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}

class _OcrInfoCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FCard(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.15),
              borderRadius: AppRadius.md_,
            ),
            child: const Icon(Icons.document_scanner_rounded,
                color: AppColors.accent, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Receipt OCR auto-fill',
                    style: AppTextStyles.label),
                Text(
                  'On mobile: snap a receipt → Google ML Kit extracts vendor + amount.',
                  style: AppTextStyles.bodySm.copyWith(color: AppColors.t3),
                ),
              ],
            ),
          ),
          const FBadge('MOBILE ONLY', variant: BadgeVariant.info),
        ],
      ),
    );
  }
}

class _RecentExpensesCard extends ConsumerWidget {
  final PettyCashSummary pc;
  const _RecentExpensesCard({required this.pc});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FCard(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FSectionHeader(
            title: 'Recent expenses',
            subtitle: '${pc.recentExpenses.length} on file',
          ),
          for (var i = 0; i < pc.recentExpenses.length; i++) ...[
            _ExpenseTile(expense: pc.recentExpenses[i]),
            if (i < pc.recentExpenses.length - 1)
              const Divider(color: AppColors.b1, height: 1),
          ],
        ],
      ),
    );
  }
}

class _ExpenseTile extends ConsumerWidget {
  final Expense expense;
  const _ExpenseTile({required this.expense});

  (BadgeVariant, Color) _statusStyle() => switch (expense.status) {
        ExpenseStatus.pending => (BadgeVariant.warning, AppColors.amber),
        ExpenseStatus.approved => (BadgeVariant.success, AppColors.green),
        ExpenseStatus.rejected => (BadgeVariant.error, AppColors.red),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (variant, color) = _statusStyle();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: AppRadius.sm_,
            ),
            child: Icon(_iconFor(expense.category), color: color, size: 15),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(expense.category.label,
                        style: AppTextStyles.label),
                    const SizedBox(width: 6),
                    if (expense.ocrExtracted)
                      FBadge('OCR', variant: BadgeVariant.info),
                  ],
                ),
                if (expense.vendorName != null)
                  Text(expense.vendorName!,
                      style: AppTextStyles.bodySm
                          .copyWith(color: AppColors.t3)),
                if (expense.description != null)
                  Text(expense.description!,
                      style: AppTextStyles.bodySm
                          .copyWith(color: AppColors.t2)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(Formatters.rupee(expense.amount),
                  style: AppTextStyles.metricSm.copyWith(fontSize: 14)),
              const SizedBox(height: 4),
              FBadge(expense.status.name.toUpperCase(), variant: variant),
            ],
          ),
          if (expense.status == ExpenseStatus.pending) ...[
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Approve',
              icon: const Icon(AppIcons.approve,
                  color: AppColors.green, size: 16),
              onPressed: () =>
                  ref.read(budgetProvider.notifier).approveExpense(expense.id),
            ),
          ],
        ],
      ),
    );
  }

  IconData _iconFor(ExpenseCategory c) => switch (c) {
        ExpenseCategory.fuel => Icons.local_gas_station_rounded,
        ExpenseCategory.meals => Icons.restaurant_rounded,
        ExpenseCategory.props => Icons.inventory_2_rounded,
        ExpenseCategory.stationery => Icons.edit_rounded,
        ExpenseCategory.juniorArtists => Icons.groups_rounded,
        ExpenseCategory.extras => Icons.person_add_rounded,
        ExpenseCategory.travel => Icons.directions_car_rounded,
        ExpenseCategory.other => Icons.more_horiz_rounded,
      };
}

class _SubmitReceiptSheet extends ConsumerStatefulWidget {
  const _SubmitReceiptSheet();

  @override
  ConsumerState<_SubmitReceiptSheet> createState() =>
      _SubmitReceiptSheetState();
}

class _SubmitReceiptSheetState
    extends ConsumerState<_SubmitReceiptSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _vendorCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  ExpenseCategory _category = ExpenseCategory.meals;
  bool _submitting = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _vendorCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    await ref.read(budgetProvider.notifier).submitExpense(
          CreateExpenseInput(
            category: _category,
            amount: double.parse(_amountCtrl.text.trim()),
            vendorName: _vendorCtrl.text.trim().isEmpty
                ? null
                : _vendorCtrl.text.trim(),
            description: _descCtrl.text.trim().isEmpty
                ? null
                : _descCtrl.text.trim(),
            expenseDate: DateTime.now(),
          ),
        );
    if (!mounted) return;
    Navigator.of(context).pop();
    FSnackbar.show(context,
        message: 'Receipt submitted', variant: FSnackbarVariant.success);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 620),
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 38, height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.b3,
                      borderRadius: AppRadius.pill_,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Submit receipt', style: AppTextStyles.h2),
                const SizedBox(height: 4),
                Text(
                  'Add a petty cash expense. On mobile, camera OCR will auto-fill the amount.',
                  style: AppTextStyles.bodySm.copyWith(color: AppColors.t3),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.bg3,
                    borderRadius: AppRadius.md_,
                    border: Border.all(color: AppColors.b1, style: BorderStyle.solid),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.bg4,
                          borderRadius: AppRadius.sm_,
                        ),
                        child: const Icon(Icons.add_a_photo_rounded,
                            color: AppColors.t3),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Camera + OCR',
                                style: AppTextStyles.label),
                            Text('Tap on mobile to scan receipt.',
                                style: AppTextStyles.bodySm
                                    .copyWith(color: AppColors.t3)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text('Category', style: AppTextStyles.labelSm),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6, runSpacing: 6,
                  children: [
                    for (final c in ExpenseCategory.values)
                      ChoiceChip(
                        label: Text(c.label),
                        selected: _category == c,
                        onSelected: (_) => setState(() => _category = c),
                        backgroundColor: AppColors.bg3,
                        selectedColor: AppColors.accent.withOpacity(0.2),
                        labelStyle: AppTextStyles.labelXs.copyWith(
                          fontSize: 10,
                          letterSpacing: 0.4,
                          color: _category == c
                              ? AppColors.accent2
                              : AppColors.t2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppRadius.pill_,
                          side: BorderSide(
                            color: _category == c
                                ? AppColors.accent.withOpacity(0.4)
                                : AppColors.b2,
                          ),
                        ),
                        showCheckmark: false,
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                FTextField(
                  label: 'Amount',
                  hint: '0',
                  prefix: '₹  ',
                  controller: _amountCtrl,
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    final n = double.tryParse(v?.trim() ?? '');
                    if (n == null || n <= 0) return 'Enter a valid amount';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                FTextField(
                  label: 'Vendor (optional)',
                  hint: 'e.g. IOC Petrol Pump',
                  controller: _vendorCtrl,
                ),
                const SizedBox(height: 12),
                FTextField(
                  label: 'Description (optional)',
                  controller: _descCtrl,
                  maxLines: 2,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    FButton(
                      label: 'Cancel',
                      variant: FButtonVariant.secondary,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 10),
                    FButton(
                      label: 'Submit',
                      icon: AppIcons.send,
                      loading: _submitting,
                      onTap: _submit,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
