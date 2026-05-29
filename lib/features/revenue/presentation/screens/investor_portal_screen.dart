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
import '../../../../core/widgets/f_snackbar.dart';
import '../../domain/revenue_models.dart';
import '../providers/revenue_provider.dart';

class InvestorPortalScreen extends ConsumerStatefulWidget {
  const InvestorPortalScreen({super.key});

  @override
  ConsumerState<InvestorPortalScreen> createState() =>
      _InvestorPortalScreenState();
}

class _InvestorPortalScreenState
    extends ConsumerState<InvestorPortalScreen> {
  String? _selectedInvestorId;

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(revenueProvider);
    return Scaffold(
      backgroundColor: AppColors.bg0,
      body: snapshot.when(
        loading: () => const FLoading(message: 'Loading investor view…'),
        error: (e, st) => FErrorView(message: e.toString()),
        data: (snap) {
          final inv = _selectedInvestorId == null
              ? snap.investors.first
              : snap.investors.firstWhere(
                  (i) => i.id == _selectedInvestorId,
                  orElse: () => snap.investors.first);
          return _Body(
            snap: snap,
            investor: inv,
            allInvestors: snap.investors,
            onSelect: (id) => setState(() => _selectedInvestorId = id),
          );
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final RevenueSnapshot snap;
  final InvestorShare investor;
  final List<InvestorShare> allInvestors;
  final ValueChanged<String> onSelect;

  const _Body({
    required this.snap,
    required this.investor,
    required this.allInvestors,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _TopBar(
            investor: investor,
            allInvestors: allInvestors,
            onSelect: onSelect,
          ),
        ),
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 48),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _HeroCard(investor: investor, snap: snap),
                    const SizedBox(height: 16),
                    _BreakdownCard(snap: snap, investor: investor),
                    const SizedBox(height: 16),
                    _RecentRevenue(snap: snap, investor: investor),
                    const SizedBox(height: 16),
                    _Footer(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  final InvestorShare investor;
  final List<InvestorShare> allInvestors;
  final ValueChanged<String> onSelect;
  const _TopBar({
    required this.investor,
    required this.allInvestors,
    required this.onSelect,
  });

  void _exportPdf(BuildContext context) {
    FSnackbar.show(context,
        message:
            'PDF export — wired in Phase 6 (uses pdf package). Statement is ready in-app.',
        variant: FSnackbarVariant.info);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: AppColors.bg1,
        border: Border(bottom: BorderSide(color: AppColors.b1)),
      ),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              borderRadius: AppRadius.md_,
              gradient: const LinearGradient(
                colors: [AppColors.accent, AppColors.accent2],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Icon(AppIcons.film,
                color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('FilmOS · Investor portal', style: AppTextStyles.h3),
              Text('AMARA · read-only view',
                  style: AppTextStyles.bodySm
                      .copyWith(color: AppColors.t3)),
            ],
          ),
          const Spacer(),
          // Investor selector — for demo we let you view as any investor.
          PopupMenuButton<String>(
            color: AppColors.bg2,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.md_,
              side: const BorderSide(color: AppColors.b2),
            ),
            itemBuilder: (_) => [
              for (final i in allInvestors)
                PopupMenuItem(
                  value: i.id,
                  child: Text('${i.name} · ${i.sharePct.toStringAsFixed(1)}%'),
                ),
            ],
            onSelected: onSelect,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.bg3,
                borderRadius: AppRadius.md_,
                border: Border.all(color: AppColors.b2),
              ),
              child: Row(
                children: [
                  const Icon(Icons.account_circle_rounded,
                      color: AppColors.t2, size: 16),
                  const SizedBox(width: 6),
                  Text(investor.name, style: AppTextStyles.label),
                  const SizedBox(width: 6),
                  const Icon(Icons.keyboard_arrow_down_rounded,
                      color: AppColors.t3, size: 14),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          FButton(
            label: 'Export PDF',
            icon: AppIcons.download,
            variant: FButtonVariant.secondary,
            onTap: () => _exportPdf(context),
          ),
          const SizedBox(width: 8),
          FButton(
            label: 'Back to app',
            icon: Icons.arrow_back_rounded,
            variant: FButtonVariant.ghost,
            onTap: () => context.go(RoutePaths.revenue),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final InvestorShare investor;
  final RevenueSnapshot snap;
  const _HeroCard({required this.investor, required this.snap});

  @override
  Widget build(BuildContext context) {
    final shareOfRevenue =
        snap.totalRevenue * (investor.sharePct / 100);
    final pl = shareOfRevenue - investor.investmentAmount;
    final isProfit = pl >= 0;

    return FCard(
      borderAccentColor: isProfit ? AppColors.green : AppColors.gold,
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.15),
                  borderRadius: AppRadius.md_,
                ),
                child: const Icon(AppIcons.film,
                    color: AppColors.accent, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(investor.name, style: AppTextStyles.h2),
                    Text(
                        '${investor.sharePct.toStringAsFixed(2)}% equity in AMARA',
                        style: AppTextStyles.body
                            .copyWith(color: AppColors.t3)),
                  ],
                ),
              ),
              FBadge(
                isProfit ? 'IN PROFIT' : 'IN PROGRESS',
                variant:
                    isProfit ? BadgeVariant.success : BadgeVariant.warning,
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('YOUR INVESTMENT',
                        style: AppTextStyles.labelXs
                            .copyWith(letterSpacing: 0.6)),
                    const SizedBox(height: 6),
                    Text(Formatters.rupee(investor.investmentAmount),
                        style: AppTextStyles.display
                            .copyWith(fontSize: 28, color: AppColors.gold)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('YOUR REVENUE SHARE',
                        style: AppTextStyles.labelXs
                            .copyWith(letterSpacing: 0.6)),
                    const SizedBox(height: 6),
                    Text(Formatters.rupee(shareOfRevenue),
                        style: AppTextStyles.display
                            .copyWith(fontSize: 28, color: AppColors.accent)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(isProfit ? 'NET P&L' : 'STILL OWED',
                        style: AppTextStyles.labelXs
                            .copyWith(letterSpacing: 0.6)),
                    const SizedBox(height: 6),
                    Text(
                        (isProfit ? '+ ' : '- ') +
                            Formatters.rupee(pl.abs()),
                        style: AppTextStyles.display.copyWith(
                          fontSize: 28,
                          color:
                              isProfit ? AppColors.green : AppColors.red,
                        )),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: AppRadius.pill_,
            child: TweenAnimationBuilder<double>(
              tween: Tween(
                begin: 0,
                end: (shareOfRevenue / investor.investmentAmount).clamp(0, 1.5),
              ),
              duration: const Duration(milliseconds: 1400),
              curve: Curves.easeOutCubic,
              builder: (_, v, __) => Stack(
                children: [
                  Container(height: 10, color: AppColors.bg4),
                  FractionallySizedBox(
                    widthFactor: (v / 1.5).clamp(0.0, 1.0),
                    child: Container(
                      height: 10,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isProfit
                              ? [AppColors.greenDim, AppColors.green]
                              : [AppColors.gold, AppColors.green],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text('₹0',
                  style: AppTextStyles.labelXs
                      .copyWith(color: AppColors.t3)),
              const Spacer(),
              Text('Break-even ${Formatters.rupee(investor.investmentAmount)}',
                  style:
                      AppTextStyles.labelXs.copyWith(color: AppColors.t2)),
              const Spacer(),
              Text('1.5× return',
                  style: AppTextStyles.labelXs
                      .copyWith(color: AppColors.t3)),
            ],
          ),
        ],
      ),
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  final RevenueSnapshot snap;
  final InvestorShare investor;
  const _BreakdownCard({required this.snap, required this.investor});

  @override
  Widget build(BuildContext context) {
    final pct = investor.sharePct / 100;
    return FCard(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Project totals', style: AppTextStyles.h3),
          const SizedBox(height: 4),
          Text('Your ${investor.sharePct.toStringAsFixed(2)}% applied',
              style:
                  AppTextStyles.bodySm.copyWith(color: AppColors.t3)),
          const SizedBox(height: 16),
          _Row(
              label: 'Production cost',
              total: snap.costs.production,
              yours: snap.costs.production * pct,
              color: AppColors.gold),
          _Row(
              label: 'Marketing',
              total: snap.costs.marketing,
              yours: snap.costs.marketing * pct,
              color: AppColors.gold),
          _Row(
              label: 'Distribution',
              total: snap.costs.distribution,
              yours: snap.costs.distribution * pct,
              color: AppColors.gold),
          const Divider(color: AppColors.b1),
          _Row(
              label: 'Total investment',
              total: snap.costs.total,
              yours: snap.costs.total * pct,
              color: AppColors.gold,
              bold: true),
          const SizedBox(height: 14),
          _Row(
              label: 'Pre-sales received',
              total: snap.preSalesReceived,
              yours: snap.preSalesReceived * pct,
              color: AppColors.accent),
          _Row(
              label: 'Box office share',
              total: snap.boxOfficeShare,
              yours: snap.boxOfficeShare * pct,
              color: AppColors.accent),
          const Divider(color: AppColors.b1),
          _Row(
              label: 'Total revenue',
              total: snap.totalRevenue,
              yours: snap.totalRevenue * pct,
              color: AppColors.green,
              bold: true),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final double total;
  final double yours;
  final Color color;
  final bool bold;

  const _Row({
    required this.label,
    required this.total,
    required this.yours,
    required this.color,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(label,
                style: bold
                    ? AppTextStyles.label
                        .copyWith(fontWeight: FontWeight.w700)
                    : AppTextStyles.body),
          ),
          Expanded(
            flex: 3,
            child: Text(Formatters.rupee(total),
                textAlign: TextAlign.right,
                style: bold
                    ? AppTextStyles.metricSm.copyWith(fontSize: 14)
                    : AppTextStyles.body
                        .copyWith(color: AppColors.t2)),
          ),
          Expanded(
            flex: 3,
            child: Text(Formatters.rupee(yours),
                textAlign: TextAlign.right,
                style: AppTextStyles.label.copyWith(color: color)),
          ),
        ],
      ),
    );
  }
}

class _RecentRevenue extends StatelessWidget {
  final RevenueSnapshot snap;
  final InvestorShare investor;
  const _RecentRevenue({required this.snap, required this.investor});

  @override
  Widget build(BuildContext context) {
    final pct = investor.sharePct / 100;
    return FCard(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Recent revenue', style: AppTextStyles.h3),
          const SizedBox(height: 6),
          for (final p in snap.timeline.reversed.take(6)) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 6, height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.green,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(p.label, style: AppTextStyles.body),
                  ),
                  Text(
                    'Cumulative ${Formatters.rupeeCompact(p.cumulativeRevenue * pct)}',
                    style: AppTextStyles.label
                        .copyWith(color: AppColors.green),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.bg2,
        borderRadius: AppRadius.md_,
        border: Border.all(color: AppColors.b1),
      ),
      child: Row(
        children: [
          const Icon(AppIcons.info, color: AppColors.t3, size: 14),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'This statement is generated live from FilmOS. Numbers reflect actual collections to date. Producer for final reconciliation: producer@amaraprod.in',
              style: AppTextStyles.bodySm.copyWith(color: AppColors.t3),
            ),
          ),
        ],
      ),
    );
  }
}
