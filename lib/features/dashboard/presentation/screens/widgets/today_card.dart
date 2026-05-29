import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/f_badge.dart';
import '../../../../../core/widgets/f_card.dart';
import '../../../domain/dashboard_models.dart';

class TodayCard extends StatelessWidget {
  final TodayShoot today;
  const TodayCard({super.key, required this.today});

  (String, BadgeVariant) get _statusBadge => switch (today.status) {
        'in_progress' => ('IN PROGRESS', BadgeVariant.info),
        'wrapped' => ('WRAPPED', BadgeVariant.success),
        'cancelled' => ('CANCELLED', BadgeVariant.error),
        'rained_off' => ('RAINED OFF', BadgeVariant.warning),
        _ => ('SCHEDULED', BadgeVariant.neutral),
      };

  @override
  Widget build(BuildContext context) {
    final (badge, variant) = _statusBadge;
    return FCard(
      borderAccentColor: AppColors.green,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Today on set', style: AppTextStyles.h3),
              const SizedBox(width: 10),
              FBadge(badge, variant: variant),
              const Spacer(),
              Text(
                'Day ${today.dayNumber} of ${today.totalDays}',
                style: AppTextStyles.label.copyWith(color: AppColors.t3),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _Row(
            icon: AppIcons.locations,
            color: AppColors.deptTeal,
            label: today.locationName,
            sub: today.locationAddress,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  icon: AppIcons.clock,
                  color: AppColors.accent,
                  label: 'GENERAL CALL',
                  value: today.generalCall,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniStat(
                  icon: Icons.movie_creation_rounded,
                  color: AppColors.amber,
                  label: 'FIRST SHOT',
                  value: today.firstShot ?? '—',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniStat(
                  icon: AppIcons.talent,
                  color: AppColors.deptPurple,
                  label: 'CREW',
                  value: '${today.crewExpected}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.bg3,
              borderRadius: AppRadius.md_,
              border: Border.all(color: AppColors.b1),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.movie_filter_rounded,
                    color: AppColors.t3, size: 14),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('SCENES',
                          style: AppTextStyles.labelXs
                              .copyWith(letterSpacing: 0.6)),
                      const SizedBox(height: 2),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          for (final s in today.sceneNumbers)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.accent.withValues(alpha: 0.12),
                                borderRadius: AppRadius.sm_,
                                border: Border.all(
                                    color: AppColors.accent.withValues(alpha: 0.3)),
                              ),
                              child: Text('Sc $s',
                                  style: AppTextStyles.label
                                      .copyWith(color: AppColors.accent2)),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (today.weather != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.wb_sunny_rounded,
                    color: AppColors.amber, size: 14),
                const SizedBox(width: 6),
                Text(today.weather!,
                    style: AppTextStyles.bodySm
                        .copyWith(color: AppColors.t2)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String? sub;
  const _Row({
    required this.icon,
    required this.color,
    required this.label,
    this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: AppRadius.sm_,
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.labelLg),
              if (sub != null)
                Text(sub!,
                    style:
                        AppTextStyles.bodySm.copyWith(color: AppColors.t3)),
            ],
          ),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _MiniStat({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
              Icon(icon, color: color, size: 12),
              const SizedBox(width: 5),
              Text(label,
                  style: AppTextStyles.labelXs.copyWith(letterSpacing: 0.5)),
            ],
          ),
          const SizedBox(height: 4),
          Text(value, style: AppTextStyles.metricSm.copyWith(fontSize: 14)),
        ],
      ),
    );
  }
}
