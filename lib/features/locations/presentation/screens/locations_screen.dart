import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/f_badge.dart';
import '../../../../core/widgets/f_button.dart';
import '../../../../core/widgets/f_card.dart';

enum _PermitStatus { approved, pending, expiring, expired, notApplied }

class _Permit {
  final String type;
  final _PermitStatus status;
  final String? expiresIn;
  const _Permit(this.type, this.status, {this.expiresIn});
}

class _Location {
  final String name;
  final String type; // studio | outdoor | city | international
  final String address;
  final String? hospital;
  final double dailyCost;
  final int scenesScheduled;
  final List<_Permit> permits;
  final List<Color> photoSwatch;

  const _Location({
    required this.name,
    required this.type,
    required this.address,
    this.hospital,
    required this.dailyCost,
    required this.scenesScheduled,
    required this.permits,
    required this.photoSwatch,
  });
}

class LocationsScreen extends StatefulWidget {
  const LocationsScreen({super.key});

  @override
  State<LocationsScreen> createState() => _LocationsScreenState();
}

class _LocationsScreenState extends State<LocationsScreen> {
  String? _typeFilter;

  static final _locations = <_Location>[
    _Location(
      name: 'Annapurna Studios — Floor 3',
      type: 'studio',
      address: 'Road No. 2, Banjara Hills, Hyderabad — 500034',
      hospital: 'Apollo Hospitals · 2.4 km',
      dailyCost: 350000,
      scenesScheduled: 12,
      permits: [
        const _Permit('Studio rental contract', _PermitStatus.approved),
        const _Permit('Fire safety', _PermitStatus.approved),
      ],
      photoSwatch: [AppColors.deptBlue, AppColors.deptCyan, AppColors.accent],
    ),
    _Location(
      name: 'Ramoji Film City — Outdoor Set 4',
      type: 'studio',
      address: 'Anaspur, Hayathnagar, Hyderabad — 501512',
      hospital: 'On-campus medical · 0.5 km',
      dailyCost: 280000,
      scenesScheduled: 18,
      permits: [
        const _Permit('Studio booking', _PermitStatus.approved),
      ],
      photoSwatch: [AppColors.deptOrange, AppColors.gold, AppColors.deptAmber],
    ),
    _Location(
      name: 'Vizag Beach — Yarada',
      type: 'outdoor',
      address: 'Yarada Beach, Visakhapatnam — 530005',
      hospital: 'King George Hospital · 12 km · 0891-2566565',
      dailyCost: 180000,
      scenesScheduled: 8,
      permits: [
        const _Permit('Local police NOC', _PermitStatus.approved, expiresIn: '12 days'),
        const _Permit('Coast guard permission', _PermitStatus.expiring,
            expiresIn: '5 days'),
        const _Permit('Beach authority', _PermitStatus.approved),
      ],
      photoSwatch: [AppColors.deptCyan, AppColors.accent, AppColors.deptTeal],
    ),
    _Location(
      name: 'Araku Valley road',
      type: 'outdoor',
      address: 'Araku Valley, Visakhapatnam district — 531149',
      hospital: 'Araku Govt. Hospital · 3.8 km',
      dailyCost: 120000,
      scenesScheduled: 4,
      permits: [
        const _Permit('Forest department', _PermitStatus.pending, expiresIn: '—'),
        const _Permit('Traffic police', _PermitStatus.notApplied),
        const _Permit('Tribal council', _PermitStatus.notApplied),
      ],
      photoSwatch: [AppColors.deptGreen, AppColors.green, AppColors.deptTeal],
    ),
    _Location(
      name: 'Charminar area',
      type: 'city',
      address: 'Old City, Hyderabad — 500002',
      hospital: 'Osmania General · 1.2 km',
      dailyCost: 60000,
      scenesScheduled: 2,
      permits: [
        const _Permit('GHMC permission', _PermitStatus.expired,
            expiresIn: 'Expired 8 days ago'),
        const _Permit('Archaeological Survey', _PermitStatus.notApplied),
        const _Permit('Traffic police', _PermitStatus.notApplied),
      ],
      photoSwatch: [AppColors.deptPink, AppColors.deptOrange, AppColors.gold],
    ),
    _Location(
      name: 'Taj Krishna Hotel — Mock lobby',
      type: 'city',
      address: 'Banjara Hills, Hyderabad — 500034',
      hospital: 'Apollo Hospitals · 1.8 km',
      dailyCost: 220000,
      scenesScheduled: 3,
      permits: [
        const _Permit('Property agreement', _PermitStatus.approved),
      ],
      photoSwatch: [AppColors.gold, AppColors.deptPurple, AppColors.accent],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = _typeFilter == null
        ? _locations
        : _locations.where((l) => l.type == _typeFilter).toList();

    return ColoredBox(
      color: AppColors.bg0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 12),
            child: Row(
              children: [
                Text('Locations & Permits', style: AppTextStyles.h1),
                const SizedBox(width: 12),
                FBadge('${_locations.length} locations',
                    variant: BadgeVariant.info),
                const SizedBox(width: 16),
                for (final f in <String?>[null, 'studio', 'outdoor', 'city'])
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _Chip(
                      label: f ?? 'All',
                      active: _typeFilter == f,
                      onTap: () => setState(() => _typeFilter = f),
                    ),
                  ),
                const Spacer(),
                FButton(label: 'Add location', icon: AppIcons.add, onTap: () {}),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
              children: [
                LayoutBuilder(
                  builder: (context, c) {
                    final cols = c.maxWidth >= 1200 ? 3 : c.maxWidth >= 760 ? 2 : 1;
                    const gap = 12.0;
                    final tileW = (c.maxWidth - gap * (cols - 1)) / cols;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final l in filtered)
                          SizedBox(width: tileW, child: _LocationCard(loc: l)),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _Chip({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.pill_,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: active ? AppColors.accent.withValues(alpha: 0.15) : AppColors.bg2,
            borderRadius: AppRadius.pill_,
            border: Border.all(
                color: active ? AppColors.accent.withValues(alpha: 0.4) : AppColors.b2),
          ),
          child: Text(label,
              style: AppTextStyles.label.copyWith(
                  color: active ? AppColors.accent2 : AppColors.t2)),
        ),
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  final _Location loc;
  const _LocationCard({required this.loc});

  Color _typeColor() => switch (loc.type) {
        'studio' => AppColors.accent,
        'outdoor' => AppColors.deptGreen,
        'city' => AppColors.deptOrange,
        'international' => AppColors.deptPurple,
        _ => AppColors.t3,
      };

  @override
  Widget build(BuildContext context) {
    return FCard(
      borderAccentColor: _typeColor(),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Photo strip (placeholder swatches)
          Container(
            height: 100,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppRadius.lg - 1),
                topRight: Radius.circular(AppRadius.lg - 1),
              ),
              gradient: LinearGradient(
                colors: loc.photoSwatch.map((c) => c.withValues(alpha: 0.6)).toList(),
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                Center(
                  child: Icon(AppIcons.location,
                      size: 40, color: Colors.white.withValues(alpha: 0.3)),
                ),
                Positioned(
                  left: 10,
                  top: 10,
                  child: FBadge(loc.type.toUpperCase(),
                      customColor: _typeColor()),
                ),
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.bg0.withValues(alpha: 0.6),
                      borderRadius: AppRadius.pill_,
                    ),
                    child: Text(
                      '${Formatters.rupeeCompact(loc.dailyCost)}/day',
                      style: AppTextStyles.labelXs
                          .copyWith(color: AppColors.gold, fontSize: 10),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(loc.name,
                    style: AppTextStyles.h3.copyWith(fontSize: 14)),
                const SizedBox(height: 2),
                Text(loc.address,
                    style: AppTextStyles.bodySm
                        .copyWith(color: AppColors.t3)),
                if (loc.hospital != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.local_hospital_rounded,
                          color: AppColors.red, size: 12),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(loc.hospital!,
                            style: AppTextStyles.bodySm
                                .copyWith(color: AppColors.t2)),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.bg3,
                    borderRadius: AppRadius.sm_,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.movie_filter_rounded,
                          color: AppColors.accent, size: 12),
                      const SizedBox(width: 6),
                      Text('${loc.scenesScheduled} scenes scheduled',
                          style: AppTextStyles.label),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text('PERMITS',
                    style: AppTextStyles.labelXs
                        .copyWith(letterSpacing: 0.6)),
                const SizedBox(height: 6),
                for (final p in loc.permits) _PermitRow(permit: p),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PermitRow extends StatelessWidget {
  final _Permit permit;
  const _PermitRow({required this.permit});

  (BadgeVariant, Color, String) _styleFor() => switch (permit.status) {
        _PermitStatus.approved =>
          (BadgeVariant.success, AppColors.green, 'APPROVED'),
        _PermitStatus.pending =>
          (BadgeVariant.warning, AppColors.amber, 'PENDING'),
        _PermitStatus.expiring =>
          (BadgeVariant.warning, AppColors.amber, 'EXPIRING'),
        _PermitStatus.expired =>
          (BadgeVariant.error, AppColors.red, 'EXPIRED'),
        _PermitStatus.notApplied =>
          (BadgeVariant.neutral, AppColors.t3, 'NOT APPLIED'),
      };

  @override
  Widget build(BuildContext context) {
    final (variant, color, label) = _styleFor();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(permit.type,
                style:
                    AppTextStyles.bodySm.copyWith(color: AppColors.t2)),
          ),
          if (permit.expiresIn != null && permit.expiresIn != '—') ...[
            Text(permit.expiresIn!,
                style: AppTextStyles.labelXs
                    .copyWith(color: color, letterSpacing: 0.3)),
            const SizedBox(width: 8),
          ],
          FBadge(label, variant: variant),
        ],
      ),
    );
  }
}
