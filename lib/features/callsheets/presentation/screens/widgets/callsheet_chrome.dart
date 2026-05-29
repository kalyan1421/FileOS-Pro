import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/router/route_names.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_text_styles.dart';

class CallSheetTabBar extends StatelessWidget {
  const CallSheetTabBar({super.key});

  static const _tabs = <_CsTab>[
    _CsTab(label: 'All sheets', icon: AppIcons.callsheets, path: RoutePaths.callsheets),
    _CsTab(label: 'Create / Edit', icon: AppIcons.add, path: RoutePaths.callsheetsCreate),
    _CsTab(label: 'DPR', icon: AppIcons.receipt, path: RoutePaths.callsheetsDpr),
  ];

  @override
  Widget build(BuildContext context) {
    final p = GoRouterState.of(context).uri.path;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.bg2,
        borderRadius: AppRadius.lg_,
        border: Border.all(color: AppColors.b1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final t in _tabs)
            _Pill(
              tab: t,
              active: t.path == RoutePaths.callsheets
                  ? p == RoutePaths.callsheets ||
                      RegExp(r'^/callsheets/[^/]+/preview$').hasMatch(p)
                  : p.startsWith(t.path),
            ),
        ],
      ),
    );
  }
}

class _CsTab {
  final String label;
  final IconData icon;
  final String path;
  const _CsTab(
      {required this.label, required this.icon, required this.path});
}

class _Pill extends StatelessWidget {
  final _CsTab tab;
  final bool active;
  const _Pill({required this.tab, required this.active});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.go(tab.path),
        borderRadius: AppRadius.md_,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color:
                active ? AppColors.accent.withValues(alpha: 0.18) : Colors.transparent,
            borderRadius: AppRadius.md_,
            border: Border.all(
              color: active ? AppColors.accent.withValues(alpha: 0.3) : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(tab.icon, size: 14,
                  color: active ? AppColors.accent2 : AppColors.t2),
              const SizedBox(width: 6),
              Text(
                tab.label,
                style: AppTextStyles.label.copyWith(
                  color: active ? AppColors.accent2 : AppColors.t2,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CallSheetPageScaffold extends StatelessWidget {
  final Widget child;
  final Widget? trailing;
  const CallSheetPageScaffold({
    super.key,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;
    final hPad = isMobile ? AppSpacing.lg : AppSpacing.xxl;
    return ColoredBox(
      color: AppColors.bg0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(hPad, isMobile ? 14 : 18, hPad, 12),
            child: isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: CallSheetTabBar(),
                      ),
                      if (trailing != null) ...[
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: trailing!,
                        ),
                      ],
                    ],
                  )
                : Row(
                    children: [
                      const CallSheetTabBar(),
                      const Spacer(),
                      if (trailing != null) trailing!,
                    ],
                  ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(hPad, 0, hPad, AppSpacing.xxl),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

// Tiny shared helper to render a time (TimeOfDay -> 'HH:MM AM/PM').
String fmtTime(TimeOfDay t) {
  final period = t.hour >= 12 ? 'PM' : 'AM';
  final hour12 = t.hour == 0 ? 12 : (t.hour > 12 ? t.hour - 12 : t.hour);
  return '${hour12.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')} $period';
}
