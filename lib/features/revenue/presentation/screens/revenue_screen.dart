import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
import '../../domain/revenue_models.dart';
import '../providers/revenue_provider.dart';
import 'widgets/revenue_chrome.dart';

class RevenueScreen extends ConsumerWidget {
  const RevenueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(revenueProvider);
    return RevenuePageScaffold(
      trailing: FButton(
        label: 'View as investor',
        icon: AppIcons.share,
        variant: FButtonVariant.secondary,
        onTap: () => context.go('/investor/dashboard'),
      ),
      child: snapshot.when(
        loading: () => const FLoading(message: 'Loading revenue…'),
        error: (e, st) => FErrorView(
          title: 'Revenue unavailable',
          message: e.toString(),
          onRetry: () => ref.read(revenueProvider.notifier).refresh(),
        ),
        data: (snap) => _Body(snap: snap),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  final RevenueSnapshot snap;
  const _Body({required this.snap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobile = MediaQuery.of(context).size.width < 768;
    return RefreshIndicator(
      onRefresh: () => ref.read(revenueProvider.notifier).refresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          _PLHero(snap: snap),
          const SizedBox(height: 16),
          if (isMobile) ...[
            _PreSalesCard(snap: snap),
            const SizedBox(height: 12),
            _BoSummaryCard(snap: snap),
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: _PreSalesCard(snap: snap)),
                const SizedBox(width: 16),
                Expanded(flex: 4, child: _BoSummaryCard(snap: snap)),
              ],
            ),
          const SizedBox(height: 16),
          _TimelineChart(snap: snap),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _PLHero extends StatelessWidget {
  final RevenueSnapshot snap;
  const _PLHero({required this.snap});

  @override
  Widget build(BuildContext context) {
    final recovered = snap.totalRevenue;
    final total = snap.costs.total;
    final ratio = snap.recoveryRatio;
    final isProfit = ratio >= 1;

    return FCard(
      borderAccentColor: isProfit ? AppColors.green : AppColors.gold,
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, c) {
              final narrow = c.maxWidth < 420;
              if (narrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('Break-even tracker', style: AppTextStyles.h2),
                        const SizedBox(width: 10),
                        FBadge(
                          isProfit ? 'IN PROFIT' : 'IN PROGRESS',
                          variant: isProfit
                              ? BadgeVariant.success
                              : BadgeVariant.warning,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${(ratio * 100).toStringAsFixed(1)}%',
                      style: AppTextStyles.display.copyWith(
                        fontSize: 44,
                        color: isProfit ? AppColors.green : AppColors.gold,
                      ),
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  Text('Break-even tracker', style: AppTextStyles.h2),
                  const SizedBox(width: 12),
                  FBadge(
                    isProfit ? 'IN PROFIT' : 'IN PROGRESS',
                    variant: isProfit
                        ? BadgeVariant.success
                        : BadgeVariant.warning,
                  ),
                  const Spacer(),
                  Text(
                    '${(ratio * 100).toStringAsFixed(1)}%',
                    style: AppTextStyles.display.copyWith(
                      color: isProfit ? AppColors.green : AppColors.gold,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 4),
          Text(
            isProfit
                ? 'Recovered ${Formatters.rupeeCompact(recovered)} of ${Formatters.rupeeCompact(total)}'
                : '${Formatters.rupeeCompact(snap.remainingToBreakeven)} more to break even',
            style: AppTextStyles.body.copyWith(color: AppColors.t2),
          ),
          const SizedBox(height: 18),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: ratio.clamp(0, 1.5)),
            duration: const Duration(milliseconds: 1400),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => Stack(
              children: [
                ClipRRect(
                  borderRadius: AppRadius.pill_,
                  child: Container(
                    height: 14,
                    color: AppColors.bg4,
                  ),
                ),
                ClipRRect(
                  borderRadius: AppRadius.pill_,
                  child: FractionallySizedBox(
                    widthFactor: (v / 1.5).clamp(0.0, 1.0),
                    child: Container(
                      height: 14,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isProfit
                              ? [AppColors.greenDim, AppColors.green]
                              : [AppColors.gold, AppColors.green],
                        ),
                      ),
                    ),
                  ),
                ),
                // Break-even marker at 1.0x
                Positioned(
                  left: 0,
                  right: 0,
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: 1 / 1.5,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        width: 2,
                        height: 18,
                        margin: const EdgeInsets.only(top: -2),
                        color: AppColors.t1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text('₹0',
                  style:
                      AppTextStyles.labelXs.copyWith(color: AppColors.t3)),
              const Spacer(),
              Text('Break-even ${Formatters.rupeeCompact(total)}',
                  style: AppTextStyles.labelXs
                      .copyWith(color: AppColors.t2)),
              const Spacer(),
              Text('150%',
                  style:
                      AppTextStyles.labelXs.copyWith(color: AppColors.t3)),
            ],
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, c) {
              final stats = [
                _Stat(
                  label: 'Total investment',
                  value: Formatters.rupeeCompact(total),
                  sub:
                      'Production ${Formatters.rupeeCompact(snap.costs.production)} · Marketing ${Formatters.rupeeCompact(snap.costs.marketing)} · Distribution ${Formatters.rupeeCompact(snap.costs.distribution)}',
                  color: AppColors.gold,
                ),
                _Stat(
                  label: 'Total revenue',
                  value: Formatters.rupeeCompact(recovered),
                  sub:
                      'Pre-sales ${Formatters.rupeeCompact(snap.preSalesReceived)} · Box office ${Formatters.rupeeCompact(snap.boxOfficeShare)}',
                  color: AppColors.accent,
                ),
                _Stat(
                  label: isProfit ? 'Profit' : 'Still needed',
                  value:
                      Formatters.rupeeCompact((recovered - total).abs()),
                  sub: isProfit
                      ? 'Above break-even'
                      : 'To break even',
                  color: isProfit ? AppColors.green : AppColors.amber,
                ),
              ];
              if (c.maxWidth < 700) {
                return Column(
                  children: [
                    for (var i = 0; i < stats.length; i++) ...[
                      stats[i],
                      if (i < stats.length - 1) const SizedBox(height: 10),
                    ],
                  ],
                );
              }
              return Row(
                children: [
                  for (var i = 0; i < stats.length; i++) ...[
                    stats[i],
                    if (i < stats.length - 1) const SizedBox(width: 14),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final Color color;
  const _Stat(
      {required this.label,
      required this.value,
      required this.sub,
      required this.color});

  @override
  Widget build(BuildContext context) {
    final inRow = context.findAncestorWidgetOfExactType<Row>() != null;
    final tile = Container(
      width: inRow ? null : double.infinity,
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
          Text(value,
              style: AppTextStyles.metricMd.copyWith(color: color)),
          const SizedBox(height: 4),
          Text(sub,
              style: AppTextStyles.bodySm.copyWith(color: AppColors.t3)),
        ],
      ),
    );
    return inRow ? Expanded(child: tile) : tile;
  }
}

class _PreSalesCard extends StatelessWidget {
  final RevenueSnapshot snap;
  const _PreSalesCard({required this.snap});

  Color _colorFor(DealType t) => switch (t) {
        DealType.ott => AppColors.deptPurple,
        DealType.satellite => AppColors.accent,
        DealType.music => AppColors.deptPink,
        DealType.dubbing => AppColors.deptCyan,
        DealType.brand => AppColors.gold,
        DealType.overseas => AppColors.deptOrange,
      };

  @override
  Widget build(BuildContext context) {
    final byType = snap.preSalesByType;
    final total = byType.values.fold<double>(0, (s, v) => s + v);

    return FCard(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FSectionHeader(
            title: 'Pre-sales',
            subtitle:
                '${Formatters.rupeeCompact(snap.preSalesReceived)} received of ${Formatters.rupeeCompact(total)} contracted',
          ),
          for (final entry in byType.entries) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8, height: 8,
                        decoration: BoxDecoration(
                          color: _colorFor(entry.key),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(entry.key.label, style: AppTextStyles.label),
                      const Spacer(),
                      Text(Formatters.rupeeCompact(entry.value),
                          style: AppTextStyles.label),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: AppRadius.pill_,
                    child: LinearProgressIndicator(
                      value:
                          (entry.value / total).clamp(0, 1),
                      minHeight: 5,
                      backgroundColor: AppColors.bg4,
                      valueColor:
                          AlwaysStoppedAnimation(_colorFor(entry.key)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BoSummaryCard extends StatelessWidget {
  final RevenueSnapshot snap;
  const _BoSummaryCard({required this.snap});

  @override
  Widget build(BuildContext context) {
    final totalMg =
        snap.territories.fold<double>(0, (s, t) => s + t.mgAmount);
    final totalAdv =
        snap.territories.fold<double>(0, (s, t) => s + t.advancePaid);

    return FCard(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const FSectionHeader(
            title: 'Box office',
            subtitle: 'Pre-release — distributor MGs committed',
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('MG COMMITTED',
                        style: AppTextStyles.labelXs
                            .copyWith(letterSpacing: 0.5)),
                    const SizedBox(height: 4),
                    Text(Formatters.rupeeCompact(totalMg),
                        style: AppTextStyles.metricMd
                            .copyWith(color: AppColors.green)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ADVANCES IN',
                        style: AppTextStyles.labelXs
                            .copyWith(letterSpacing: 0.5)),
                    const SizedBox(height: 4),
                    Text(Formatters.rupeeCompact(totalAdv),
                        style: AppTextStyles.metricMd
                            .copyWith(color: AppColors.gold)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.b1, height: 1),
          const SizedBox(height: 8),
          for (final t in snap.territories.take(6)) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Text(t.territory.flag, style: const TextStyle(fontSize: 14)),
                  const SizedBox(width: 8),
                  Expanded(
                      child:
                          Text(t.territory.label, style: AppTextStyles.label)),
                  Text(Formatters.rupeeCompact(t.mgAmount),
                      style: AppTextStyles.label),
                ],
              ),
            ),
          ],
          if (snap.territories.length > 6) ...[
            const SizedBox(height: 6),
            Text('+ ${snap.territories.length - 6} more territories',
                style:
                    AppTextStyles.bodySm.copyWith(color: AppColors.t3)),
          ],
        ],
      ),
    );
  }
}

class _TimelineChart extends StatelessWidget {
  final RevenueSnapshot snap;
  const _TimelineChart({required this.snap});

  @override
  Widget build(BuildContext context) {
    if (snap.timeline.isEmpty) return const SizedBox.shrink();

    final spots = <FlSpot>[];
    final first = snap.timeline.first.date;
    for (var i = 0; i < snap.timeline.length; i++) {
      final p = snap.timeline[i];
      final dx = p.date.difference(first).inDays.toDouble();
      spots.add(FlSpot(dx, p.cumulativeRevenue / 1e7)); // Cr
    }

    final maxY = (spots.map((s) => s.y).reduce((a, b) => a > b ? a : b)) * 1.2;
    final breakeven = snap.costs.total / 1e7;

    return FCard(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FSectionHeader(
            title: 'Revenue timeline',
            subtitle: 'Cumulative collection in ₹ Cr',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Dot(color: AppColors.green, label: 'Revenue'),
                const SizedBox(width: 14),
                _Dot(color: AppColors.red, label: 'Break-even'),
              ],
            ),
          ),
          SizedBox(
            height: 240,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: spots.last.x,
                minY: 0,
                maxY: maxY,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxY / 4,
                  getDrawingHorizontalLine: (_) => const FlLine(
                      color: AppColors.b1, strokeWidth: 0.6),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      interval: maxY / 4,
                      getTitlesWidget: (value, _) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Text(
                          '₹${value.toStringAsFixed(1)}Cr',
                          style: AppTextStyles.labelXs
                              .copyWith(color: AppColors.t3, fontSize: 9),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      interval: spots.last.x / 5,
                      getTitlesWidget: (value, _) {
                        final daysAgo = (spots.last.x - value).toInt();
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            daysAgo == 0 ? 'Now' : '-${daysAgo}d',
                            style: AppTextStyles.labelXs
                                .copyWith(color: AppColors.t3),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                extraLinesData: ExtraLinesData(horizontalLines: [
                  HorizontalLine(
                    y: breakeven,
                    color: AppColors.red.withOpacity(0.7),
                    strokeWidth: 1.5,
                    dashArray: const [4, 4],
                    label: HorizontalLineLabel(
                      show: true,
                      alignment: Alignment.topRight,
                      style: AppTextStyles.labelXs
                          .copyWith(color: AppColors.red),
                      labelResolver: (_) =>
                          'BREAK-EVEN ₹${breakeven.toStringAsFixed(1)}Cr',
                    ),
                  ),
                ]),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    curveSmoothness: 0.2,
                    barWidth: 3,
                    color: AppColors.green,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (_, __, ___, ____) =>
                          FlDotCirclePainter(
                        radius: 3,
                        color: AppColors.green,
                        strokeWidth: 0,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          AppColors.green.withOpacity(0.3),
                          AppColors.green.withOpacity(0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => AppColors.bg4,
                    tooltipRoundedRadius: AppRadius.sm,
                    tooltipBorder:
                        const BorderSide(color: AppColors.b2),
                    getTooltipItems: (touched) => touched
                        .map((spot) {
                          final idx = spots.indexOf(spot);
                          final label = idx >= 0 && idx < snap.timeline.length
                              ? snap.timeline[idx].label
                              : '';
                          return LineTooltipItem(
                            '₹${spot.y.toStringAsFixed(2)}Cr\n$label',
                            AppTextStyles.bodySm.copyWith(color: AppColors.t1),
                          );
                        })
                        .toList(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final Color color;
  final String label;
  const _Dot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label,
            style: AppTextStyles.labelXs.copyWith(letterSpacing: 0.4)),
      ],
    );
  }
}
