import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/f_badge.dart';
import '../../../../core/widgets/f_button.dart';
import '../../../../core/widgets/f_card.dart';
import '../../../../core/widgets/f_error_view.dart';
import '../../../../core/widgets/f_loading.dart';
import '../../../../core/widgets/f_progress_bar.dart';
import '../../../revenue/domain/revenue_models.dart';
import '../../../revenue/presentation/providers/revenue_provider.dart';

class DistributionScreen extends ConsumerWidget {
  const DistributionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(revenueProvider);
    return ColoredBox(
      color: AppColors.bg0,
      child: snapshot.when(
        loading: () => const FLoading(message: 'Loading distributors…'),
        error: (e, st) => FErrorView(message: e.toString()),
        data: (snap) => _Body(territories: snap.territories),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final List<TerritoryDistribution> territories;
  const _Body({required this.territories});

  @override
  Widget build(BuildContext context) {
    final totalMg =
        territories.fold<double>(0, (s, t) => s + t.mgAmount);
    final totalAdv =
        territories.fold<double>(0, (s, t) => s + t.advancePaid);
    final domesticMg = territories
        .where((t) => !t.territory.isOverseas)
        .fold<double>(0, (s, t) => s + t.mgAmount);
    final overseasMg = territories
        .where((t) => t.territory.isOverseas)
        .fold<double>(0, (s, t) => s + t.mgAmount);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Row(
          children: [
            Text('Distribution', style: AppTextStyles.h1),
            const SizedBox(width: 12),
            FBadge('${territories.length} territories',
                variant: BadgeVariant.info),
            const Spacer(),
            FButton(
              label: 'Open Box Office',
              icon: AppIcons.ticket,
              variant: FButtonVariant.secondary,
              onTap: () => context.go(RoutePaths.revenueBoxOffice),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Distributor relationships, contracts, and MG positions. For box office tracking → Revenue.',
          style: AppTextStyles.body.copyWith(color: AppColors.t3),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            _StatTile(
              label: 'Total MG locked',
              value: Formatters.rupeeCompact(totalMg),
              color: AppColors.green,
              sub: '${territories.length} distributors',
            ),
            const SizedBox(width: 12),
            _StatTile(
              label: 'Advances received',
              value: Formatters.rupeeCompact(totalAdv),
              color: AppColors.gold,
              sub:
                  '${(totalAdv / totalMg * 100).toStringAsFixed(0)}% of MG',
            ),
            const SizedBox(width: 12),
            _StatTile(
              label: 'Domestic',
              value: Formatters.rupeeCompact(domesticMg),
              color: AppColors.accent,
              sub: '7 territories',
            ),
            const SizedBox(width: 12),
            _StatTile(
              label: 'Overseas',
              value: Formatters.rupeeCompact(overseasMg),
              color: AppColors.deptOrange,
              sub: '4 territories',
            ),
          ],
        ),
        const SizedBox(height: 18),
        for (final t in territories) ...[
          _DistributorCard(t: t),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final Color color;
  const _StatTile(
      {required this.label,
      required this.value,
      required this.sub,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.bg2,
          borderRadius: AppRadius.lg_,
          border: Border(
            top: BorderSide(color: color, width: 3),
            left: const BorderSide(color: AppColors.b1),
            right: const BorderSide(color: AppColors.b1),
            bottom: const BorderSide(color: AppColors.b1),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label.toUpperCase(),
                style:
                    AppTextStyles.labelXs.copyWith(letterSpacing: 0.6)),
            const SizedBox(height: 4),
            Text(value,
                style:
                    AppTextStyles.metric.copyWith(fontSize: 22, color: color)),
            const SizedBox(height: 2),
            Text(sub,
                style:
                    AppTextStyles.bodySm.copyWith(color: AppColors.t3)),
          ],
        ),
      ),
    );
  }
}

class _DistributorCard extends StatelessWidget {
  final TerritoryDistribution t;
  const _DistributorCard({required this.t});

  @override
  Widget build(BuildContext context) {
    final balanceRatio = t.mgAmount == 0 ? 0.0 : t.advancePaid / t.mgAmount;
    return FCard(
      borderAccentColor:
          t.territory.isOverseas ? AppColors.deptOrange : AppColors.accent,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.territory.flag, style: const TextStyle(fontSize: 26)),
          const SizedBox(width: 14),
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(t.distributorName,
                        style: AppTextStyles.h3.copyWith(fontSize: 14)),
                    const SizedBox(width: 8),
                    FBadge(t.territory.label.toUpperCase(),
                        variant: BadgeVariant.info),
                  ],
                ),
                if (t.contactName != null)
                  Text(
                    [t.contactName, t.contactPhone]
                        .where((s) => s != null)
                        .join('  ·  '),
                    style: AppTextStyles.bodySm
                        .copyWith(color: AppColors.t3),
                  ),
                const SizedBox(height: 6),
                Text(
                  'Exhibitor share: ${t.exhibitorSharePct.toStringAsFixed(0)}%  ·  Producer share kicks in after.',
                  style: AppTextStyles.bodySm
                      .copyWith(color: AppColors.t4),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('MG TIMELINE',
                    style: AppTextStyles.labelXs
                        .copyWith(letterSpacing: 0.6)),
                const SizedBox(height: 4),
                FProgressBar(value: balanceRatio, showLabel: false),
                const SizedBox(height: 4),
                Text(
                  '${Formatters.rupeeCompact(t.advancePaid)} of ${Formatters.rupeeCompact(t.mgAmount)} paid',
                  style: AppTextStyles.bodySm
                      .copyWith(color: AppColors.t3),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(Formatters.rupeeCompact(t.balanceDue),
                  style: AppTextStyles.metricSm),
              const SizedBox(height: 2),
              Text('BALANCE ON DELIVERY',
                  style:
                      AppTextStyles.labelXs.copyWith(letterSpacing: 0.4)),
            ],
          ),
        ],
      ),
    );
  }
}
