import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/theme_mode_provider.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';

class TopBar extends ConsumerWidget {
  final VoidCallback onMenuTap;
  final String currentPath;

  const TopBar({
    super.key,
    required this.onMenuTap,
    required this.currentPath,
  });

  static const _titles = {
    RoutePaths.dashboard: 'Dashboard',
    RoutePaths.budget: 'Budget & Finance',
    RoutePaths.revenue: 'Revenue & P&L',
    RoutePaths.schedule: 'Schedule',
    RoutePaths.callsheets: 'Call Sheets & DPR',
    RoutePaths.departments: 'Departments',
    RoutePaths.talent: 'Talent',
    RoutePaths.locations: 'Locations',
    RoutePaths.distribution: 'Distribution',
    RoutePaths.documents: 'Documents',
    RoutePaths.admin: 'Super Admin',
  };

  String _title() {
    for (final entry in _titles.entries) {
      if (currentPath.startsWith(entry.key)) return entry.value;
    }
    return 'FilmOS Pro';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authNotifierProvider);
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.bg1,
        border: Border(bottom: BorderSide(color: AppColors.b1)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          IconButton(
            onPressed: onMenuTap,
            icon: Icon(Icons.menu_rounded, color: AppColors.t2, size: 20),
            tooltip: 'Toggle sidebar',
          ),
          const SizedBox(width: 4),
          Text(_title(), style: AppTextStyles.h3.copyWith(fontSize: 15)),
          const SizedBox(width: 20),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _StatusChip(label: 'Day 12/45', color: AppColors.green),
                  const SizedBox(width: 6),
                  _StatusChip(label: '₹2.4Cr / ₹8.5Cr', color: AppColors.copper),
                  const SizedBox(width: 6),
                  _StatusChip(label: '34 / 120 scenes', color: AppColors.accent),
                  const SizedBox(width: 6),
                  _StatusChip(label: '3 alerts', color: AppColors.red),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 180,
            height: 34,
            child: TextField(
              style: AppTextStyles.bodySm,
              decoration: InputDecoration(
                hintText: 'Search…',
                hintStyle: AppTextStyles.bodySm.copyWith(color: AppColors.t3),
                prefixIcon: Icon(AppIcons.search, color: AppColors.t3, size: 16),
                prefixIconConstraints:
                    const BoxConstraints(minWidth: 32, minHeight: 16),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                filled: true,
                fillColor: AppColors.bg3,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: AppRadius.md_,
                  borderSide: BorderSide(color: AppColors.b2),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: AppRadius.md_,
                  borderSide: BorderSide(color: AppColors.b2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: AppRadius.md_,
                  borderSide: BorderSide(color: AppColors.accent, width: 1.5),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          const _ThemeToggle(),
          const SizedBox(width: 8),
          _UserMenu(auth: auth),
        ],
      ),
    );
  }
}

class _ThemeToggle extends ConsumerWidget {
  const _ThemeToggle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final isDark = mode == ThemeMode.dark;
    return IconButton(
      onPressed: () => ref.read(themeModeProvider.notifier).state =
          isDark ? ThemeMode.light : ThemeMode.dark,
      icon: Icon(
        isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
        color: AppColors.t2,
        size: 18,
      ),
      tooltip: isDark ? 'Switch to light' : 'Switch to dark',
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: AppRadius.pill_,
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(label,
          style: AppTextStyles.labelXs.copyWith(
            color: color,
            fontSize: 10,
            letterSpacing: 0.4,
          )),
    );
  }
}

class _UserMenu extends ConsumerWidget {
  final AuthState auth;
  const _UserMenu({required this.auth});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      offset: const Offset(0, 40),
      color: AppColors.bg2,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.md_,
        side: BorderSide(color: AppColors.b2),
      ),
      itemBuilder: (_) => [
        PopupMenuItem(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(auth.displayName ?? 'User', style: AppTextStyles.label),
              if (auth.role != null)
                Text(auth.role!.label,
                    style: AppTextStyles.bodySm.copyWith(color: AppColors.t3)),
              if (auth.demoMode)
                Text('Demo mode',
                    style:
                        AppTextStyles.labelXs.copyWith(color: AppColors.amber)),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(value: 'signout', child: Text('Sign out')),
      ],
      onSelected: (v) async {
        if (v == 'signout') {
          await ref.read(authNotifierProvider.notifier).signOut();
          if (context.mounted) context.go(RoutePaths.login);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.bg3,
          borderRadius: AppRadius.pill_,
          border: Border.all(color: AppColors.b2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 12,
              backgroundColor: AppColors.accent,
              child: Text(
                (auth.displayName?.isNotEmpty == true
                        ? auth.displayName![0]
                        : '?')
                    .toUpperCase(),
                style: AppTextStyles.labelXs.copyWith(
                  color: Colors.white,
                  fontSize: 11,
                  letterSpacing: 0,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.keyboard_arrow_down_rounded,
                size: 14, color: AppColors.t3),
          ],
        ),
      ),
    );
  }
}
