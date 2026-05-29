import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'f_badge.dart';
import 'f_card.dart';

/// Stub screen shown for modules that are scaffolded but not implemented yet.
/// Each Phase X build will replace these one by one.
class FPhasePlaceholder extends StatelessWidget {
  final String title;
  final String subtitle;
  final String phase;
  final IconData icon;
  final List<String> upcomingFeatures;

  const FPhasePlaceholder({
    super.key,
    required this.title,
    required this.subtitle,
    required this.phase,
    required this.icon,
    this.upcomingFeatures = const [],
  });

  @override
  Widget build(BuildContext context) {
    final card = FCard(
      borderAccentColor: AppColors.accent,
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.15),
                  borderRadius: AppRadius.md_,
                  border: Border.all(
                      color: AppColors.accent.withValues(alpha: 0.3)),
                ),
                child: Icon(icon, color: AppColors.accent, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.h1),
                    const SizedBox(height: 4),
                    Text(subtitle,
                        style: AppTextStyles.body
                            .copyWith(color: AppColors.t3)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              FBadge(phase, variant: BadgeVariant.info),
              const SizedBox(width: 8),
              const FBadge('PLANNED', variant: BadgeVariant.warning),
            ],
          ),
          if (upcomingFeatures.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text('What\'s coming', style: AppTextStyles.h3),
            const SizedBox(height: 10),
            for (final f in upcomingFeatures)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Icon(AppIcons.success,
                          size: 14, color: AppColors.accent),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(f,
                          style: AppTextStyles.body
                              .copyWith(color: AppColors.t2)),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );

    return ColoredBox(
      color: AppColors.bg0,
      child: SizedBox.expand(
        child: SingleChildScrollView(
          padding: AppSpacing.pagePadding,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: card,
            ),
          ),
        ),
      ),
    );
  }
}
