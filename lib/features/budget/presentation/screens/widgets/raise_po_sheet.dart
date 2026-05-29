import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/f_badge.dart';
import '../../../../../core/widgets/f_button.dart';
import '../../../../../core/widgets/f_snackbar.dart';
import '../../../../../core/widgets/f_text_field.dart';
import '../../../domain/budget_models.dart';
import '../../../domain/budget_repository.dart';
import '../../providers/budget_provider.dart';

class RaisePoSheet extends ConsumerStatefulWidget {
  final String? initialDeptId;
  const RaisePoSheet({super.key, this.initialDeptId});

  @override
  ConsumerState<RaisePoSheet> createState() => _RaisePoSheetState();
}

class _RaisePoSheetState extends ConsumerState<RaisePoSheet> {
  final _formKey = GlobalKey<FormState>();
  final _descCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();

  String? _vendorId;
  String? _deptId;
  PoUrgency _urgency = PoUrgency.normal;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _deptId = widget.initialDeptId;
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  String _approvalLevel(double amount) {
    if (amount < 10000) return 'auto-approved (HOD)';
    if (amount < 100000) return 'Line Producer approval needed';
    return 'Producer approval needed';
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_vendorId == null || _deptId == null) {
      FSnackbar.show(context,
          message: 'Select a vendor and department',
          variant: FSnackbarVariant.warning);
      return;
    }

    setState(() => _submitting = true);
    final input = CreatePoInput(
      vendorId: _vendorId!,
      budgetHeadId: _deptId!,
      description: _descCtrl.text.trim(),
      amount: double.parse(_amountCtrl.text.trim()),
      urgency: _urgency,
    );

    await ref.read(budgetProvider.notifier).createPo(input);
    if (!mounted) return;
    Navigator.of(context).pop();
    FSnackbar.show(context,
        message: 'Purchase request raised', variant: FSnackbarVariant.success);
  }

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(budgetProvider).valueOrNull;
    if (snap == null) {
      return const SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final amount = double.tryParse(_amountCtrl.text) ?? 0;

    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 640),
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Drag handle
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.b3,
                      borderRadius: AppRadius.pill_,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text('Raise purchase request', style: AppTextStyles.h2),
                    const Spacer(),
                    if (amount > 0)
                      FBadge(
                        _approvalLevel(amount).toUpperCase(),
                        variant: amount >= 100000
                            ? BadgeVariant.error
                            : amount >= 10000
                                ? BadgeVariant.warning
                                : BadgeVariant.success,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'PO is auto-routed to the right approver based on amount.',
                  style: AppTextStyles.bodySm.copyWith(color: AppColors.t3),
                ),
                const SizedBox(height: 20),
                _Dropdown<String>(
                  label: 'Department',
                  value: _deptId,
                  onChanged: (v) => setState(() => _deptId = v),
                  items: [
                    for (final d in snap.departments)
                      DropdownMenuItem(
                          value: d.id, child: Text('${d.name}  ·  ${d.code}')),
                  ],
                ),
                const SizedBox(height: 14),
                _Dropdown<String>(
                  label: 'Vendor',
                  value: _vendorId,
                  onChanged: (v) => setState(() => _vendorId = v),
                  items: [
                    for (final v in snap.vendors)
                      DropdownMenuItem(
                          value: v.id,
                          child: Text('${v.name}  ·  ${v.category.label}')),
                  ],
                ),
                const SizedBox(height: 14),
                FTextField(
                  label: 'Amount',
                  hint: '0',
                  prefix: '₹  ',
                  controller: _amountCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Enter amount';
                    final n = double.tryParse(v.trim());
                    if (n == null || n <= 0) return 'Invalid amount';
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                FTextField(
                  label: 'Justification',
                  hint: 'Purpose, dates, quantities...',
                  controller: _descCtrl,
                  maxLines: 3,
                  validator: (v) {
                    if (v == null || v.trim().length < 5) {
                      return 'Add a short description';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                Text('Urgency', style: AppTextStyles.labelSm),
                const SizedBox(height: 6),
                Row(
                  children: [
                    for (final u in PoUrgency.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(u.name.toUpperCase()),
                          selected: _urgency == u,
                          onSelected: (_) => setState(() => _urgency = u),
                          backgroundColor: AppColors.bg3,
                          selectedColor: _urgencyColor(u).withValues(alpha: 0.2),
                          labelStyle: AppTextStyles.labelXs.copyWith(
                            fontSize: 10,
                            letterSpacing: 0.6,
                            color: _urgency == u
                                ? _urgencyColor(u)
                                : AppColors.t2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadius.pill_,
                            side: BorderSide(
                                color: _urgency == u
                                    ? _urgencyColor(u).withValues(alpha: 0.4)
                                    : AppColors.b2),
                          ),
                          showCheckmark: false,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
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
                      label: 'Submit request',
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

  Color _urgencyColor(PoUrgency u) => switch (u) {
        PoUrgency.normal => AppColors.t3,
        PoUrgency.urgent => AppColors.amber,
        PoUrgency.critical => AppColors.red,
      };
}

class _Dropdown<T> extends StatelessWidget {
  final String label;
  final T? value;
  final ValueChanged<T?> onChanged;
  final List<DropdownMenuItem<T>> items;

  const _Dropdown({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelSm),
        const SizedBox(height: 5),
        DropdownButtonFormField<T>(
          initialValue: value,
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down_rounded,
              color: AppColors.t3),
          dropdownColor: AppColors.bg3,
          style: AppTextStyles.body,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.bg3,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            enabledBorder: OutlineInputBorder(
                borderRadius: AppRadius.md_,
                borderSide: BorderSide(color: AppColors.b2)),
            focusedBorder: OutlineInputBorder(
                borderRadius: AppRadius.md_,
                borderSide:
                    BorderSide(color: AppColors.accent, width: 1.5)),
          ),
          items: items,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
