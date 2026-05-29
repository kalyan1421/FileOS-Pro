import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';

class FCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final Color? borderAccentColor;
  final VoidCallback? onTap;

  const FCard({
    super.key,
    required this.child,
    this.padding,
    this.borderAccentColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: padding ?? AppSpacing.cardPadding,
      child: child,
    );

    final decorated = AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: AppColors.bg2,
        borderRadius: AppRadius.lg_,
        border: Border(
          left: borderAccentColor != null
              ? BorderSide(color: borderAccentColor!, width: 3)
              : const BorderSide(color: AppColors.b1),
          top: const BorderSide(color: AppColors.b1),
          right: const BorderSide(color: AppColors.b1),
          bottom: const BorderSide(color: AppColors.b1),
        ),
      ),
      child: onTap == null
          ? content
          : Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: AppRadius.lg_,
                child: content,
              ),
            ),
    );

    return MouseRegion(
      cursor:
          onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: decorated,
    );
  }
}
