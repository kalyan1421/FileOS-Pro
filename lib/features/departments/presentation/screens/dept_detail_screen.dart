import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/f_badge.dart';
import '../../../../core/widgets/f_button.dart';
import '../../../../core/widgets/f_card.dart';
import '../../../../core/widgets/f_code_badge.dart';
import '../../../../core/widgets/f_empty_state.dart';
import '../../../../core/widgets/f_error_view.dart';
import '../../../../core/widgets/f_loading.dart';
import '../../../../core/widgets/f_progress_bar.dart';
import '../../../../core/widgets/f_section_header.dart';
import '../../../budget/domain/budget_models.dart';
import '../../../budget/presentation/providers/budget_provider.dart';

class DeptDetailScreen extends ConsumerWidget {
  final String code;
  const DeptDetailScreen({super.key, required this.code});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(budgetProvider);
    return ColoredBox(
      color: AppColors.bg0,
      child: snapshot.when(
        loading: () => const FLoading(),
        error: (e, st) => FErrorView(message: e.toString()),
        data: (snap) {
          BudgetHead? head;
          for (final h in snap.departments) {
            if (h.code == code) { head = h; break; }
          }
          if (head == null) {
            return const FEmptyState(
              icon: Icons.layers_rounded,
              title: 'Department not found',
              subtitle: 'Code does not match any record.',
            );
          }
          final pendingPos = snap.purchaseOrders
              .where((p) => p.deptCode == head!.code && p.status.isPending)
              .toList();
          return _Body(head: head, pendingPos: pendingPos);
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final BudgetHead head;
  final List<PurchaseOrder> pendingPos;
  const _Body({required this.head, required this.pendingPos});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _Header(head: head),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 5, child: _BudgetCard(head: head)),
            const SizedBox(width: 16),
            Expanded(flex: 4, child: _TodaysScenesCard()),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _CrewCard(head: head)),
            const SizedBox(width: 16),
            Expanded(child: _EquipmentCard()),
          ],
        ),
        const SizedBox(height: 16),
        _PendingPosCard(pending: pendingPos),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  final BudgetHead head;
  const _Header({required this.head});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        IconButton(
          onPressed: () => context.go(RoutePaths.departments),
          icon: const Icon(Icons.arrow_back_rounded,
              color: AppColors.t2, size: 20),
        ),
        const SizedBox(width: 4),
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            color: head.color.withOpacity(0.15),
            borderRadius: AppRadius.md_,
          ),
          child: Icon(head.icon, color: head.color, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(head.name, style: AppTextStyles.h1),
                  const SizedBox(width: 10),
                  FCodeBadge(head.code),
                ],
              ),
              if (head.hodName != null)
                Text('HOD: ${head.hodName}  ·  ${head.crewCount} crew',
                    style: AppTextStyles.body
                        .copyWith(color: AppColors.t3)),
            ],
          ),
        ),
        FBadge(
          head.status == BudgetStatus.critical
              ? 'CRITICAL'
              : head.status == BudgetStatus.monitor
                  ? 'WATCH'
                  : 'ON TRACK',
          variant: head.status == BudgetStatus.critical
              ? BadgeVariant.error
              : head.status == BudgetStatus.monitor
                  ? BadgeVariant.warning
                  : BadgeVariant.success,
        ),
      ],
    );
  }
}

class _BudgetCard extends StatelessWidget {
  final BudgetHead head;
  const _BudgetCard({required this.head});

  @override
  Widget build(BuildContext context) {
    return FCard(
      borderAccentColor: head.color,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const FSectionHeader(title: 'Budget'),
          Row(
            children: [
              _Mini(label: 'Allocated',
                  value: Formatters.rupeeCompact(head.allocated),
                  color: AppColors.accent),
              const SizedBox(width: 10),
              _Mini(label: 'Spent',
                  value: Formatters.rupeeCompact(head.spent),
                  color: AppColors.gold),
              const SizedBox(width: 10),
              _Mini(label: 'Committed',
                  value: Formatters.rupeeCompact(head.committed),
                  color: AppColors.amber),
              const SizedBox(width: 10),
              _Mini(label: 'Balance',
                  value: Formatters.rupeeCompact(head.balance),
                  color: head.balance < 0 ? AppColors.red : AppColors.green),
            ],
          ),
          const SizedBox(height: 14),
          FProgressBar(value: head.committedRatio),
          const SizedBox(height: 8),
          Text(
            '${(head.committedRatio * 100).toStringAsFixed(1)}% committed  ·  EAC ${Formatters.rupeeCompact(head.eac)}  ·  Variance ${head.variance >= 0 ? '+' : ''}${Formatters.rupeeCompact(head.variance.abs())}',
            style: AppTextStyles.bodySm.copyWith(color: AppColors.t3),
          ),
        ],
      ),
    );
  }
}

class _Mini extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _Mini(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
                style: AppTextStyles.labelXs.copyWith(letterSpacing: 0.5)),
            const SizedBox(height: 3),
            Text(value, style: AppTextStyles.metricSm.copyWith(fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

class _TodaysScenesCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scenes = const [
      ('35', 'Wedding ceremony — EXT temple', '8 pg'),
      ('36', 'Villain reveal — INT hall', '4 pg'),
      ('36A', 'Insert — sacred thread', '0.5 pg'),
    ];
    return FCard(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const FSectionHeader(
              title: 'Today\'s scenes', subtitle: 'Day 12 · 3 scheduled'),
          for (final s in scenes) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.bg3,
                      borderRadius: AppRadius.sm_,
                    ),
                    alignment: Alignment.center,
                    child: Text(s.$1,
                        style: AppTextStyles.metricSm.copyWith(fontSize: 12)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(s.$2, style: AppTextStyles.label)),
                  Text(s.$3,
                      style: AppTextStyles.bodySm
                          .copyWith(color: AppColors.t3)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CrewCard extends StatelessWidget {
  final BudgetHead head;
  const _CrewCard({required this.head});

  @override
  Widget build(BuildContext context) {
    final crew = List.generate(head.crewCount, (i) => i);
    return FCard(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FSectionHeader(
              title: 'Crew', subtitle: '${head.crewCount} active'),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: [
              for (final _ in crew)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.bg3,
                    borderRadius: AppRadius.pill_,
                    border: Border.all(color: AppColors.b2),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 9,
                        backgroundColor: head.color.withOpacity(0.2),
                        child: Icon(Icons.person_rounded,
                            color: head.color, size: 11),
                      ),
                      const SizedBox(width: 6),
                      Text('Crew ${crew.indexOf(_) + 1}',
                          style: AppTextStyles.labelXs.copyWith(
                              fontSize: 11,
                              letterSpacing: 0,
                              color: AppColors.t2)),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EquipmentCard extends StatelessWidget {
  static const _equip = <(String, String, String)>[
    ('Alexa Mini LF', 'On hire', 'critical'),
    ('Komodo + Steadicam', 'On hire', 'critical'),
    ('HMI 18K × 4', 'On hire', 'critical'),
    ('Boom mic × 2', 'Owned', 'on_track'),
    ('Wireless mics × 6', 'Owned', 'on_track'),
    ('Drone Mavic 3', 'On hire', 'monitor'),
  ];

  @override
  Widget build(BuildContext context) {
    return FCard(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const FSectionHeader(
              title: 'Equipment', subtitle: '6 active items'),
          for (final e in _equip)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Icon(
                    e.$2 == 'On hire'
                        ? Icons.handyman_rounded
                        : Icons.inventory_2_rounded,
                    color: AppColors.t3,
                    size: 14,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(e.$1, style: AppTextStyles.label)),
                  FBadge(e.$2.toUpperCase(),
                      customColor: AppColors.statusColor(e.$3)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PendingPosCard extends StatelessWidget {
  final List<PurchaseOrder> pending;
  const _PendingPosCard({required this.pending});

  @override
  Widget build(BuildContext context) {
    return FCard(
      borderAccentColor: pending.isEmpty ? AppColors.green : AppColors.amber,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FSectionHeader(
            title: 'Pending purchase requests',
            subtitle: pending.isEmpty
                ? 'None waiting'
                : '${pending.length} awaiting approval',
            trailing: FButton(
              label: 'Open budget',
              icon: AppIcons.budget,
              variant: FButtonVariant.secondary,
              compact: true,
              onTap: () => context.go(RoutePaths.budgetPo),
            ),
          ),
          if (pending.isEmpty)
            Text('No pending requests from this department.',
                style: AppTextStyles.bodySm
                    .copyWith(color: AppColors.t3))
          else
            for (final po in pending) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    FCodeBadge(po.poNumber),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(po.vendorName, style: AppTextStyles.label),
                          Text(po.description,
                              style: AppTextStyles.bodySm
                                  .copyWith(color: AppColors.t3)),
                        ],
                      ),
                    ),
                    Text(Formatters.rupee(po.amount),
                        style: AppTextStyles.metricSm.copyWith(fontSize: 14)),
                  ],
                ),
              ),
            ],
        ],
      ),
    );
  }
}
