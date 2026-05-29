import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/f_button.dart';
import '../../../../core/widgets/f_error_view.dart';
import '../../../../core/widgets/f_loading.dart';
import '../../domain/budget_models.dart';
import '../providers/budget_provider.dart';
import 'widgets/budget_metrics_row.dart';
import 'widgets/budget_page_scaffold.dart';
import 'widgets/budget_table.dart';
import 'widgets/raise_po_sheet.dart';

class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({super.key});

  @override
  ConsumerState<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends ConsumerState<BudgetScreen> {
  BudgetStatus? _statusFilter;

  Future<void> _openRaiseSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.bg2,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      isScrollControlled: true,
      builder: (_) => const RaisePoSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(budgetProvider);

    return BudgetPageScaffold(
      trailing: FButton(
        label: 'Raise PR',
        icon: AppIcons.add,
        onTap: _openRaiseSheet,
      ),
      child: snapshot.when(
        loading: () => const FLoading(message: 'Loading budget…'),
        error: (e, st) => FErrorView(
          title: 'Budget unavailable',
          message: e.toString(),
          onRetry: () => ref.read(budgetProvider.notifier).refresh(),
        ),
        data: _build,
      ),
    );
  }

  Widget _build(BudgetSnapshot snap) {
    final filtered = _statusFilter == null
        ? snap.departments
        : snap.departments
            .where((d) => d.status == _statusFilter)
            .toList();

    return RefreshIndicator(
      onRefresh: () => ref.read(budgetProvider.notifier).refresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          BudgetMetricsRow(snap: snap),
          const SizedBox(height: 16),
          _StatusFilterRow(
            current: _statusFilter,
            counts: {
              for (final s in BudgetStatus.values)
                s: snap.departments.where((d) => d.status == s).length,
            },
            onChanged: (s) => setState(() => _statusFilter = s),
          ),
          const SizedBox(height: 12),
          BudgetTable(heads: filtered),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _StatusFilterRow extends StatelessWidget {
  final BudgetStatus? current;
  final Map<BudgetStatus, int> counts;
  final ValueChanged<BudgetStatus?> onChanged;

  const _StatusFilterRow({
    required this.current,
    required this.counts,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final total = counts.values.fold<int>(0, (s, v) => s + v);
    return Row(
      children: [
        _Chip(
          label: 'All',
          count: total,
          active: current == null,
          color: AppColors.accent,
          onTap: () => onChanged(null),
        ),
        const SizedBox(width: 8),
        _Chip(
          label: 'Critical',
          count: counts[BudgetStatus.critical] ?? 0,
          active: current == BudgetStatus.critical,
          color: AppColors.red,
          onTap: () => onChanged(BudgetStatus.critical),
        ),
        const SizedBox(width: 8),
        _Chip(
          label: 'Monitor',
          count: counts[BudgetStatus.monitor] ?? 0,
          active: current == BudgetStatus.monitor,
          color: AppColors.amber,
          onTap: () => onChanged(BudgetStatus.monitor),
        ),
        const SizedBox(width: 8),
        _Chip(
          label: 'On track',
          count: counts[BudgetStatus.onTrack] ?? 0,
          active: current == BudgetStatus.onTrack,
          color: AppColors.green,
          onTap: () => onChanged(BudgetStatus.onTrack),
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
              color: active ? color.withValues(alpha: 0.4) : AppColors.b2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppTextStyles.label.copyWith(
                  color: active ? color : AppColors.t2,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: active ? color.withValues(alpha: 0.2) : AppColors.bg4,
                  borderRadius: AppRadius.pill_,
                ),
                child: Text(
                  '$count',
                  style: AppTextStyles.labelXs.copyWith(
                    fontSize: 10,
                    letterSpacing: 0,
                    color: active ? color : AppColors.t3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
