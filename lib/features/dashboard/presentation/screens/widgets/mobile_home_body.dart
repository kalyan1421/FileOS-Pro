import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/router/route_names.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/widgets/f_badge.dart';
import '../../../../../core/widgets/f_button.dart';
import '../../../../../core/widgets/f_snackbar.dart';
import '../../../domain/dashboard_models.dart';
import '../../providers/dashboard_provider.dart';

/// Editorial mobile home. Big serif numbers, rule-lined sections like a
/// printed call sheet, swipeable approval cards.
class MobileHomeBody extends ConsumerWidget {
  final DashboardSnapshot data;
  const MobileHomeBody({super.key, required this.data});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      color: AppColors.gold,
      onRefresh: () => ref.read(dashboardProvider.notifier).refresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          const SizedBox(height: 8),
          _HeroToday(today: data.today),
          const _RuleDivider(),
          _MetricsStack(metrics: data.metrics),
          const _RuleDivider(),
          _ApprovalsSection(approvals: data.pendingApprovals),
          const _RuleDivider(),
          _AlertsSection(alerts: data.alerts),
          const _RuleDivider(),
          _DeptStrip(depts: data.departments),
          const SizedBox(height: 28),
          _Footer(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ── Hero today card ────────────────────────────────────────────────

class _HeroToday extends StatelessWidget {
  final TodayShoot today;
  const _HeroToday({required this.today});

  @override
  Widget build(BuildContext context) {
    final completionPct =
        (today.dayNumber / today.totalDays * 100).toStringAsFixed(0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('TODAY · ${today.status.toUpperCase().replaceAll('_', ' ')}',
                  style: AppTextStyles.kicker),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 1,
                  color: AppColors.gold.withOpacity(0.3),
                ),
              ),
              const SizedBox(width: 8),
              Text('$completionPct%',
                  style: AppTextStyles.kicker
                      .copyWith(color: AppColors.t3)),
            ],
          ),
          const SizedBox(height: 12),
          // Big serif day number
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Day ',
                      style: AppTextStyles.editorial
                          .copyWith(color: AppColors.t3, fontSize: 22),
                    ),
                    TextSpan(
                      text: '${today.dayNumber}',
                      style: AppTextStyles.numericLarge.copyWith(
                        color: AppColors.t1,
                        fontSize: 72,
                      ),
                    ),
                    TextSpan(
                      text: ' / ${today.totalDays}',
                      style: AppTextStyles.editorial
                          .copyWith(color: AppColors.t3, fontSize: 22),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(today.locationName,
              style:
                  AppTextStyles.bodyLg.copyWith(color: AppColors.t1)),
          if (today.locationAddress != null) ...[
            const SizedBox(height: 2),
            Text(today.locationAddress!,
                style:
                    AppTextStyles.bodySm.copyWith(color: AppColors.t3)),
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              _CallChip(
                  label: 'GENERAL CALL',
                  value: today.generalCall,
                  color: AppColors.gold),
              const SizedBox(width: 8),
              _CallChip(
                  label: 'FIRST SHOT',
                  value: today.firstShot ?? '—',
                  color: AppColors.accent),
              const SizedBox(width: 8),
              _CallChip(
                  label: 'CREW',
                  value: '${today.crewExpected}',
                  color: AppColors.deptPurple),
            ],
          ),
          const SizedBox(height: 14),
          // Scene chips
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final s in today.sceneNumbers)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.12),
                    borderRadius: AppRadius.sm_,
                    border: Border.all(
                        color: AppColors.accent.withOpacity(0.35)),
                  ),
                  child: Text('Sc $s',
                      style: AppTextStyles.label
                          .copyWith(color: AppColors.accent2)),
                ),
              if (today.weather != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.bg3,
                    borderRadius: AppRadius.sm_,
                    border: Border.all(color: AppColors.b2),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.wb_sunny_rounded,
                          color: AppColors.amber, size: 12),
                      const SizedBox(width: 6),
                      Text(today.weather!,
                          style: AppTextStyles.label
                              .copyWith(color: AppColors.t2)),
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

class _CallChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _CallChip(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.bg2,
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
            Text(label,
                style: AppTextStyles.labelXs
                    .copyWith(fontSize: 8, letterSpacing: 0.5)),
            const SizedBox(height: 2),
            Text(value,
                style: AppTextStyles.editorial.copyWith(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}

// ── Rule divider — printed-call-sheet vibe ──────────────────────────

class _RuleDivider extends StatelessWidget {
  const _RuleDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Container(
            width: 8, height: 8,
            decoration: BoxDecoration(
              color: AppColors.gold.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
              child: Container(
                  height: 1, color: AppColors.b1.withOpacity(0.6))),
          const SizedBox(width: 8),
          Container(
            width: 8, height: 8,
            decoration: BoxDecoration(
              color: AppColors.gold.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Metrics ───────────────────────────────────────────────────────

class _MetricsStack extends StatelessWidget {
  final List<DashboardMetric> metrics;
  const _MetricsStack({required this.metrics});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('NUMBERS', style: AppTextStyles.kicker),
          const SizedBox(height: 2),
          Text('Snapshot',
              style: AppTextStyles.editorial),
          const SizedBox(height: 14),
          // 2-column grid of metrics
          LayoutBuilder(
            builder: (context, c) {
              const gap = 8.0;
              final tileW = (c.maxWidth - gap) / 2;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final m in metrics)
                    SizedBox(width: tileW, child: _MetricTile(metric: m)),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final DashboardMetric metric;
  const _MetricTile({required this.metric});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: AppColors.bg2,
        borderRadius: AppRadius.md_,
        border: Border(
          left: BorderSide(color: metric.accentColor, width: 3),
          top: const BorderSide(color: AppColors.b1),
          right: const BorderSide(color: AppColors.b1),
          bottom: const BorderSide(color: AppColors.b1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(metric.label.toUpperCase(),
              style: AppTextStyles.labelXs.copyWith(letterSpacing: 0.6)),
          const SizedBox(height: 8),
          Text(metric.value,
              style: AppTextStyles.editorial
                  .copyWith(fontSize: 22, color: metric.accentColor)),
          if (metric.sub != null) ...[
            const SizedBox(height: 2),
            Text(metric.sub!,
                style: AppTextStyles.bodySm
                    .copyWith(color: AppColors.t3)),
          ],
          if (metric.trend != null) ...[
            const SizedBox(height: 4),
            Text(metric.trend!,
                style: AppTextStyles.labelXs.copyWith(
                  color: metric.accentColor,
                  letterSpacing: 0.3,
                )),
          ],
        ],
      ),
    );
  }
}

// ── Pending approvals ─────────────────────────────────────────────

class _ApprovalsSection extends ConsumerWidget {
  final List<PendingApproval> approvals;
  const _ApprovalsSection({required this.approvals});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('AWAITING YOU', style: AppTextStyles.kicker),
                    const SizedBox(height: 2),
                    Text('${approvals.length} approvals',
                        style: AppTextStyles.editorial),
                  ],
                ),
              ),
              if (approvals.isNotEmpty)
                TextButton.icon(
                  onPressed: () => context.go(RoutePaths.budgetPo),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 13),
                  label: const Text('See all'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.gold,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (approvals.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.bg2,
                borderRadius: AppRadius.md_,
                border: Border.all(color: AppColors.b1),
              ),
              child: Row(
                children: [
                  const Icon(AppIcons.success,
                      color: AppColors.green, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('All clear — no pending approvals.',
                        style: AppTextStyles.body),
                  ),
                ],
              ),
            )
          else
            for (final a in approvals)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _ApprovalCard(approval: a),
              ),
        ],
      ),
    );
  }
}

class _ApprovalCard extends ConsumerWidget {
  final PendingApproval approval;
  const _ApprovalCard({required this.approval});

  Color _urgencyColor() => switch (approval.urgency) {
        'critical' => AppColors.red,
        'urgent' => AppColors.amber,
        _ => AppColors.t3,
      };

  String _ago() {
    final d = DateTime.now().difference(approval.requestedAt);
    if (d.inMinutes < 60) return '${d.inMinutes}m ago';
    if (d.inHours < 24) return '${d.inHours}h ago';
    return '${d.inDays}d ago';
  }

  Future<void> _approve(BuildContext context, WidgetRef ref) async {
    await ref.read(dashboardProvider.notifier).approve(approval.id);
    if (context.mounted) {
      FSnackbar.show(context,
          message: 'Approved ${approval.poNumber}',
          variant: FSnackbarVariant.success);
    }
  }

  Future<void> _reject(BuildContext context, WidgetRef ref) async {
    await ref.read(dashboardProvider.notifier).reject(approval.id, 'Rejected');
    if (context.mounted) {
      FSnackbar.show(context,
          message: 'Rejected ${approval.poNumber}',
          variant: FSnackbarVariant.warning);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.bg2,
        borderRadius: AppRadius.md_,
        border: Border.all(color: AppColors.b1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.bg3,
                  borderRadius: AppRadius.xs_,
                  border: Border.all(color: AppColors.b2),
                ),
                child: Text(approval.deptCode, style: AppTextStyles.code),
              ),
              const SizedBox(width: 6),
              Text(approval.poNumber,
                  style: AppTextStyles.labelXs.copyWith(
                      color: AppColors.t3, letterSpacing: 0.2)),
              const Spacer(),
              if (approval.urgency != 'normal')
                FBadge(approval.urgency.toUpperCase(),
                    customColor: _urgencyColor()),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(approval.vendorName,
                        style:
                            AppTextStyles.label.copyWith(fontSize: 14)),
                    if (approval.note != null)
                      Text(approval.note!,
                          style: AppTextStyles.bodySm
                              .copyWith(color: AppColors.t3)),
                    const SizedBox(height: 4),
                    Text('${approval.requestedBy} · ${_ago()}',
                        style: AppTextStyles.bodySm
                            .copyWith(color: AppColors.t4)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(Formatters.rupee(approval.amount),
                  style: AppTextStyles.editorial.copyWith(fontSize: 18)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FButton(
                  label: 'Reject',
                  icon: AppIcons.reject,
                  variant: FButtonVariant.secondary,
                  compact: true,
                  onTap: () => _reject(context, ref),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FButton(
                  label: 'Approve',
                  icon: AppIcons.approve,
                  compact: true,
                  onTap: () => _approve(context, ref),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Alerts ──────────────────────────────────────────────────────

class _AlertsSection extends StatelessWidget {
  final List<DashboardAlert> alerts;
  const _AlertsSection({required this.alerts});

  (Color, IconData) _styleFor(AlertLevel l) => switch (l) {
        AlertLevel.critical => (AppColors.red, AppIcons.error),
        AlertLevel.warning => (AppColors.amber, AppIcons.alert),
        AlertLevel.info => (AppColors.accent, AppIcons.info),
        AlertLevel.success => (AppColors.green, AppIcons.success),
      };

  @override
  Widget build(BuildContext context) {
    if (alerts.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ATTENTION', style: AppTextStyles.kicker),
          const SizedBox(height: 2),
          Text('Alerts', style: AppTextStyles.editorial),
          const SizedBox(height: 12),
          for (var i = 0; i < alerts.length; i++) ...[
            _AlertRow(alert: alerts[i], style: _styleFor(alerts[i].level)),
            if (i < alerts.length - 1)
              Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                height: 1,
                color: AppColors.b1.withOpacity(0.5),
              ),
          ],
        ],
      ),
    );
  }
}

class _AlertRow extends StatelessWidget {
  final DashboardAlert alert;
  final (Color, IconData) style;
  const _AlertRow({required this.alert, required this.style});

  String _ago() {
    final d = DateTime.now().difference(alert.when);
    if (d.inMinutes < 60) return '${d.inMinutes}m';
    if (d.inHours < 24) return '${d.inHours}h';
    return '${d.inDays}d';
  }

  @override
  Widget build(BuildContext context) {
    final (color, icon) = style;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: alert.actionRoute == null
            ? null
            : () => context.go(alert.actionRoute!),
        borderRadius: AppRadius.sm_,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: AppRadius.sm_,
              ),
              child: Icon(icon, color: color, size: 16),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(alert.title,
                            style: AppTextStyles.label
                                .copyWith(color: color)),
                      ),
                      Text(_ago(),
                          style: AppTextStyles.labelXs
                              .copyWith(color: AppColors.t4)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(alert.description,
                      style: AppTextStyles.bodySm
                          .copyWith(color: AppColors.t2)),
                  if (alert.actionLabel != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(alert.actionLabel!,
                            style: AppTextStyles.label
                                .copyWith(color: AppColors.gold)),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward_rounded,
                            size: 12, color: AppColors.gold),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Dept strip (horizontal scroll) ────────────────────────────────

class _DeptStrip extends StatelessWidget {
  final List<DeptBudget> depts;
  const _DeptStrip({required this.depts});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 4),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('SPEND BY DEPT', style: AppTextStyles.kicker),
                    const SizedBox(height: 2),
                    Text('Where the money goes',
                        style: AppTextStyles.editorial),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: () => context.go(RoutePaths.departments),
                icon: const Icon(Icons.arrow_forward_rounded, size: 13),
                label: const Text('All'),
                style: TextButton.styleFrom(foregroundColor: AppColors.gold),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 132,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            itemCount: depts.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) => _DeptStripCard(d: depts[i]),
          ),
        ),
      ],
    );
  }
}

class _DeptStripCard extends StatelessWidget {
  final DeptBudget d;
  const _DeptStripCard({required this.d});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 156,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.bg2,
        borderRadius: AppRadius.md_,
        border: Border(
          top: BorderSide(color: d.color, width: 2),
          left: const BorderSide(color: AppColors.b1),
          right: const BorderSide(color: AppColors.b1),
          bottom: const BorderSide(color: AppColors.b1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(d.icon, color: d.color, size: 14),
              const SizedBox(width: 6),
              Expanded(
                child: Text(d.name,
                    style: AppTextStyles.label.copyWith(fontSize: 12),
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(Formatters.rupeeCompact(d.spent),
              style: AppTextStyles.editorial.copyWith(fontSize: 18)),
          Text('of ${Formatters.rupeeCompact(d.allocated)}',
              style:
                  AppTextStyles.bodySm.copyWith(color: AppColors.t3)),
          const Spacer(),
          ClipRRect(
            borderRadius: AppRadius.pill_,
            child: LinearProgressIndicator(
              value: d.committedRatio.clamp(0, 1),
              minHeight: 4,
              backgroundColor: AppColors.bg4,
              valueColor: AlwaysStoppedAnimation(
                d.committedRatio >= 0.9
                    ? AppColors.red
                    : d.committedRatio >= 0.75
                        ? AppColors.amber
                        : AppColors.green,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text('${(d.committedRatio * 100).toStringAsFixed(0)}% used',
              style: AppTextStyles.labelXs
                  .copyWith(color: AppColors.t2, letterSpacing: 0.3)),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Container(
            width: 1, height: 24, color: AppColors.gold.withOpacity(0.4)),
          const SizedBox(width: 10),
          Expanded(
            child: Text('FilmOS · AMARA · Editorial cut',
                style: AppTextStyles.kicker
                    .copyWith(color: AppColors.t3)),
          ),
          Text('v1.0',
              style:
                  AppTextStyles.labelXs.copyWith(color: AppColors.t4)),
        ],
      ),
    );
  }
}
