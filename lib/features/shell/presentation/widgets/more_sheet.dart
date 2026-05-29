import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';

class _MoreItem {
  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String path;
  const _MoreItem({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.path,
  });
}

class MoreSheet extends ConsumerWidget {
  const MoreSheet({super.key});

  static final _items = <_MoreItem>[
    _MoreItem(
      label: 'Revenue & P&L',
      subtitle: 'Live break-even, deals, box office',
      icon: AppIcons.revenue,
      color: AppColors.green,
      path: RoutePaths.revenue,
    ),
    _MoreItem(
      label: 'Departments',
      subtitle: '14 active · HOD views',
      icon: AppIcons.departments,
      color: AppColors.accent,
      path: RoutePaths.departments,
    ),
    _MoreItem(
      label: 'Talent & Crew',
      subtitle: 'Cast, crew, attendance',
      icon: AppIcons.talent,
      color: AppColors.deptPink,
      path: RoutePaths.talent,
    ),
    _MoreItem(
      label: 'Locations & Permits',
      subtitle: '6 locations · 3 alerts',
      icon: AppIcons.locations,
      color: AppColors.deptTeal,
      path: RoutePaths.locations,
    ),
    _MoreItem(
      label: 'Distribution',
      subtitle: 'Territory MGs + box office',
      icon: AppIcons.distribution,
      color: AppColors.deptOrange,
      path: RoutePaths.distribution,
    ),
    _MoreItem(
      label: 'Documents',
      subtitle: 'Contracts, permits, scripts',
      icon: AppIcons.documents,
      color: AppColors.deptPurple,
      path: RoutePaths.documents,
    ),
    _MoreItem(
      label: 'Investor portal',
      subtitle: 'Read-only equity view',
      icon: Icons.share_rounded,
      color: AppColors.gold,
      path: RoutePaths.investorDashboard,
    ),
    _MoreItem(
      label: 'Super Admin',
      subtitle: 'Users, thresholds, audit log',
      icon: AppIcons.admin,
      color: AppColors.red,
      path: RoutePaths.admin,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authNotifierProvider);
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.bg1,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.xxl),
            ),
          ),
          child: Column(
            children: [
              // Drag handle
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 14),
                child: Container(
                  width: 44, height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.b3,
                    borderRadius: AppRadius.pill_,
                  ),
                ),
              ),
              // Title row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Everything else',
                              style: AppTextStyles.kicker),
                          const SizedBox(height: 2),
                          Text('Modules',
                              style: AppTextStyles.editorial),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.close_rounded,
                          color: AppColors.t3, size: 22),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Divider(color: AppColors.b1, height: 1),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  children: [
                    for (var i = 0; i < _items.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: _Tile(
                          item: _items[i],
                          index: i,
                        ),
                      ),
                    const SizedBox(height: 18),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 14),
                      child: Row(
                        children: [
                          Container(
                            width: 36, height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.bg3,
                              borderRadius: AppRadius.pill_,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              (auth.displayName?.isNotEmpty == true
                                      ? auth.displayName![0]
                                      : '?')
                                  .toUpperCase(),
                              style: AppTextStyles.label
                                  .copyWith(color: AppColors.gold),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(auth.displayName ?? 'User',
                                    style: AppTextStyles.label),
                                Text(
                                  auth.role?.label ??
                                      (auth.demoMode
                                          ? 'Demo mode'
                                          : 'Signed in'),
                                  style: AppTextStyles.bodySm
                                      .copyWith(color: AppColors.t3),
                                ),
                              ],
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () async {
                              await ref
                                  .read(authNotifierProvider.notifier)
                                  .signOut();
                              if (context.mounted) {
                                Navigator.of(context).pop();
                                context.go(RoutePaths.login);
                              }
                            },
                            icon: const Icon(Icons.logout_rounded, size: 14),
                            label: const Text('Sign out'),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.t3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  final _MoreItem item;
  final int index;
  const _Tile({required this.item, required this.index});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.of(context).pop();
          context.go(item.path);
        },
        borderRadius: AppRadius.lg_,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.bg2,
            borderRadius: AppRadius.lg_,
            border: Border.all(color: AppColors.b1),
          ),
          child: Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: 0.15),
                  borderRadius: AppRadius.md_,
                  border: Border.all(color: item.color.withValues(alpha: 0.25)),
                ),
                child: Icon(item.icon, color: item.color, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.label,
                        style: AppTextStyles.label
                            .copyWith(fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(item.subtitle,
                        style: AppTextStyles.bodySm
                            .copyWith(color: AppColors.t3)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded,
                  color: AppColors.t3, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
