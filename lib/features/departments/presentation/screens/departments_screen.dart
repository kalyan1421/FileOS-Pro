import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/f_badge.dart';
import '../../../../core/widgets/f_card.dart';
import '../../../../core/widgets/f_code_badge.dart';
import '../../../../core/widgets/f_error_view.dart';
import '../../../../core/widgets/f_loading.dart';
import '../../../../core/widgets/f_progress_bar.dart';
import '../../../budget/domain/budget_models.dart';
import '../../../budget/presentation/providers/budget_provider.dart';

class DepartmentsScreen extends ConsumerWidget {
  const DepartmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(budgetProvider);
    return ColoredBox(
      color: AppColors.bg0,
      child: snapshot.when(
        loading: () => const FLoading(message: 'Loading departments…'),
        error: (e, st) => FErrorView(message: e.toString()),
        data: (snap) => _Body(heads: snap.departments),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final List<BudgetHead> heads;
  const _Body({required this.heads});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Row(
          children: [
            Text('Departments', style: AppTextStyles.h1),
            const SizedBox(width: 12),
            FBadge('${heads.length} of 23',
                variant: BadgeVariant.info),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Tap any department to open the HOD view.',
          style: AppTextStyles.body.copyWith(color: AppColors.t3),
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, c) {
            final cols = c.maxWidth >= 1200
                ? 4
                : c.maxWidth >= 900
                    ? 3
                    : c.maxWidth >= 600
                        ? 2
                        : 1;
            const gap = 12.0;
            final tileW = (c.maxWidth - gap * (cols - 1)) / cols;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final h in heads)
                  SizedBox(width: tileW, child: _DeptTile(head: h)),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _DeptTile extends StatelessWidget {
  final BudgetHead head;
  const _DeptTile({required this.head});

  @override
  Widget build(BuildContext context) {
    return FCard(
      borderAccentColor: head.color,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      onTap: () => context.go('/departments/${head.code}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: head.color.withValues(alpha: 0.15),
                  borderRadius: AppRadius.md_,
                ),
                child: Icon(head.icon, color: head.color, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(head.name, style: AppTextStyles.h3.copyWith(fontSize: 14)),
                    Row(
                      children: [
                        FCodeBadge(head.code),
                        const SizedBox(width: 6),
                        Text('${head.crewCount} crew',
                            style: AppTextStyles.bodySm
                                .copyWith(color: AppColors.t3)),
                      ],
                    ),
                  ],
                ),
              ),
              FBadge(
                head.status == BudgetStatus.critical
                    ? 'CRITICAL'
                    : head.status == BudgetStatus.monitor
                        ? 'WATCH'
                        : 'OK',
                variant: head.status == BudgetStatus.critical
                    ? BadgeVariant.error
                    : head.status == BudgetStatus.monitor
                        ? BadgeVariant.warning
                        : BadgeVariant.success,
              ),
            ],
          ),
          const SizedBox(height: 12),
          FProgressBar(value: head.committedRatio),
          const SizedBox(height: 6),
          Text(
            '${Formatters.rupeeCompact(head.spent + head.committed)} / ${Formatters.rupeeCompact(head.allocated)}',
            style: AppTextStyles.bodySm.copyWith(color: AppColors.t2),
          ),
          if (head.hodName != null) ...[
            const SizedBox(height: 8),
            Text('HOD: ${head.hodName}',
                style: AppTextStyles.bodySm.copyWith(color: AppColors.t3)),
          ],
        ],
      ),
    );
  }
}
