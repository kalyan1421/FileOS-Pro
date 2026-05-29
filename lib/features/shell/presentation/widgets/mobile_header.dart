import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import 'package:go_router/go_router.dart';

class MobileHeader extends ConsumerWidget {
  final String currentPath;
  const MobileHeader({super.key, required this.currentPath});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authNotifierProvider);
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bg0,
        border: Border(bottom: BorderSide(color: AppColors.b1, width: 0.5)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 16, 14),
      child: Row(
        children: [
          // Project pill — editorial style, kicker + name
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('PRODUCTION', style: AppTextStyles.kicker),
                    const SizedBox(width: 6),
                    Container(
                      width: 14,
                      height: 1,
                      color: AppColors.gold.withOpacity(0.5),
                    ),
                    const SizedBox(width: 6),
                    Text('Day 12 / 45',
                        style: AppTextStyles.labelXs.copyWith(
                            color: AppColors.t2, letterSpacing: 1.2)),
                  ],
                ),
                const SizedBox(height: 2),
                Text('AMARA',
                    style: AppTextStyles.editorial.copyWith(fontSize: 24)),
              ],
            ),
          ),
          _CircleButton(
            icon: Icons.notifications_none_rounded,
            badge: '3',
            onTap: () {
              // Future: open notifications sheet
            },
          ),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            offset: const Offset(0, 48),
            color: AppColors.bg2,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.md_,
              side: const BorderSide(color: AppColors.b2),
            ),
            itemBuilder: (_) => [
              PopupMenuItem(
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(auth.displayName ?? 'User',
                        style: AppTextStyles.label),
                    if (auth.role != null)
                      Text(auth.role!.label,
                          style: AppTextStyles.bodySm
                              .copyWith(color: AppColors.t3)),
                    if (auth.demoMode)
                      Text('Demo mode',
                          style: AppTextStyles.labelXs
                              .copyWith(color: AppColors.amber)),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'signout',
                child: Text('Sign out'),
              ),
            ],
            onSelected: (v) async {
              if (v == 'signout') {
                await ref.read(authNotifierProvider.notifier).signOut();
                if (context.mounted) context.go(RoutePaths.login);
              }
            },
            child: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: AppColors.bg2,
                borderRadius: AppRadius.pill_,
                border: Border.all(color: AppColors.b2),
              ),
              alignment: Alignment.center,
              child: Text(
                ((auth.displayName ?? '?').isEmpty
                        ? '?'
                        : auth.displayName![0])
                    .toUpperCase(),
                style: AppTextStyles.label.copyWith(color: AppColors.gold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final String? badge;
  final VoidCallback onTap;
  const _CircleButton({
    required this.icon,
    this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: AppColors.bg2,
                  borderRadius: AppRadius.pill_,
                  border: Border.all(color: AppColors.b2),
                ),
              ),
              Icon(icon, size: 17, color: AppColors.t2),
              if (badge != null)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
