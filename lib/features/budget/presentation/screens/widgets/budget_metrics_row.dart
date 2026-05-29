import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/widgets/f_metric_card.dart';
import '../../../domain/budget_models.dart';

class BudgetMetricsRow extends StatelessWidget {
  final BudgetSnapshot snap;
  const BudgetMetricsRow({super.key, required this.snap});

  @override
  Widget build(BuildContext context) {
    final overspend = snap.totalVariance > 0;
    final metrics = [
      _Metric(
        label: 'Total budget',
        value: Formatters.rupeeCompact(snap.totalAllocated),
        sub: 'Approved',
        color: AppColors.accent,
      ),
      _Metric(
        label: 'Spent',
        value: Formatters.rupeeCompact(snap.totalSpent),
        sub:
            '${(snap.totalSpent / snap.totalAllocated * 100).toStringAsFixed(1)}% of budget',
        color: AppColors.gold,
      ),
      _Metric(
        label: 'Committed',
        value: Formatters.rupeeCompact(snap.totalCommitted),
        sub: 'POs not yet paid',
        color: AppColors.amber,
      ),
      _Metric(
        label: 'Balance',
        value: Formatters.rupeeCompact(snap.totalBalance),
        sub: 'Unallocated',
        color: snap.totalBalance < 0 ? AppColors.red : AppColors.green,
      ),
      _Metric(
        label: 'EAC variance',
        value: Formatters.rupeeCompact(snap.totalVariance.abs()),
        sub: overspend ? 'Over budget' : 'Under budget',
        color: overspend ? AppColors.red : AppColors.green,
      ),
      _Metric(
        label: 'Contingency',
        value: Formatters.rupeeCompact(snap.contingency),
        sub: '5% reserve',
        color: AppColors.deptPurple,
      ),
    ];

    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final cols = w >= 1200 ? 6 : w >= 900 ? 4 : w >= 600 ? 3 : 2;
        const gap = 12.0;
        final tileW = (w - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final m in metrics)
              SizedBox(
                width: tileW,
                child: FMetricCard(
                  label: m.label,
                  value: m.value,
                  sub: m.sub,
                  accentColor: m.color,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Metric {
  final String label;
  final String value;
  final String? sub;
  final Color color;
  _Metric({
    required this.label,
    required this.value,
    this.sub,
    required this.color,
  });
}
