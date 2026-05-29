import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_text_styles.dart';

class FProgressBar extends StatelessWidget {
  final double value; // 0.0 to 1.0+
  final Color? color;
  final double height;
  final bool showLabel;

  const FProgressBar({
    super.key,
    required this.value,
    this.color,
    this.height = 5.0,
    this.showLabel = true,
  });

  Color get _statusColor {
    if (color != null) return color!;
    if (value >= 0.9) return AppColors.red;
    if (value >= 0.75) return AppColors.amber;
    return AppColors.green;
  }

  @override
  Widget build(BuildContext context) {
    final c = _statusColor;
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: AppRadius.pill_,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value.clamp(0, 1)),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              builder: (_, v, __) => LinearProgressIndicator(
                value: v,
                minHeight: height,
                backgroundColor: AppColors.bg4,
                valueColor: AlwaysStoppedAnimation(c),
              ),
            ),
          ),
        ),
        if (showLabel) ...[
          const SizedBox(width: 8),
          SizedBox(
            width: 38,
            child: Text(
              '${(value * 100).toStringAsFixed(0)}%',
              style: AppTextStyles.label.copyWith(color: c),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ],
    );
  }
}
