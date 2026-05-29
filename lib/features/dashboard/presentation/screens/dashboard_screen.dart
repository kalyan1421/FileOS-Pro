import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/f_error_view.dart';
import '../../../../core/widgets/f_loading.dart';
import '../../domain/dashboard_models.dart';
import '../providers/dashboard_provider.dart';
import 'widgets/alert_feed.dart';
import 'widgets/burn_rate_chart.dart';
import 'widgets/dept_budget_grid.dart';
import 'widgets/metrics_row.dart';
import 'widgets/mobile_home_body.dart';
import 'widgets/pending_approvals_card.dart';
import 'widgets/today_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(dashboardProvider);

    return snapshot.when(
      loading: () => const FLoading(message: 'Loading dashboard…'),
      error: (e, st) => FErrorView(
        title: 'Dashboard unavailable',
        message: e.toString(),
        onRetry: () => ref.read(dashboardProvider.notifier).refresh(),
      ),
      data: (data) => _DashboardBody(data: data),
    );
  }
}

class _DashboardBody extends ConsumerWidget {
  final DashboardSnapshot data;
  const _DashboardBody({required this.data});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isWide = !Responsive.isMobile(context);

    // Mobile gets the editorial-styled home with big serif numbers,
    // rule-lined sections, and horizontal-scroll dept strip.
    if (!isWide) return MobileHomeBody(data: data);

    final approvals = PendingApprovalsCard(approvals: data.pendingApprovals);
    final alerts = AlertFeed(alerts: data.alerts);
    final deptGrid = DeptBudgetGrid(departments: data.departments);
    final today = TodayCard(today: data.today);
    final burn = BurnRateChart(points: data.burnRate);

    return RefreshIndicator(
      onRefresh: () => ref.read(dashboardProvider.notifier).refresh(),
      child: ListView(
        padding: isWide
            ? AppSpacing.pagePadding
            : AppSpacing.pagePaddingMobile,
        children: [
          MetricsRow(metrics: data.metrics),
          const SizedBox(height: 16),
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      today,
                      const SizedBox(height: 16),
                      deptGrid,
                      const SizedBox(height: 16),
                      burn,
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      approvals,
                      const SizedBox(height: 16),
                      alerts,
                    ],
                  ),
                ),
              ],
            )
          else ...[
            today,
            const SizedBox(height: 16),
            approvals,
            const SizedBox(height: 16),
            alerts,
            const SizedBox(height: 16),
            deptGrid,
            const SizedBox(height: 16),
            burn,
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
