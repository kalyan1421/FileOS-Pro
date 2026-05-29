import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/filmos_mark.dart';

class SidebarItem {
  final String path;
  final IconData icon;
  final String label;
  final String? badge;
  final Color? badgeColor;
  final Color? iconColor;
  final bool highlighted;

  const SidebarItem({
    required this.path,
    required this.icon,
    required this.label,
    this.badge,
    this.badgeColor,
    this.iconColor,
    this.highlighted = false,
  });
}

class SidebarSection {
  final String? label;
  final List<SidebarItem> items;
  const SidebarSection({this.label, required this.items});
}

class Sidebar extends StatelessWidget {
  final bool expanded;
  final VoidCallback onToggle;
  final String currentPath;
  final String? projectName;
  final String? projectMeta;

  const Sidebar({
    super.key,
    required this.expanded,
    required this.onToggle,
    required this.currentPath,
    this.projectName,
    this.projectMeta,
  });

  static final _sections = <SidebarSection>[
    SidebarSection(
      label: 'Command',
      items: [
        const SidebarItem(
            path: RoutePaths.dashboard,
            icon: AppIcons.dashboard,
            label: 'Dashboard'),
        SidebarItem(
            path: RoutePaths.budget,
            icon: AppIcons.budget,
            label: 'Budget & Finance',
            badge: '!',
            badgeColor: AppColors.gold),
        const SidebarItem(
            path: RoutePaths.schedule,
            icon: AppIcons.schedule,
            label: 'Schedule'),
        SidebarItem(
            path: RoutePaths.callsheets,
            icon: AppIcons.callsheets,
            label: 'Call Sheets & DPR',
            badge: '3',
            badgeColor: AppColors.red),
        const SidebarItem(
            path: RoutePaths.departments,
            icon: AppIcons.departments,
            label: 'Departments'),
      ],
    ),
    const SidebarSection(
      label: 'Finance',
      items: [
        SidebarItem(
            path: RoutePaths.revenue,
            icon: AppIcons.revenue,
            label: 'Revenue & P&L'),
        SidebarItem(
            path: RoutePaths.talent,
            icon: AppIcons.talent,
            label: 'Talent'),
        SidebarItem(
            path: RoutePaths.distribution,
            icon: AppIcons.distribution,
            label: 'Distribution'),
      ],
    ),
    const SidebarSection(
      label: 'Production',
      items: [
        SidebarItem(
            path: RoutePaths.locations,
            icon: AppIcons.locations,
            label: 'Locations'),
        SidebarItem(
            path: RoutePaths.documents,
            icon: AppIcons.documents,
            label: 'Documents'),
      ],
    ),
    const SidebarSection(
      label: 'Admin',
      items: [
        SidebarItem(
          path: RoutePaths.admin,
          icon: AppIcons.admin,
          label: 'Super Admin',
          highlighted: true,
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bg1,
        border: Border(right: BorderSide(color: AppColors.b1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(expanded: expanded, onToggle: onToggle),
          if (expanded && projectName != null) _ProjectPill(
              name: projectName!, meta: projectMeta ?? ''),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 16, top: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final section in _sections) ...[
                    if (expanded && section.label != null)
                      _SectionLabel(section.label!),
                    for (final item in section.items)
                      _NavTile(
                        item: item,
                        expanded: expanded,
                        active: currentPath.startsWith(item.path),
                      ),
                    if (expanded) const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final bool expanded;
  final VoidCallback onToggle;
  const _Header({required this.expanded, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onToggle,
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.b1)),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: AppRadius.md_,
                color: AppColors.bg3,
                border: Border.all(color: AppColors.b2),
              ),
              child: const FilmOsMark(size: 20),
            ),
            if (expanded) ...[
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('FilmOS Pro',
                        style: AppTextStyles.h3
                            .copyWith(fontSize: 14)),
                    Text('PRODUCTION OS',
                        style: AppTextStyles.labelXs),
                  ],
                ),
              ),
              Icon(Icons.keyboard_double_arrow_left_rounded,
                  size: 16, color: AppColors.t3),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProjectPill extends StatelessWidget {
  final String name;
  final String meta;
  const _ProjectPill({required this.name, required this.meta});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 12, 14, 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.bg3,
        borderRadius: AppRadius.lg_,
        border: Border.all(color: AppColors.b2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(AppIcons.film, size: 14, color: AppColors.gold),
              const SizedBox(width: 6),
              Text(name.toUpperCase(),
                  style: AppTextStyles.label.copyWith(color: AppColors.gold)),
            ],
          ),
          if (meta.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(meta,
                style:
                    AppTextStyles.bodySm.copyWith(color: AppColors.t2)),
          ],
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 0, 4),
      child: Text(label.toUpperCase(), style: AppTextStyles.labelSm),
    );
  }
}

class _NavTile extends StatelessWidget {
  final SidebarItem item;
  final bool expanded;
  final bool active;

  const _NavTile({
    required this.item,
    required this.expanded,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    final accent =
        item.highlighted ? AppColors.red : AppColors.accent;
    final bgColor = active
        ? accent.withValues(alpha: 0.13)
        : (item.highlighted ? accent.withValues(alpha: 0.07) : Colors.transparent);
    final borderColor = active || item.highlighted ? accent : Colors.transparent;
    final iconColor = active || item.highlighted
        ? accent
        : (item.iconColor ?? AppColors.t2);
    final textColor = active || item.highlighted
        ? AppColors.accent2
        : AppColors.t2;

    final tile = AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      margin: const EdgeInsets.only(right: 10, top: 2),
      padding: EdgeInsets.symmetric(
          horizontal: expanded ? 18 : 14, vertical: 9),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(AppRadius.md),
          bottomRight: Radius.circular(AppRadius.md),
        ),
        border: Border(left: BorderSide(color: borderColor, width: 2)),
      ),
      child: Row(
        children: [
          Icon(item.icon, size: 16, color: iconColor),
          if (expanded) ...[
            const SizedBox(width: 10),
            Expanded(
              child: Text(item.label,
                  style: AppTextStyles.labelLg.copyWith(
                    color: textColor,
                    fontWeight: active || item.highlighted
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis),
            ),
            if (item.badge != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color:
                      (item.badgeColor ?? AppColors.red).withValues(alpha: 0.2),
                  borderRadius: AppRadius.pill_,
                ),
                child: Text(item.badge!,
                    style: AppTextStyles.labelXs.copyWith(
                      color: item.badgeColor ?? AppColors.red,
                      fontSize: 9,
                      letterSpacing: 0,
                    )),
              ),
          ],
        ],
      ),
    );

    final tileWithTooltip = expanded
        ? tile
        : Tooltip(message: item.label, child: tile);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.go(item.path),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(AppRadius.md),
          bottomRight: Radius.circular(AppRadius.md),
        ),
        child: tileWithTooltip,
      ),
    );
  }
}
