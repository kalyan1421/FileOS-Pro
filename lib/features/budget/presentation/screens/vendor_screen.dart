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
import '../../../../core/widgets/f_empty_state.dart';
import '../../../../core/widgets/f_error_view.dart';
import '../../../../core/widgets/f_loading.dart';
import '../../../../core/widgets/f_snackbar.dart';
import '../../../../core/widgets/f_text_field.dart';
import '../../domain/budget_models.dart';
import '../../domain/budget_repository.dart';
import '../providers/budget_provider.dart';
import 'widgets/budget_page_scaffold.dart';

class VendorScreen extends ConsumerStatefulWidget {
  const VendorScreen({super.key});

  @override
  ConsumerState<VendorScreen> createState() => _VendorScreenState();
}

class _VendorScreenState extends ConsumerState<VendorScreen> {
  final _searchCtrl = TextEditingController();
  String _q = '';
  VendorCategory? _categoryFilter;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openSheet({Vendor? edit}) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.bg2,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      isScrollControlled: true,
      builder: (_) => _VendorSheet(editing: edit),
    );
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(budgetProvider);

    return BudgetPageScaffold(
      trailing: FButton(
        label: 'Add vendor',
        icon: AppIcons.add,
        onTap: () => _openSheet(),
      ),
      child: snapshot.when(
        loading: () => const FLoading(message: 'Loading vendors…'),
        error: (e, st) => FErrorView(
          title: 'Vendors unavailable',
          message: e.toString(),
          onRetry: () => ref.read(budgetProvider.notifier).refresh(),
        ),
        data: _build,
      ),
    );
  }

  Widget _build(BudgetSnapshot snap) {
    final filtered = snap.vendors.where((v) {
      if (_categoryFilter != null && v.category != _categoryFilter) {
        return false;
      }
      if (_q.isEmpty) return true;
      final q = _q.toLowerCase();
      return v.name.toLowerCase().contains(q) ||
          (v.gstin?.toLowerCase().contains(q) ?? false) ||
          (v.contactName?.toLowerCase().contains(q) ?? false);
    }).toList();

    return RefreshIndicator(
      onRefresh: () => ref.read(budgetProvider.notifier).refresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          _SearchAndFilters(
            controller: _searchCtrl,
            onSearchChanged: (v) => setState(() => _q = v),
            categoryFilter: _categoryFilter,
            onCategoryChanged: (c) =>
                setState(() => _categoryFilter = c),
            counts: {
              for (final c in VendorCategory.values)
                c: snap.vendors.where((v) => v.category == c).length,
            },
          ),
          const SizedBox(height: 14),
          if (filtered.isEmpty)
            const FEmptyState(
              icon: Icons.store_rounded,
              title: 'No vendors found',
              subtitle: 'Adjust filters or add a new vendor.',
            )
          else
            for (final v in filtered) ...[
              _VendorCard(vendor: v, onEdit: () => _openSheet(edit: v)),
              const SizedBox(height: 10),
            ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _SearchAndFilters extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSearchChanged;
  final VendorCategory? categoryFilter;
  final ValueChanged<VendorCategory?> onCategoryChanged;
  final Map<VendorCategory, int> counts;

  const _SearchAndFilters({
    required this.controller,
    required this.onSearchChanged,
    required this.categoryFilter,
    required this.onCategoryChanged,
    required this.counts,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 40,
          child: TextField(
            controller: controller,
            onChanged: onSearchChanged,
            style: AppTextStyles.body,
            decoration: InputDecoration(
              hintText: 'Search vendors, GSTIN, contact…',
              hintStyle:
                  AppTextStyles.bodySm.copyWith(color: AppColors.t3),
              prefixIcon: Icon(AppIcons.search,
                  color: AppColors.t3, size: 16),
              prefixIconConstraints:
                  const BoxConstraints(minWidth: 36, minHeight: 16),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              filled: true,
              fillColor: AppColors.bg2,
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: AppRadius.md_,
                borderSide: BorderSide(color: AppColors.b2),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: [
            _Chip(
              label: 'All',
              count: counts.values.fold(0, (s, v) => s + v),
              active: categoryFilter == null,
              color: AppColors.accent,
              onTap: () => onCategoryChanged(null),
            ),
            for (final c in VendorCategory.values)
              _Chip(
                label: c.label,
                count: counts[c] ?? 0,
                active: categoryFilter == c,
                color: switch (c) {
                  VendorCategory.service => AppColors.accent,
                  VendorCategory.goods => AppColors.amber,
                  VendorCategory.talent => AppColors.deptPink,
                  VendorCategory.facility => AppColors.deptPurple,
                },
                onTap: () => onCategoryChanged(c),
              ),
          ],
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final int count;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  const _Chip({
    required this.label,
    required this.count,
    required this.active,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.pill_,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: active ? color.withValues(alpha: 0.15) : AppColors.bg2,
            borderRadius: AppRadius.pill_,
            border: Border.all(
                color: active ? color.withValues(alpha: 0.4) : AppColors.b2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label,
                  style: AppTextStyles.label.copyWith(
                      color: active ? color : AppColors.t2)),
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: active ? color.withValues(alpha: 0.2) : AppColors.bg4,
                  borderRadius: AppRadius.pill_,
                ),
                child: Text('$count',
                    style: AppTextStyles.labelXs.copyWith(
                        fontSize: 10,
                        letterSpacing: 0,
                        color: active ? color : AppColors.t3)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VendorCard extends ConsumerWidget {
  final Vendor vendor;
  final VoidCallback onEdit;
  const _VendorCard({required this.vendor, required this.onEdit});

  Color get _categoryColor => switch (vendor.category) {
        VendorCategory.service => AppColors.accent,
        VendorCategory.goods => AppColors.amber,
        VendorCategory.talent => AppColors.deptPink,
        VendorCategory.facility => AppColors.deptPurple,
      };

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete vendor?'),
        content: Text(
            'Remove "${vendor.name}" from the vendor master? This is reversible.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(budgetProvider.notifier).deleteVendor(vendor.id);
    if (context.mounted) {
      FSnackbar.show(context,
          message: 'Vendor removed',
          variant: FSnackbarVariant.warning);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              color: _categoryColor.withValues(alpha: 0.15),
              borderRadius: AppRadius.md_,
            ),
            child: Icon(Icons.store_rounded,
                color: _categoryColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(vendor.name, style: AppTextStyles.h3.copyWith(fontSize: 15)),
                    const SizedBox(width: 8),
                    FBadge(vendor.category.label.toUpperCase(),
                        customColor: _categoryColor),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    if (vendor.gstin != null) 'GSTIN: ${vendor.gstin}',
                    if (vendor.contactName != null) vendor.contactName,
                    if (vendor.contactPhone != null) vendor.contactPhone,
                  ].whereType<String>().join('  ·  '),
                  style: AppTextStyles.bodySm.copyWith(color: AppColors.t3),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(Formatters.rupeeCompact(vendor.totalSpent),
                  style: AppTextStyles.metricSm.copyWith(fontSize: 15)),
              Text('${vendor.poCount} POs',
                  style: AppTextStyles.bodySm.copyWith(color: AppColors.t3)),
            ],
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Edit',
            icon: Icon(AppIcons.edit, color: AppColors.t2, size: 16),
            onPressed: onEdit,
          ),
          IconButton(
            tooltip: 'Delete',
            icon: Icon(AppIcons.delete, color: AppColors.red, size: 16),
            onPressed: () => _delete(context, ref),
          ),
        ],
      ),
    );
  }
}

class _VendorSheet extends ConsumerStatefulWidget {
  final Vendor? editing;
  const _VendorSheet({this.editing});

  @override
  ConsumerState<_VendorSheet> createState() => _VendorSheetState();
}

class _VendorSheetState extends ConsumerState<_VendorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _gstinCtrl;
  late final TextEditingController _panCtrl;
  late final TextEditingController _contactNameCtrl;
  late final TextEditingController _contactPhoneCtrl;
  late VendorCategory _category;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _gstinCtrl = TextEditingController(text: e?.gstin ?? '');
    _panCtrl = TextEditingController(text: e?.pan ?? '');
    _contactNameCtrl = TextEditingController(text: e?.contactName ?? '');
    _contactPhoneCtrl = TextEditingController(text: e?.contactPhone ?? '');
    _category = e?.category ?? VendorCategory.service;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _gstinCtrl.dispose();
    _panCtrl.dispose();
    _contactNameCtrl.dispose();
    _contactPhoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    final input = CreateVendorInput(
      name: _nameCtrl.text.trim(),
      gstin: _gstinCtrl.text.trim().isEmpty ? null : _gstinCtrl.text.trim(),
      pan: _panCtrl.text.trim().isEmpty ? null : _panCtrl.text.trim(),
      contactName: _contactNameCtrl.text.trim().isEmpty
          ? null
          : _contactNameCtrl.text.trim(),
      contactPhone: _contactPhoneCtrl.text.trim().isEmpty
          ? null
          : _contactPhoneCtrl.text.trim(),
      category: _category,
    );

    final notifier = ref.read(budgetProvider.notifier);
    if (widget.editing == null) {
      await notifier.createVendor(input);
    } else {
      await notifier.updateVendor(widget.editing!.id, input);
    }

    if (!mounted) return;
    Navigator.of(context).pop();
    FSnackbar.show(context,
        message: widget.editing == null ? 'Vendor added' : 'Vendor updated',
        variant: FSnackbarVariant.success);
  }

  @override
  Widget build(BuildContext context) {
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
                Text(widget.editing == null ? 'Add vendor' : 'Edit vendor',
                    style: AppTextStyles.h2),
                const SizedBox(height: 20),
                FTextField(
                  label: 'Name',
                  controller: _nameCtrl,
                  validator: (v) {
                    if (v == null || v.trim().length < 2) return 'Enter name';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Text('Category', style: AppTextStyles.labelSm),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6, runSpacing: 6,
                  children: [
                    for (final c in VendorCategory.values)
                      ChoiceChip(
                        label: Text(c.label),
                        selected: _category == c,
                        onSelected: (_) => setState(() => _category = c),
                        backgroundColor: AppColors.bg3,
                        selectedColor: AppColors.accent.withValues(alpha: 0.2),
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
                                ? AppColors.accent.withValues(alpha: 0.4)
                                : AppColors.b2,
                          ),
                        ),
                        showCheckmark: false,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FTextField(
                        label: 'GSTIN',
                        hint: '36AABCS1234A1Z5',
                        controller: _gstinCtrl,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FTextField(
                        label: 'PAN',
                        hint: 'AABCS1234A',
                        controller: _panCtrl,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FTextField(
                        label: 'Contact name',
                        controller: _contactNameCtrl,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FTextField(
                        label: 'Contact phone',
                        controller: _contactPhoneCtrl,
                        keyboardType: TextInputType.phone,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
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
                      label: widget.editing == null ? 'Add vendor' : 'Save',
                      icon: AppIcons.success,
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
