import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
import '../../../../core/widgets/f_section_header.dart';
import '../../../../core/widgets/f_snackbar.dart';
import '../../../../core/widgets/f_text_field.dart';
import '../../domain/revenue_models.dart';
import '../../domain/revenue_repository.dart';
import '../providers/revenue_provider.dart';
import 'widgets/revenue_chrome.dart';

class BoxOfficeScreen extends ConsumerWidget {
  const BoxOfficeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(revenueProvider);
    return RevenuePageScaffold(
      child: snapshot.when(
        loading: () => const FLoading(message: 'Loading box office…'),
        error: (e, st) => FErrorView(message: e.toString()),
        data: (snap) => _Body(snap: snap),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  final RevenueSnapshot snap;
  const _Body({required this.snap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final domestic =
        snap.territories.where((t) => !t.territory.isOverseas).toList();
    final overseas =
        snap.territories.where((t) => t.territory.isOverseas).toList();

    return RefreshIndicator(
      onRefresh: () => ref.read(revenueProvider.notifier).refresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          _TopSummary(snap: snap),
          const SizedBox(height: 16),
          if (domestic.isNotEmpty) ...[
            const FSectionHeader(title: 'Domestic territories'),
            _TerritoryGrid(items: domestic),
            const SizedBox(height: 18),
          ],
          if (overseas.isNotEmpty) ...[
            const FSectionHeader(title: 'Overseas territories'),
            _TerritoryGrid(items: overseas),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _TopSummary extends StatelessWidget {
  final RevenueSnapshot snap;
  const _TopSummary({required this.snap});

  @override
  Widget build(BuildContext context) {
    final totalMg =
        snap.territories.fold<double>(0, (s, t) => s + t.mgAmount);
    final totalAdv =
        snap.territories.fold<double>(0, (s, t) => s + t.advancePaid);
    final totalBO =
        snap.territories.fold<double>(0, (s, t) => s + t.totalGross);
    final totalShare = snap.boxOfficeShare;

    final stats = <Widget>[
      _BigStat(
          label: 'MG committed',
          value: Formatters.rupeeCompact(totalMg),
          color: AppColors.green,
          sub: '${snap.territories.length} territories'),
      _BigStat(
          label: 'Advance received',
          value: Formatters.rupeeCompact(totalAdv),
          color: AppColors.gold,
          sub: '${(totalAdv / totalMg * 100).toStringAsFixed(0)}% of MG'),
      _BigStat(
          label: 'BO collected',
          value: Formatters.rupeeCompact(totalBO),
          color: AppColors.accent,
          sub: totalBO == 0 ? 'Not released yet' : 'Cumulative gross'),
      _BigStat(
          label: 'Producer share',
          value: Formatters.rupeeCompact(totalShare),
          color: AppColors.deptPurple,
          sub: 'Net of exhibitor cut'),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 900 ? 4 : c.maxWidth >= 500 ? 2 : 1;
        const gap = 10.0;
        final tileW = (c.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final s in stats) SizedBox(width: tileW, child: s),
          ],
        );
      },
    );
  }
}

class _BigStat extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final Color color;
  const _BigStat(
      {required this.label,
      required this.value,
      required this.sub,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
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
              style: AppTextStyles.labelXs.copyWith(letterSpacing: 0.6)),
          const SizedBox(height: 4),
          Text(value,
              style: AppTextStyles.metric
                  .copyWith(color: color, fontSize: 22)),
          const SizedBox(height: 4),
          Text(sub,
              style: AppTextStyles.bodySm.copyWith(color: AppColors.t3)),
        ],
      ),
    );
  }
}

class _TerritoryGrid extends StatelessWidget {
  final List<TerritoryDistribution> items;
  const _TerritoryGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 1200 ? 3 : c.maxWidth >= 760 ? 2 : 1;
        const gap = 12.0;
        final tileW = (c.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final t in items)
              SizedBox(width: tileW, child: _TerritoryCard(territory: t)),
          ],
        );
      },
    );
  }
}

class _TerritoryCard extends ConsumerWidget {
  final TerritoryDistribution territory;
  const _TerritoryCard({required this.territory});

  Future<void> _addWeek(BuildContext context, WidgetRef ref) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.bg2,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (_) => _AddWeekSheet(territory: territory),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shareRatio = territory.mgAmount == 0
        ? 0.0
        : territory.totalProducerShare / territory.mgAmount;
    final overage = territory.overage;

    return FCard(
      borderAccentColor: territory.territory.isOverseas
          ? AppColors.deptOrange
          : AppColors.accent,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(territory.territory.flag,
                  style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(territory.territory.label,
                        style: AppTextStyles.h3.copyWith(fontSize: 14)),
                    Text(territory.distributorName,
                        style: AppTextStyles.bodySm
                            .copyWith(color: AppColors.t3)),
                  ],
                ),
              ),
              if (overage > 0)
                FBadge(
                  'OVERAGE +${Formatters.rupeeCompact(overage)}',
                  variant: BadgeVariant.success,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _Mini(
                label: 'MG',
                value: Formatters.rupeeCompact(territory.mgAmount),
                color: AppColors.green,
              ),
              const SizedBox(width: 8),
              _Mini(
                label: 'Advance',
                value: Formatters.rupeeCompact(territory.advancePaid),
                color: AppColors.gold,
              ),
              const SizedBox(width: 8),
              _Mini(
                label: 'Balance',
                value: Formatters.rupeeCompact(territory.balanceDue),
                color: AppColors.t2,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'PRODUCER SHARE PROGRESS',
            style:
                AppTextStyles.labelXs.copyWith(letterSpacing: 0.6),
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: AppRadius.pill_,
            child: LinearProgressIndicator(
              value: shareRatio.clamp(0, 1),
              minHeight: 6,
              backgroundColor: AppColors.bg4,
              valueColor: AlwaysStoppedAnimation(
                  shareRatio >= 1 ? AppColors.green : AppColors.accent),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${Formatters.rupeeCompact(territory.totalProducerShare)} of ${Formatters.rupeeCompact(territory.mgAmount)}',
            style: AppTextStyles.bodySm.copyWith(color: AppColors.t3),
          ),
          const SizedBox(height: 12),
          if (territory.weeks.isEmpty)
            Text('No box office input yet',
                style:
                    AppTextStyles.bodySm.copyWith(color: AppColors.t3))
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('${territory.weeks.length} weeks logged',
                    style: AppTextStyles.label),
                for (final w in territory.weeks.take(3))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 50,
                          child: Text('Wk ${w.weekNumber}',
                              style: AppTextStyles.bodySm
                                  .copyWith(color: AppColors.t3)),
                        ),
                        Expanded(
                          child: Text(
                              'Gross ${Formatters.rupeeCompact(w.gross)}',
                              style: AppTextStyles.bodySm
                                  .copyWith(color: AppColors.t2)),
                        ),
                        Text(Formatters.rupeeCompact(w.producerShare),
                            style: AppTextStyles.label),
                      ],
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: FButton(
              label: 'Log week',
              icon: AppIcons.add,
              variant: FButtonVariant.ghost,
              compact: true,
              onTap: () => _addWeek(context, ref),
            ),
          ),
        ],
      ),
    );
  }
}

class _Mini extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _Mini(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.bg3,
          borderRadius: AppRadius.sm_,
          border: Border.all(color: AppColors.b1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label.toUpperCase(),
                style: AppTextStyles.labelXs
                    .copyWith(letterSpacing: 0.5, fontSize: 9)),
            const SizedBox(height: 2),
            Text(value,
                style: AppTextStyles.metricSm
                    .copyWith(color: color, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _AddWeekSheet extends ConsumerStatefulWidget {
  final TerritoryDistribution territory;
  const _AddWeekSheet({required this.territory});

  @override
  ConsumerState<_AddWeekSheet> createState() => _AddWeekSheetState();
}

class _AddWeekSheetState extends ConsumerState<_AddWeekSheet> {
  final _formKey = GlobalKey<FormState>();
  final _grossCtrl = TextEditingController();
  late final TextEditingController _weekCtrl;
  late final TextEditingController _shareCtrl;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _weekCtrl =
        TextEditingController(text: '${widget.territory.weeks.length + 1}');
    _shareCtrl = TextEditingController(
        text: widget.territory.exhibitorSharePct.toString());
  }

  @override
  void dispose() {
    _grossCtrl.dispose();
    _weekCtrl.dispose();
    _shareCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    await ref.read(revenueProvider.notifier).recordBoWeek(
          CreateBoxOfficeWeekInput(
            territory: widget.territory.territory,
            weekNumber: int.parse(_weekCtrl.text.trim()),
            collectionDate: DateTime.now(),
            gross: double.parse(_grossCtrl.text.trim()),
            exhibitorSharePct: double.parse(_shareCtrl.text.trim()),
          ),
        );
    if (!mounted) return;
    Navigator.of(context).pop();
    FSnackbar.show(context,
        message: 'Week logged for ${widget.territory.territory.label}',
        variant: FSnackbarVariant.success);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 38, height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.b3,
                    borderRadius: AppRadius.pill_,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Log BO week — ${widget.territory.territory.label}',
                  style: AppTextStyles.h2),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: FTextField(
                      label: 'Week',
                      controller: _weekCtrl,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: FTextField(
                      label: 'Gross collection',
                      prefix: '₹  ',
                      controller: _grossCtrl,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if ((double.tryParse(v?.trim() ?? '') ?? 0) <= 0) {
                          return 'Invalid';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: FTextField(
                      label: 'Exhibitor share %',
                      controller: _shareCtrl,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  FButton(
                    label: 'Cancel',
                    variant: FButtonVariant.secondary,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 10),
                  FButton(
                    label: 'Log week',
                    icon: AppIcons.success,
                    loading: _submitting,
                    onTap: _submit,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
