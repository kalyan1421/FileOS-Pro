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
import '../../../../core/widgets/f_code_badge.dart';
import '../../../../core/widgets/f_empty_state.dart';
import '../../../../core/widgets/f_error_view.dart';
import '../../../../core/widgets/f_loading.dart';
import '../../../../core/widgets/f_snackbar.dart';
import '../../domain/budget_models.dart';
import '../providers/budget_provider.dart';
import 'widgets/budget_page_scaffold.dart';
import 'widgets/raise_po_sheet.dart';

enum _PoFilter { all, pending, approved, rejected, paid }

class PurchaseOrderScreen extends ConsumerStatefulWidget {
  const PurchaseOrderScreen({super.key});

  @override
  ConsumerState<PurchaseOrderScreen> createState() =>
      _PurchaseOrderScreenState();
}

class _PurchaseOrderScreenState
    extends ConsumerState<PurchaseOrderScreen> {
  _PoFilter _filter = _PoFilter.all;

  Future<void> _openRaiseSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.bg2,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      isScrollControlled: true,
      builder: (_) => const RaisePoSheet(),
    );
  }

  bool _matches(PurchaseOrder po) => switch (_filter) {
        _PoFilter.all => true,
        _PoFilter.pending => po.status.isPending,
        _PoFilter.approved => po.status == PoStatus.approved ||
            po.status == PoStatus.grnPending ||
            po.status == PoStatus.invoiced,
        _PoFilter.rejected => po.status.isRejected,
        _PoFilter.paid => po.status == PoStatus.paid,
      };

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(budgetProvider);

    return BudgetPageScaffold(
      trailing: FButton(
        label: 'New PO',
        icon: AppIcons.add,
        onTap: _openRaiseSheet,
      ),
      child: snapshot.when(
        loading: () => const FLoading(message: 'Loading purchase orders…'),
        error: (e, st) => FErrorView(
          title: 'Purchase orders unavailable',
          message: e.toString(),
          onRetry: () => ref.read(budgetProvider.notifier).refresh(),
        ),
        data: _build,
      ),
    );
  }

  Widget _build(BudgetSnapshot snap) {
    final pos = snap.purchaseOrders.where(_matches).toList();
    final pending =
        snap.purchaseOrders.where((p) => p.status.isPending).toList();

    return RefreshIndicator(
      onRefresh: () => ref.read(budgetProvider.notifier).refresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          _FilterRow(
            current: _filter,
            counts: {
              _PoFilter.all: snap.purchaseOrders.length,
              _PoFilter.pending: snap.purchaseOrders
                  .where((p) => p.status.isPending)
                  .length,
              _PoFilter.approved: snap.purchaseOrders
                  .where((p) =>
                      p.status == PoStatus.approved ||
                      p.status == PoStatus.grnPending ||
                      p.status == PoStatus.invoiced)
                  .length,
              _PoFilter.rejected: snap.purchaseOrders
                  .where((p) => p.status.isRejected)
                  .length,
              _PoFilter.paid: snap.purchaseOrders
                  .where((p) => p.status == PoStatus.paid)
                  .length,
            },
            onChanged: (f) => setState(() => _filter = f),
          ),
          const SizedBox(height: 16),
          if (pending.isNotEmpty && _filter == _PoFilter.all) ...[
            _PendingApprovalsRow(pending: pending),
            const SizedBox(height: 16),
          ],
          if (pos.isEmpty)
            const FEmptyState(
              icon: AppIcons.receipt,
              title: 'No purchase orders match',
              subtitle: 'Try a different filter.',
            )
          else
            for (final po in pos) ...[
              _PoListItem(po: po),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  final _PoFilter current;
  final Map<_PoFilter, int> counts;
  final ValueChanged<_PoFilter> onChanged;

  const _FilterRow({
    required this.current,
    required this.counts,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final styles = <(_PoFilter, String, Color)>[
      (_PoFilter.all, 'All', AppColors.accent),
      (_PoFilter.pending, 'Pending', AppColors.amber),
      (_PoFilter.approved, 'Approved', AppColors.accent),
      (_PoFilter.paid, 'Paid', AppColors.green),
      (_PoFilter.rejected, 'Rejected', AppColors.red),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final s in styles)
          _Chip(
            label: s.$2,
            count: counts[s.$1] ?? 0,
            active: current == s.$1,
            color: s.$3,
            onTap: () => onChanged(s.$1),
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
            color: active ? color.withOpacity(0.15) : AppColors.bg2,
            borderRadius: AppRadius.pill_,
            border: Border.all(
              color: active ? color.withOpacity(0.4) : AppColors.b2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label,
                  style: AppTextStyles.label.copyWith(
                      color: active ? color : AppColors.t2)),
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: active ? color.withOpacity(0.2) : AppColors.bg4,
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

class _PendingApprovalsRow extends ConsumerWidget {
  final List<PurchaseOrder> pending;
  const _PendingApprovalsRow({required this.pending});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FCard(
      borderAccentColor: AppColors.amber,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(AppIcons.alert, color: AppColors.amber, size: 16),
              const SizedBox(width: 8),
              Text('Awaiting your approval (${pending.length})',
                  style: AppTextStyles.h3.copyWith(fontSize: 14)),
              const Spacer(),
              const FBadge('ACTION REQUIRED', variant: BadgeVariant.warning),
            ],
          ),
          const SizedBox(height: 12),
          for (final po in pending) ...[
            _PendingTile(po: po),
            if (po != pending.last)
              const Divider(color: AppColors.b1, height: 12),
          ],
        ],
      ),
    );
  }
}

class _PendingTile extends ConsumerWidget {
  final PurchaseOrder po;
  const _PendingTile({required this.po});

  Future<void> _approve(BuildContext context, WidgetRef ref) async {
    await ref.read(budgetProvider.notifier).approvePo(po.id);
    if (context.mounted) {
      FSnackbar.show(context,
          message: 'Approved ${po.poNumber}',
          variant: FSnackbarVariant.success);
    }
  }

  Future<void> _reject(BuildContext context, WidgetRef ref) async {
    await ref
        .read(budgetProvider.notifier)
        .rejectPo(po.id, 'Rejected from approvals queue');
    if (context.mounted) {
      FSnackbar.show(context,
          message: 'Rejected ${po.poNumber}',
          variant: FSnackbarVariant.warning);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        FCodeBadge(po.deptCode),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(po.vendorName, style: AppTextStyles.label),
              Text(po.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      AppTextStyles.bodySm.copyWith(color: AppColors.t3)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(Formatters.rupee(po.amount),
            style: AppTextStyles.metricSm.copyWith(fontSize: 14)),
        const SizedBox(width: 12),
        IconButton(
          tooltip: 'Reject',
          icon: const Icon(AppIcons.reject,
              color: AppColors.red, size: 18),
          onPressed: () => _reject(context, ref),
        ),
        IconButton(
          tooltip: 'Approve',
          icon: const Icon(AppIcons.approve,
              color: AppColors.green, size: 18),
          onPressed: () => _approve(context, ref),
        ),
      ],
    );
  }
}

class _PoListItem extends StatelessWidget {
  final PurchaseOrder po;
  const _PoListItem({required this.po});

  (BadgeVariant, Color) _statusStyle() {
    if (po.status.isPending) return (BadgeVariant.warning, AppColors.amber);
    if (po.status == PoStatus.paid) return (BadgeVariant.success, AppColors.green);
    if (po.status == PoStatus.approved) return (BadgeVariant.info, AppColors.accent);
    if (po.status.isRejected) return (BadgeVariant.error, AppColors.red);
    return (BadgeVariant.neutral, AppColors.t3);
  }

  String _ago() {
    final d = DateTime.now().difference(po.requestedAt);
    if (d.inMinutes < 60) return '${d.inMinutes}m ago';
    if (d.inHours < 24) return '${d.inHours}h ago';
    return '${d.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final (variant, _) = _statusStyle();
    return FCard(
      borderAccentColor: variant == BadgeVariant.warning
          ? AppColors.amber
          : variant == BadgeVariant.error
              ? AppColors.red
              : variant == BadgeVariant.success
                  ? AppColors.green
                  : AppColors.accent,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FCodeBadge(po.deptCode),
              const SizedBox(width: 6),
              Text(po.poNumber,
                  style:
                      AppTextStyles.label.copyWith(color: AppColors.t3)),
              const SizedBox(width: 8),
              FBadge(po.status.label.toUpperCase(), variant: variant),
              if (po.urgency != PoUrgency.normal) ...[
                const SizedBox(width: 6),
                FBadge(po.urgency.name.toUpperCase(),
                    variant: po.urgency == PoUrgency.critical
                        ? BadgeVariant.error
                        : BadgeVariant.warning),
              ],
              const Spacer(),
              Text(_ago(),
                  style: AppTextStyles.bodySm.copyWith(color: AppColors.t4)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(po.vendorName, style: AppTextStyles.h3.copyWith(fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(po.description,
                        style: AppTextStyles.body
                            .copyWith(color: AppColors.t2)),
                    if (po.rejectionNote != null) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.redBg,
                          borderRadius: AppRadius.sm_,
                          border: Border.all(
                              color: AppColors.red.withOpacity(0.3)),
                        ),
                        child: Text('✗ ${po.rejectionNote}',
                            style: AppTextStyles.bodySm
                                .copyWith(color: AppColors.red)),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text('Requested by ${po.requestedBy}',
                        style: AppTextStyles.bodySm
                            .copyWith(color: AppColors.t3)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(Formatters.rupee(po.amount),
                      style: AppTextStyles.metricSm),
                  if (po.tdsAmount > 0) ...[
                    const SizedBox(height: 2),
                    Text(
                        'TDS ${Formatters.rupee(po.tdsAmount)}  ·  Net ${Formatters.rupee(po.netAmount)}',
                        style: AppTextStyles.labelXs
                            .copyWith(color: AppColors.t3, letterSpacing: 0)),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
