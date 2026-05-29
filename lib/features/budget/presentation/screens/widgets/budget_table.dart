import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/utils/responsive.dart';
import '../../../../../core/widgets/f_badge.dart';
import '../../../../../core/widgets/f_card.dart';
import '../../../../../core/widgets/f_code_badge.dart';
import '../../../../../core/widgets/f_progress_bar.dart';
import '../../../domain/budget_models.dart';
import 'raise_po_sheet.dart';

class BudgetTable extends ConsumerWidget {
  final List<BudgetHead> heads;
  const BudgetTable({super.key, required this.heads});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobile = Responsive.isMobile(context);
    if (isMobile) {
      if (heads.isEmpty) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Text('No departments match these filters.',
              style: TextStyle(color: AppColors.t3)),
        );
      }
      return Column(
        children: [
          for (final h in heads) ...[
            _MobileCard(head: h),
            const SizedBox(height: 8),
          ],
        ],
      );
    }
    return ClipRRect(
      borderRadius: AppRadius.lg_,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.bg2,
          border: Border.all(color: AppColors.b1),
          borderRadius: AppRadius.lg_,
        ),
        child: Column(
          children: [
            const _Header(),
            for (var i = 0; i < heads.length; i++)
              _Row(head: heads[i], index: i),
            if (heads.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text('No departments match these filters.',
                    style: TextStyle(color: AppColors.t3)),
              ),
          ],
        ),
      ),
    );
  }
}

class _MobileCard extends StatelessWidget {
  final BudgetHead head;
  const _MobileCard({required this.head});

  Future<void> _raise(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.bg2,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      isScrollControlled: true,
      builder: (_) => RaisePoSheet(initialDeptId: head.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FCard(
      borderAccentColor: head.color,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: head.color.withValues(alpha: 0.15),
                  borderRadius: AppRadius.sm_,
                ),
                child: Icon(head.icon, color: head.color, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(head.name,
                        style: AppTextStyles.h3.copyWith(fontSize: 14)),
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
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _MoneyMini(
                  label: 'Spent',
                  value: Formatters.rupeeCompact(head.spent),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _MoneyMini(
                  label: 'Committed',
                  value: Formatters.rupeeCompact(head.committed),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _MoneyMini(
                  label: 'Balance',
                  value: Formatters.rupeeCompact(head.balance),
                  color: head.balance < 0 ? AppColors.red : AppColors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _raise(context),
              icon: const Icon(AppIcons.add, size: 14),
              label: const Text('Raise PR'),
              style: TextButton.styleFrom(foregroundColor: head.color),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoneyMini extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  const _MoneyMini({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.bg3,
        borderRadius: AppRadius.sm_,
        border: Border.all(color: AppColors.b1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(),
              style: AppTextStyles.labelXs
                  .copyWith(letterSpacing: 0.4, fontSize: 9)),
          const SizedBox(height: 2),
          Text(value,
              style: AppTextStyles.label
                  .copyWith(color: color, fontSize: 13)),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bg3,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      child: const Row(
        children: [
          _Cell(label: 'Department', flex: 5),
          _Cell(label: 'Code', flex: 3),
          _Cell(label: 'Allocated', flex: 3, end: true),
          _Cell(label: 'Spent', flex: 3, end: true),
          _Cell(label: 'Committed', flex: 3, end: true),
          _Cell(label: 'Balance', flex: 3, end: true),
          _Cell(label: '% Used', flex: 4),
          _Cell(label: 'Status', flex: 2),
          _Cell(label: '', flex: 3),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  final String label;
  final int flex;
  final bool end;
  const _Cell({required this.label, required this.flex, this.end = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        label.toUpperCase(),
        style: AppTextStyles.labelXs.copyWith(fontSize: 9, letterSpacing: 0.7),
        textAlign: end ? TextAlign.right : TextAlign.left,
      ),
    );
  }
}

class _Row extends ConsumerStatefulWidget {
  final BudgetHead head;
  final int index;
  const _Row({required this.head, required this.index});

  @override
  ConsumerState<_Row> createState() => _RowState();
}

class _RowState extends ConsumerState<_Row> {
  bool _hovered = false;

  Future<void> _raise() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.bg2,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      isScrollControlled: true,
      builder: (_) => RaisePoSheet(initialDeptId: widget.head.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.head;
    final color = AppColors.statusColor(h.status.key);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        color: _hovered
            ? AppColors.bg4
            : (widget.index.isEven ? Colors.transparent : AppColors.bg3.withValues(alpha: 0.25)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Department (icon + name + crew)
            Expanded(
              flex: 5,
              child: Row(
                children: [
                  Container(
                    width: 26, height: 26,
                    decoration: BoxDecoration(
                      color: h.color.withValues(alpha: 0.15),
                      borderRadius: AppRadius.sm_,
                    ),
                    child: Icon(h.icon, color: h.color, size: 13),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(h.name, style: AppTextStyles.label),
                        if (h.hodName != null)
                          Text('HOD: ${h.hodName}',
                              style: AppTextStyles.bodySm
                                  .copyWith(color: AppColors.t3, fontSize: 11)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(flex: 3, child: FCodeBadge(h.code)),
            _Money(flex: 3, value: h.allocated),
            _Money(flex: 3, value: h.spent),
            _Money(flex: 3, value: h.committed),
            _Money(
                flex: 3,
                value: h.balance,
                color: h.balance < 0 ? AppColors.red : null),
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.only(right: 10),
                child: FProgressBar(value: h.committedRatio),
              ),
            ),
            Expanded(
              flex: 2,
              child: FBadge(
                h.status == BudgetStatus.critical
                    ? 'CRITICAL'
                    : h.status == BudgetStatus.monitor
                        ? 'WATCH'
                        : 'OK',
                variant: h.status == BudgetStatus.critical
                    ? BadgeVariant.error
                    : h.status == BudgetStatus.monitor
                        ? BadgeVariant.warning
                        : BadgeVariant.success,
              ),
            ),
            Expanded(
              flex: 3,
              child: Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _raise,
                  icon: const Icon(Icons.add_rounded, size: 14),
                  label: const Text('Raise PR'),
                  style: TextButton.styleFrom(
                    foregroundColor: color,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: AppTextStyles.label,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Money extends StatelessWidget {
  final int flex;
  final double value;
  final Color? color;
  const _Money({required this.flex, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.only(right: 14),
        child: Text(
          Formatters.rupeeCompact(value),
          textAlign: TextAlign.right,
          style:
              AppTextStyles.body.copyWith(color: color ?? AppColors.t1),
        ),
      ),
    );
  }
}
