import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/widgets/f_badge.dart';
import '../../../../../core/widgets/f_button.dart';
import '../../../../../core/widgets/f_card.dart';
import '../../../../../core/widgets/f_code_badge.dart';
import '../../../../../core/widgets/f_empty_state.dart';
import '../../../../../core/widgets/f_section_header.dart';
import '../../../../../core/widgets/f_snackbar.dart';
import '../../../domain/dashboard_models.dart';
import '../../providers/dashboard_provider.dart';

class PendingApprovalsCard extends ConsumerWidget {
  final List<PendingApproval> approvals;
  const PendingApprovalsCard({super.key, required this.approvals});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FCard(
      borderAccentColor: AppColors.amber,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FSectionHeader(
            title: 'Pending approvals',
            subtitle: '${approvals.length} awaiting your action',
            trailing: const FBadge('YOU', variant: BadgeVariant.warning),
          ),
          if (approvals.isEmpty)
            const FEmptyState(
              icon: AppIcons.success,
              title: 'All clear',
              subtitle: 'No purchase orders waiting.',
            )
          else
            for (var i = 0; i < approvals.length; i++) ...[
              _ApprovalTile(approval: approvals[i]),
              if (i < approvals.length - 1)
                const Divider(color: AppColors.b1, height: 1),
            ],
        ],
      ),
    );
  }
}

class _ApprovalTile extends ConsumerWidget {
  final PendingApproval approval;
  const _ApprovalTile({required this.approval});

  Color _urgencyColor() => switch (approval.urgency) {
        'critical' => AppColors.red,
        'urgent' => AppColors.amber,
        _ => AppColors.t3,
      };

  String _ago() {
    final diff = DateTime.now().difference(approval.requestedAt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  Future<void> _approve(BuildContext context, WidgetRef ref) async {
    await ref.read(dashboardProvider.notifier).approve(approval.id);
    if (context.mounted) {
      FSnackbar.show(context,
          message: 'Approved ${approval.poNumber}',
          variant: FSnackbarVariant.success);
    }
  }

  Future<void> _reject(BuildContext context, WidgetRef ref) async {
    await ref.read(dashboardProvider.notifier).reject(approval.id, 'Rejected');
    if (context.mounted) {
      FSnackbar.show(context,
          message: 'Rejected ${approval.poNumber}',
          variant: FSnackbarVariant.warning);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FCodeBadge(approval.deptCode),
              const SizedBox(width: 6),
              Text(approval.poNumber,
                  style: AppTextStyles.label.copyWith(color: AppColors.t3)),
              const Spacer(),
              if (approval.urgency != 'normal')
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: _urgencyColor().withOpacity(0.15),
                    borderRadius: AppRadius.pill_,
                  ),
                  child: Text(approval.urgency.toUpperCase(),
                      style: AppTextStyles.labelXs.copyWith(
                          color: _urgencyColor(),
                          fontSize: 9,
                          letterSpacing: 0.5)),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(approval.vendorName,
                        style: AppTextStyles.h3.copyWith(fontSize: 14)),
                    if (approval.note != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(approval.note!,
                            style: AppTextStyles.bodySm
                                .copyWith(color: AppColors.t3)),
                      ),
                    const SizedBox(height: 4),
                    Text('${approval.requestedBy}  ·  ${_ago()}',
                        style: AppTextStyles.bodySm
                            .copyWith(color: AppColors.t4)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(Formatters.rupee(approval.amount),
                      style: AppTextStyles.metricSm),
                  const SizedBox(height: 4),
                  Text(approval.deptName,
                      style: AppTextStyles.labelXs
                          .copyWith(letterSpacing: 0.4, color: AppColors.t3)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              FButton(
                  label: 'Reject',
                  icon: AppIcons.reject,
                  variant: FButtonVariant.secondary,
                  compact: true,
                  onTap: () => _reject(context, ref)),
              const SizedBox(width: 8),
              FButton(
                  label: 'Approve',
                  icon: AppIcons.approve,
                  compact: true,
                  onTap: () => _approve(context, ref)),
            ],
          ),
        ],
      ),
    );
  }
}
