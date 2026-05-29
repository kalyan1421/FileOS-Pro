import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/f_card.dart';
import '../../../../../core/widgets/f_section_header.dart';
import '../../../domain/dashboard_models.dart';

class BurnRateChart extends StatelessWidget {
  final List<BurnRatePoint> points;
  const BurnRateChart({super.key, required this.points});

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return const SizedBox.shrink();
    }

    final maxY = points
            .map((p) => p.actualSpend > p.plannedSpend
                ? p.actualSpend
                : p.plannedSpend)
            .reduce((a, b) => a > b ? a : b) *
        1.15;

    final planned = [
      for (final p in points) FlSpot(p.dayNumber.toDouble(), p.plannedSpend),
    ];
    final actual = [
      for (final p in points) FlSpot(p.dayNumber.toDouble(), p.actualSpend),
    ];

    return FCard(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FSectionHeader(
            title: 'Burn-rate',
            subtitle: 'Actual vs planned spend (₹ lakhs)',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _LegendDot(color: AppColors.accent, label: 'Planned'),
                const SizedBox(width: 12),
                _LegendDot(color: AppColors.red, label: 'Actual'),
              ],
            ),
          ),
          SizedBox(
            height: 220,
            child: Padding(
              padding: const EdgeInsets.only(top: 6, right: 6),
              child: LineChart(
                LineChartData(
                  minX: points.first.dayNumber.toDouble(),
                  maxX: points.last.dayNumber.toDouble(),
                  minY: 0,
                  maxY: maxY,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: maxY / 4,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: AppColors.b1,
                      strokeWidth: 0.6,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        interval: maxY / 4,
                        getTitlesWidget: (value, _) => Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Text(
                            '${value.toStringAsFixed(0)}L',
                            style: AppTextStyles.labelXs
                                .copyWith(color: AppColors.t3),
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 24,
                        interval: 2,
                        getTitlesWidget: (value, _) => Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            'D${value.toInt()}',
                            style: AppTextStyles.labelXs
                                .copyWith(color: AppColors.t3),
                          ),
                        ),
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (_) => AppColors.bg4,
                      tooltipRoundedRadius: AppRadius.sm,
                      tooltipBorder:
                          BorderSide(color: AppColors.b2),
                      getTooltipItems: (touched) => touched
                          .map((spot) => LineTooltipItem(
                                'D${spot.x.toInt()}  ₹${spot.y.toStringAsFixed(1)}L',
                                AppTextStyles.bodySm
                                    .copyWith(color: AppColors.t1),
                              ))
                          .toList(),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: planned,
                      isCurved: true,
                      barWidth: 2,
                      color: AppColors.accent.withValues(alpha: 0.7),
                      dashArray: const [5, 4],
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(show: false),
                    ),
                    LineChartBarData(
                      spots: actual,
                      isCurved: true,
                      barWidth: 2.5,
                      color: AppColors.red,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (_, __, ___, ____) =>
                            FlDotCirclePainter(
                          radius: 2.5,
                          color: AppColors.red,
                          strokeWidth: 0,
                        ),
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          colors: [
                            AppColors.red.withValues(alpha: 0.2),
                            AppColors.red.withValues(alpha: 0),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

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
