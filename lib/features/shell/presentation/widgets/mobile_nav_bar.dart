import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';
import 'more_sheet.dart';

class MobileNavTab {
  final String label;
  final IconData icon;
  final IconData? iconActive;
  final String? path;
  final bool isMore;

  const MobileNavTab({
    required this.label,
    required this.icon,
    this.iconActive,
    this.path,
    this.isMore = false,
  });
}

class MobileNavBar extends StatelessWidget {
  final String currentPath;
  const MobileNavBar({super.key, required this.currentPath});

  static const _tabs = <MobileNavTab>[
    MobileNavTab(
        label: 'Today',
        icon: Icons.home_outlined,
        iconActive: Icons.home_rounded,
        path: RoutePaths.dashboard),
    MobileNavTab(
        label: 'Schedule',
        icon: Icons.event_note_outlined,
        iconActive: Icons.event_note_rounded,
        path: RoutePaths.callsheets),
    MobileNavTab(
        label: 'Money',
        icon: Icons.account_balance_wallet_outlined,
        iconActive: AppIcons.budget,
        path: RoutePaths.budget),
    MobileNavTab(
        label: 'DPR',
        icon: Icons.fact_check_outlined,
        iconActive: Icons.fact_check_rounded,
        path: RoutePaths.callsheetsDpr),
    MobileNavTab(
        label: 'More',
        icon: Icons.grid_view_outlined,
        iconActive: Icons.grid_view_rounded,
        isMore: true),
  ];

  bool _isActive(MobileNavTab tab) {
    if (tab.isMore) return false;
    if (tab.path == RoutePaths.dashboard) {
      return currentPath == RoutePaths.dashboard;
    }
    if (tab.path == RoutePaths.callsheets) {
      // Don't light Schedule when on DPR sub-route
      return currentPath == RoutePaths.callsheets ||
          (currentPath.startsWith(RoutePaths.callsheets) &&
              !currentPath.startsWith(RoutePaths.callsheetsDpr));
    }
    if (tab.path == RoutePaths.callsheetsDpr) {
      return currentPath.startsWith(RoutePaths.callsheetsDpr);
    }
    return currentPath.startsWith(tab.path!);
  }

  Future<void> _openMore(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.bg1,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
      ),
      builder: (_) => const MoreSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bg1,
        border: Border(top: BorderSide(color: AppColors.b1, width: 0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 18,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (final t in _tabs)
                Expanded(
                  child: _NavItem(
                    tab: t,
                    active: _isActive(t),
                    onTap: () {
                      if (t.isMore) {
                        _openMore(context);
                      } else if (t.path != null) {
                        context.go(t.path!);
                      }
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final MobileNavTab tab;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.tab,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.gold : AppColors.t3;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.gold.withValues(alpha: 0.06),
        highlightColor: AppColors.gold.withValues(alpha: 0.03),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              // Active indicator — thin line at top
              AnimatedOpacity(
                opacity: active ? 1 : 0,
                duration: const Duration(milliseconds: 180),
                child: Container(
                  height: 2,
                  width: 28,
                  margin: const EdgeInsets.only(top: 1),
                  decoration: BoxDecoration(
                    color: AppColors.gold,
                    borderRadius: AppRadius.pill_,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      active ? (tab.iconActive ?? tab.icon) : tab.icon,
                      color: color,
                      size: 22,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tab.label,
                      style: AppTextStyles.labelXs.copyWith(
                        color: color,
                        fontSize: 10,
                        letterSpacing: 0.3,
                        fontWeight:
                            active ? FontWeight.w700 : FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
