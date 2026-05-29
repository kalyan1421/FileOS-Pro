import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/f_card.dart';
import '../../../../../core/widgets/f_empty_state.dart';
import '../../../../../core/widgets/f_section_header.dart';
import '../../../domain/dashboard_models.dart';

class AlertFeed extends StatelessWidget {
  final List<DashboardAlert> alerts;
  const AlertFeed({super.key, required this.alerts});

  @override
  Widget build(BuildContext context) {
    return FCard(
      borderAccentColor: AppColors.red,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FSectionHeader(
            title: 'Alerts',
            subtitle: '${alerts.length} active',
          ),
          if (alerts.isEmpty)
            const FEmptyState(
              icon: AppIcons.success,
              title: 'No alerts',
              subtitle: 'Everything\'s on track.',
            )
          else
            for (var i = 0; i < alerts.length; i++) ...[
              _AlertTile(alert: alerts[i]),
              if (i < alerts.length - 1)
                const Divider(color: AppColors.b1, height: 1),
            ],
        ],
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  final DashboardAlert alert;
  const _AlertTile({required this.alert});

  (Color, IconData) _styleFor() => switch (alert.level) {
        AlertLevel.critical => (AppColors.red, AppIcons.error),
        AlertLevel.warning => (AppColors.amber, AppIcons.alert),
        AlertLevel.info => (AppColors.accent, AppIcons.info),
        AlertLevel.success => (AppColors.green, AppIcons.success),
      };

  String _ago() {
    final diff = DateTime.now().difference(alert.when);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return '${diff.inDays}d';
  }

  @override
  Widget build(BuildContext context) {
    final (color, icon) = _styleFor();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: AppRadius.sm_,
            ),
            child: Icon(icon, color: color, size: 14),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(alert.title,
                          style: AppTextStyles.label.copyWith(color: color)),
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
                if (alert.actionLabel != null && alert.actionRoute != null) ...[
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: () => context.go(alert.actionRoute!),
                    child: Row(
                      children: [
                        Text(alert.actionLabel!,
                            style: AppTextStyles.label
                                .copyWith(color: AppColors.accent)),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward_rounded,
                            size: 12, color: AppColors.accent),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
