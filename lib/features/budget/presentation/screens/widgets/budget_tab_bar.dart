import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/router/route_names.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_text_styles.dart';

class BudgetTabBar extends StatelessWidget {
  const BudgetTabBar({super.key});

  static const _tabs = <_BudgetTab>[
    _BudgetTab(label: 'Overview', icon: AppIcons.dashboard, path: RoutePaths.budget),
    _BudgetTab(label: 'Purchase Orders', icon: Icons.receipt_rounded, path: RoutePaths.budgetPo),
    _BudgetTab(label: 'Petty Cash', icon: AppIcons.rupee, path: RoutePaths.budgetPettyCash),
    _BudgetTab(label: 'Vendors', icon: Icons.store_rounded, path: RoutePaths.budgetVendors),
  ];

  @override
  Widget build(BuildContext context) {
    final currentPath = GoRouterState.of(context).uri.path;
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
            _TabPill(
              tab: t,
              active: t.path == RoutePaths.budget
                  ? currentPath == RoutePaths.budget
                  : currentPath.startsWith(t.path),
            ),
        ],
      ),
    );
  }
}

class _BudgetTab {
  final String label;
  final IconData icon;
  final String path;
  const _BudgetTab({
    required this.label,
    required this.icon,
    required this.path,
  });
}

class _TabPill extends StatelessWidget {
  final _BudgetTab tab;
  final bool active;
  const _TabPill({required this.tab, required this.active});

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
            color: active ? AppColors.accent.withValues(alpha: 0.18) : Colors.transparent,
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
