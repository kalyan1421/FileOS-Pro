import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_text_styles.dart';

class FMetricCard extends StatefulWidget {
  final String label;
  final String value;
  final String? sub;
  final String? trend;
  final Color accentColor;
  final VoidCallback? onTap;

  const FMetricCard({
    super.key,
    required this.label,
    required this.value,
    this.sub,
    this.trend,
    required this.accentColor,
    this.onTap,
  });

  @override
  State<FMetricCard> createState() => _FMetricCardState();
}

class _FMetricCardState extends State<FMetricCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 150));
    _scale = Tween(begin: 1.0, end: 1.025)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        setState(() => _hovered = true);
        _ctrl.forward();
      },
      onExit: (_) {
        setState(() => _hovered = false);
        _ctrl.reverse();
      },
      child: ScaleTransition(
        scale: _scale,
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              color: _hovered ? AppColors.bg3 : AppColors.bg2,
              borderRadius: AppRadius.lg_,
              border: Border(
                top: BorderSide(color: widget.accentColor, width: 3),
                left: BorderSide(
                    color: _hovered
                        ? widget.accentColor.withOpacity(0.3)
                        : AppColors.b1),
                right: BorderSide(
                    color: _hovered
                        ? widget.accentColor.withOpacity(0.3)
                        : AppColors.b1),
                bottom: BorderSide(
                    color: _hovered
                        ? widget.accentColor.withOpacity(0.3)
                        : AppColors.b1),
              ),
              boxShadow:
                  _hovered ? AppShadows.accent(widget.accentColor) : [],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                    height: 3,
                    width: 32,
                    decoration: BoxDecoration(
                        color: widget.accentColor,
                        borderRadius: AppRadius.pill_)),
                const SizedBox(height: 10),
                Text(widget.label.toUpperCase(),
                    style: AppTextStyles.labelSm),
                const SizedBox(height: 4),
                Text(widget.value, style: AppTextStyles.metric),
                if (widget.sub != null) ...[
                  const SizedBox(height: 3),
                  Text(widget.sub!,
                      style:
                          AppTextStyles.bodySm.copyWith(color: AppColors.t3)),
                ],
                if (widget.trend != null) ...[
                  const SizedBox(height: 2),
                  Text(widget.trend!,
                      style: AppTextStyles.label
                          .copyWith(color: widget.accentColor)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
