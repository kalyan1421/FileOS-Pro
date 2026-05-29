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
import '../../../../core/widgets/f_empty_state.dart';
import '../../../../core/widgets/f_error_view.dart';
import '../../../../core/widgets/f_loading.dart';
import '../../../../core/widgets/f_snackbar.dart';
import '../../../../core/widgets/f_text_field.dart';
import '../../domain/revenue_models.dart';
import '../../domain/revenue_repository.dart';
import '../providers/revenue_provider.dart';
import 'widgets/revenue_chrome.dart';

class RevenueDealsScreen extends ConsumerStatefulWidget {
  const RevenueDealsScreen({super.key});

  @override
  ConsumerState<RevenueDealsScreen> createState() => _RevenueDealsScreenState();
}

class _RevenueDealsScreenState extends ConsumerState<RevenueDealsScreen> {
  DealType? _filter;

  Future<void> _addDeal() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.bg2,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (_) => _AddDealSheet(initial: _filter),
    );
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(revenueProvider);
    return RevenuePageScaffold(
      trailing: FButton(
        label: 'Add deal',
        icon: AppIcons.add,
        onTap: _addDeal,
      ),
      child: snapshot.when(
        loading: () => const FLoading(message: 'Loading deals…'),
        error: (e, st) => FErrorView(message: e.toString()),
        data: _build,
      ),
    );
  }

  Widget _build(RevenueSnapshot snap) {
    final deals = _filter == null
        ? snap.deals
        : snap.deals.where((d) => d.type == _filter).toList();

    return RefreshIndicator(
      onRefresh: () => ref.read(revenueProvider.notifier).refresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          _DealTypeTabs(
            current: _filter,
            counts: {
              for (final t in DealType.values)
                t: snap.deals.where((d) => d.type == t).length,
            },
            onChanged: (t) => setState(() => _filter = t),
          ),
          const SizedBox(height: 16),
          if (deals.isEmpty)
            const FEmptyState(
              icon: AppIcons.contract,
              title: 'No deals match',
              subtitle: 'Try a different deal type.',
            )
          else
            for (final d in deals) ...[
              _DealCard(deal: d),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

class _DealTypeTabs extends StatelessWidget {
  final DealType? current;
  final Map<DealType, int> counts;
  final ValueChanged<DealType?> onChanged;

  const _DealTypeTabs({
    required this.current,
    required this.counts,
    required this.onChanged,
  });

  Color _colorFor(DealType t) => switch (t) {
        DealType.ott => AppColors.deptPurple,
        DealType.satellite => AppColors.accent,
        DealType.music => AppColors.deptPink,
        DealType.dubbing => AppColors.deptCyan,
        DealType.brand => AppColors.gold,
        DealType.overseas => AppColors.deptOrange,
      };

  @override
  Widget build(BuildContext context) {
    final total = counts.values.fold(0, (s, v) => s + v);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _Chip(
          label: 'All',
          count: total,
          active: current == null,
          color: AppColors.accent,
          onTap: () => onChanged(null),
        ),
        for (final t in DealType.values)
          _Chip(
            label: t.shortLabel,
            count: counts[t] ?? 0,
            active: current == t,
            color: _colorFor(t),
            onTap: () => onChanged(t),
          ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final int count;
  final bool active;
  final Color color;
  final VoidCallback onTap;
  const _Chip({
    required this.label,
    required this.count,
    required this.active,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.pill_,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: active ? color.withValues(alpha: 0.15) : AppColors.bg2,
            borderRadius: AppRadius.pill_,
            border: Border.all(
              color: active ? color.withValues(alpha: 0.4) : AppColors.b2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label,
                  style: AppTextStyles.label
                      .copyWith(color: active ? color : AppColors.t2)),
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: active ? color.withValues(alpha: 0.2) : AppColors.bg4,
                  borderRadius: AppRadius.pill_,
                ),
                child: Text('$count',
                    style: AppTextStyles.labelXs.copyWith(
                        fontSize: 10,
                        letterSpacing: 0,
                        color: active ? color : AppColors.t3)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DealCard extends ConsumerWidget {
  final RevenueDeal deal;
  const _DealCard({required this.deal});

  Color _typeColor() => switch (deal.type) {
        DealType.ott => AppColors.deptPurple,
        DealType.satellite => AppColors.accent,
        DealType.music => AppColors.deptPink,
        DealType.dubbing => AppColors.deptCyan,
        DealType.brand => AppColors.gold,
        DealType.overseas => AppColors.deptOrange,
      };

  (BadgeVariant, Color) _statusStyle() => switch (deal.status) {
        DealStatus.completed => (BadgeVariant.success, AppColors.green),
        DealStatus.advancePaid => (BadgeVariant.info, AppColors.accent),
        DealStatus.delivered => (BadgeVariant.success, AppColors.green),
        DealStatus.signed => (BadgeVariant.warning, AppColors.amber),
        DealStatus.negotiating => (BadgeVariant.neutral, AppColors.t3),
      };

  Future<void> _markPaid(BuildContext context, WidgetRef ref) async {
    await ref.read(revenueProvider.notifier).markAdvanceReceived(deal.id);
    if (context.mounted) {
      FSnackbar.show(context,
          message: 'Marked ${deal.partyName} advance as received',
          variant: FSnackbarVariant.success);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (variant, _) = _statusStyle();
    final received = deal.received;
    final ratio = deal.dealValue == 0 ? 0.0 : received / deal.dealValue;

    return FCard(
      borderAccentColor: _typeColor(),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38, height: 38,
                decoration: BoxDecoration(
                  color: _typeColor().withValues(alpha: 0.15),
                  borderRadius: AppRadius.md_,
                ),
                child: Icon(_iconFor(deal.type),
                    color: _typeColor(), size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(deal.partyName,
                            style: AppTextStyles.h3.copyWith(fontSize: 15)),
                        const SizedBox(width: 8),
                        FBadge(deal.type.shortLabel.toUpperCase(),
                            customColor: _typeColor()),
                        const SizedBox(width: 6),
                        FBadge(deal.status.label.toUpperCase(),
                            variant: variant),
                      ],
                    ),
                    if (deal.territory != null)
                      Text(deal.territory!,
                          style: AppTextStyles.bodySm
                              .copyWith(color: AppColors.t3)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(Formatters.rupeeCompact(deal.dealValue),
                      style: AppTextStyles.metricSm),
                  Text(
                      '${deal.advancePct.toStringAsFixed(0)}% advance',
                      style: AppTextStyles.bodySm
                          .copyWith(color: AppColors.t3)),
                ],
              ),
            ],
          ),
          if (deal.notes != null) ...[
            const SizedBox(height: 8),
            Text(deal.notes!,
                style: AppTextStyles.body.copyWith(color: AppColors.t2)),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                flex: 5,
                child: ClipRRect(
                  borderRadius: AppRadius.pill_,
                  child: LinearProgressIndicator(
                    value: ratio.clamp(0, 1),
                    minHeight: 6,
                    backgroundColor: AppColors.bg4,
                    valueColor: AlwaysStoppedAnimation(_typeColor()),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Received ${Formatters.rupeeCompact(received)}',
                style: AppTextStyles.label.copyWith(color: _typeColor()),
              ),
            ],
          ),
          if (!deal.advanceReceived &&
              deal.status != DealStatus.negotiating) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: FButton(
                label: 'Mark advance received',
                icon: AppIcons.approve,
                variant: FButtonVariant.ghost,
                compact: true,
                onTap: () => _markPaid(context, ref),
              ),
            ),
          ],
        ],
      ),
    );
  }

  IconData _iconFor(DealType t) => switch (t) {
        DealType.ott => Icons.play_circle_filled_rounded,
        DealType.satellite => Icons.satellite_alt_rounded,
        DealType.music => Icons.music_note_rounded,
        DealType.dubbing => Icons.translate_rounded,
        DealType.brand => Icons.local_offer_rounded,
        DealType.overseas => Icons.public_rounded,
      };
}

class _AddDealSheet extends ConsumerStatefulWidget {
  final DealType? initial;
  const _AddDealSheet({this.initial});

  @override
  ConsumerState<_AddDealSheet> createState() => _AddDealSheetState();
}

class _AddDealSheetState extends ConsumerState<_AddDealSheet> {
  final _formKey = GlobalKey<FormState>();
  final _party = TextEditingController();
  final _value = TextEditingController();
  final _advancePct = TextEditingController(text: '30');
  final _territory = TextEditingController();
  final _notes = TextEditingController();
  late DealType _type;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _type = widget.initial ?? DealType.ott;
  }

  @override
  void dispose() {
    _party.dispose();
    _value.dispose();
    _advancePct.dispose();
    _territory.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    final val = double.parse(_value.text.trim());
    final pct = double.tryParse(_advancePct.text.trim()) ?? 0;
    await ref.read(revenueProvider.notifier).createDeal(
          CreateDealInput(
            type: _type,
            partyName: _party.text.trim(),
            dealValue: val,
            advancePct: pct,
            advanceAmount: val * (pct / 100),
            territory: _territory.text.trim().isEmpty
                ? null
                : _territory.text.trim(),
            notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
            status: DealStatus.signed,
          ),
        );
    if (!mounted) return;
    Navigator.of(context).pop();
    FSnackbar.show(context,
        message: 'Deal added', variant: FSnackbarVariant.success);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 640),
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
        child: SingleChildScrollView(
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
                Text('Add deal', style: AppTextStyles.h2),
                const SizedBox(height: 16),
                Text('Type', style: AppTextStyles.labelSm),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final t in DealType.values)
                      ChoiceChip(
                        label: Text(t.shortLabel),
                        selected: _type == t,
                        onSelected: (_) => setState(() => _type = t),
                        backgroundColor: AppColors.bg3,
                        selectedColor: AppColors.accent.withValues(alpha: 0.2),
                        labelStyle: AppTextStyles.labelXs.copyWith(
                          fontSize: 10,
                          letterSpacing: 0.4,
                          color: _type == t
                              ? AppColors.accent2
                              : AppColors.t2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppRadius.pill_,
                          side: BorderSide(
                            color: _type == t
                                ? AppColors.accent.withValues(alpha: 0.4)
                                : AppColors.b2,
                          ),
                        ),
                        showCheckmark: false,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                FTextField(
                  label: 'Party / buyer',
                  hint: 'e.g. Netflix',
                  controller: _party,
                  validator: (v) {
                    if (v == null || v.trim().length < 2) return 'Required';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: FTextField(
                        label: 'Deal value',
                        prefix: '₹  ',
                        controller: _value,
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
                        label: 'Advance %',
                        controller: _advancePct,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FTextField(
                  label: 'Territory (optional)',
                  hint: 'e.g. AP+TS or USA',
                  controller: _territory,
                ),
                const SizedBox(height: 12),
                FTextField(
                  label: 'Notes',
                  controller: _notes,
                  maxLines: 2,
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
                      label: 'Add deal',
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
      ),
    );
  }
}
