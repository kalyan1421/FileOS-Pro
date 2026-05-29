import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/widgets/f_badge.dart';
import '../../../../../core/widgets/f_card.dart';
import '../../../../../core/widgets/f_code_badge.dart';
import '../../../../../core/widgets/f_progress_bar.dart';
import '../../../../../core/widgets/f_section_header.dart';
import '../../../domain/dashboard_models.dart';

class DeptBudgetGrid extends StatelessWidget {
  final List<DeptBudget> departments;
  const DeptBudgetGrid({super.key, required this.departments});

  @override
  Widget build(BuildContext context) {
    return FCard(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const FSectionHeader(
            title: 'Department budgets',
            subtitle: '8 of 23 departments — top utilization first',
          ),
          LayoutBuilder(
            builder: (context, c) {
              final cols = c.maxWidth >= 760
                  ? 2
                  : 1;
              const gap = 10.0;
              final tileW = (c.maxWidth - gap * (cols - 1)) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final d in departments)
                    SizedBox(width: tileW, child: _DeptCard(dept: d)),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DeptCard extends StatelessWidget {
  final DeptBudget dept;
  const _DeptCard({required this.dept});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.bg3,
        borderRadius: AppRadius.md_,
        border: Border.all(color: AppColors.b1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: dept.color.withValues(alpha: 0.15),
                  borderRadius: AppRadius.sm_,
                ),
                child: Icon(dept.icon, color: dept.color, size: 14),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(dept.name,
                        style: AppTextStyles.label
                            .copyWith(fontSize: 13)),
                    Row(
                      children: [
                        FCodeBadge(dept.code),
                        const SizedBox(width: 6),
                        Text('${dept.crewCount} crew',
                            style: AppTextStyles.bodySm
                                .copyWith(color: AppColors.t3)),
                      ],
                    ),
                  ],
                ),
              ),
              FBadge(
                dept.status == 'critical'
                    ? 'CRITICAL'
                    : dept.status == 'monitor'
                        ? 'WATCH'
                        : 'OK',
                variant: dept.status == 'critical'
                    ? BadgeVariant.error
                    : dept.status == 'monitor'
                        ? BadgeVariant.warning
                        : BadgeVariant.success,
              ),
            ],
          ),
          const SizedBox(height: 10),
          FProgressBar(value: dept.committedRatio),
          const SizedBox(height: 6),
          Row(
            children: [
              Text('Spent ${Formatters.rupeeCompact(dept.spent)}',
                  style: AppTextStyles.bodySm.copyWith(color: AppColors.t2)),
              Text(
                '  /  ${Formatters.rupeeCompact(dept.allocated)}',
                style: AppTextStyles.bodySm.copyWith(color: AppColors.t3),
              ),
              const Spacer(),
              Text(
                'Balance ${Formatters.rupeeCompact(dept.balance)}',
                style: AppTextStyles.bodySm.copyWith(
                  color: dept.balance < 0 ? AppColors.red : AppColors.t2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
