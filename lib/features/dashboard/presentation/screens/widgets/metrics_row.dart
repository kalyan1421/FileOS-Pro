import 'package:flutter/material.dart';

import '../../../../../core/widgets/f_metric_card.dart';
import '../../../domain/dashboard_models.dart';

class MetricsRow extends StatelessWidget {
  final List<DashboardMetric> metrics;
  const MetricsRow({super.key, required this.metrics});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final cols = w >= 1200
            ? 6
            : w >= 900
                ? 4
                : w >= 600
                    ? 3
                    : 2;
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
                  trend: m.trend,
                  accentColor: m.accentColor,
                ),
              ),
          ],
        );
      },
    );
  }
}
