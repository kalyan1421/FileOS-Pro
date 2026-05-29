import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../domain/dashboard_models.dart';

class DashboardMockData {
  DashboardMockData._();

  static DashboardSnapshot build() {
    final now = DateTime.now();

    final departments = <DeptBudget>[
      DeptBudget(
          code: 'CAM-002',
          name: 'Camera',
          icon: AppIcons.camera,
          color: AppColors.deptBlue,
          allocated: 12500000,
          spent: 6200000,
          committed: 1800000,
          crewCount: 14),
      DeptBudget(
          code: 'ART-003',
          name: 'Art',
          icon: Icons.brush_rounded,
          color: AppColors.deptOrange,
          allocated: 22000000,
          spent: 19400000,
          committed: 1200000,
          crewCount: 28),
      DeptBudget(
          code: 'LGT-004',
          name: 'Lighting',
          icon: Icons.wb_incandescent_rounded,
          color: AppColors.deptAmber,
          allocated: 8500000,
          spent: 4100000,
          committed: 900000,
          crewCount: 11),
      DeptBudget(
          code: 'SND-005',
          name: 'Sound',
          icon: Icons.headset_mic_rounded,
          color: AppColors.deptCyan,
          allocated: 4200000,
          spent: 1850000,
          committed: 300000,
          crewCount: 6),
      DeptBudget(
          code: 'COS-006',
          name: 'Costume',
          icon: Icons.checkroom_rounded,
          color: AppColors.deptPink,
          allocated: 6800000,
          spent: 6650000,
          committed: 200000,
          crewCount: 9),
      DeptBudget(
          code: 'MKP-007',
          name: 'Makeup',
          icon: Icons.face_retouching_natural_rounded,
          color: AppColors.deptPurple,
          allocated: 3500000,
          spent: 1700000,
          committed: 250000,
          crewCount: 7),
      DeptBudget(
          code: 'VFX-008',
          name: 'VFX',
          icon: Icons.auto_awesome_rounded,
          color: AppColors.deptGreen,
          allocated: 18000000,
          spent: 4200000,
          committed: 6800000,
          crewCount: 5),
      DeptBudget(
          code: 'LOC-009',
          name: 'Locations',
          icon: AppIcons.locations,
          color: AppColors.deptTeal,
          allocated: 5200000,
          spent: 3400000,
          committed: 600000,
          crewCount: 4),
    ];

    final metrics = <DashboardMetric>[
      const DashboardMetric(
        label: 'Shoot Day',
        value: '12 / 45',
        sub: '26.6% complete',
        trend: '+0 today',
        accentColor: AppColors.accent,
      ),
      const DashboardMetric(
        label: 'Budget Spent',
        value: '₹2.4Cr',
        sub: '28.2% of ₹8.5Cr',
        trend: '+₹14L this week',
        accentColor: AppColors.gold,
      ),
      const DashboardMetric(
        label: 'Scenes Done',
        value: '34 / 120',
        sub: '28.3%',
        trend: '+3 yesterday',
        accentColor: AppColors.teal,
      ),
      const DashboardMetric(
        label: 'Break-even',
        value: '₹9.4Cr',
        sub: '78% recovered',
        trend: '+₹4.2Cr pre-sales',
        accentColor: AppColors.green,
      ),
      const DashboardMetric(
        label: 'Active Crew',
        value: '94',
        sub: 'All departments',
        trend: '+6 today',
        accentColor: AppColors.deptPurple,
      ),
      const DashboardMetric(
        label: 'Alerts',
        value: '3',
        sub: '1 critical · 2 monitor',
        trend: '2 unread',
        accentColor: AppColors.red,
      ),
    ];

    final pendingApprovals = <PendingApproval>[
      PendingApproval(
        id: 'po-1',
        poNumber: 'PO-2026-0142',
        vendorName: 'SkyLens Drone Rentals',
        deptCode: 'CAM-002',
        deptName: 'Camera',
        amount: 185000,
        requestedBy: 'Vikram (DOP)',
        requestedAt: now.subtract(const Duration(hours: 2)),
        note: 'Drone for Sc 38 — Vizag beach aerial',
        urgency: 'urgent',
      ),
      PendingApproval(
        id: 'po-2',
        poNumber: 'PO-2026-0143',
        vendorName: 'Ramoji Set Construction',
        deptCode: 'ART-003',
        deptName: 'Art',
        amount: 420000,
        requestedBy: 'Manisha (Art Dir)',
        requestedAt: now.subtract(const Duration(hours: 6)),
        note: 'Temple set dressing materials',
        urgency: 'normal',
      ),
      PendingApproval(
        id: 'po-3',
        poNumber: 'PO-2026-0144',
        vendorName: 'Hyderabad Catering Co.',
        deptCode: 'PRD-001',
        deptName: 'Production',
        amount: 96500,
        requestedBy: 'Ravi (Line Prod)',
        requestedAt: now.subtract(const Duration(hours: 18)),
        note: '15-day on-set catering renewal',
        urgency: 'normal',
      ),
    ];

    final today = TodayShoot(
      dayNumber: 12,
      totalDays: 45,
      locationName: 'Annapurna Studios — Floor 3',
      locationAddress: 'Banjara Hills, Hyderabad',
      generalCall: '05:30 AM',
      firstShot: '07:00 AM',
      sceneNumbers: const ['35', '36', '36A'],
      weather: 'Partly cloudy · 28°C',
      status: 'in_progress',
      crewExpected: 94,
    );

    final alerts = <DashboardAlert>[
      DashboardAlert(
        id: 'a-1',
        level: AlertLevel.critical,
        title: 'Costume budget at 98%',
        description: 'Only ₹1.5L remaining for next 33 days.',
        when: now.subtract(const Duration(hours: 1)),
        actionLabel: 'Review',
        actionRoute: '/budget',
      ),
      DashboardAlert(
        id: 'a-2',
        level: AlertLevel.warning,
        title: 'Forest permit expires in 5 days',
        description: 'Araku location shoot scheduled Day 18.',
        when: now.subtract(const Duration(hours: 8)),
        actionLabel: 'Renew',
        actionRoute: '/locations',
      ),
      DashboardAlert(
        id: 'a-3',
        level: AlertLevel.warning,
        title: '2 scenes behind schedule',
        description: 'Carried from Day 11 → reschedule needed.',
        when: now.subtract(const Duration(hours: 14)),
        actionLabel: 'Open schedule',
        actionRoute: '/schedule',
      ),
      DashboardAlert(
        id: 'a-4',
        level: AlertLevel.info,
        title: 'Netflix advance received',
        description: '₹2.4Cr credited to operating account.',
        when: now.subtract(const Duration(days: 1, hours: 3)),
      ),
    ];

    final burnRate = <BurnRatePoint>[
      const BurnRatePoint(dayNumber: 1, plannedSpend: 1.2, actualSpend: 1.1),
      const BurnRatePoint(dayNumber: 2, plannedSpend: 2.4, actualSpend: 2.6),
      const BurnRatePoint(dayNumber: 3, plannedSpend: 3.6, actualSpend: 3.8),
      const BurnRatePoint(dayNumber: 4, plannedSpend: 4.8, actualSpend: 5.4),
      const BurnRatePoint(dayNumber: 5, plannedSpend: 6.0, actualSpend: 6.8),
      const BurnRatePoint(dayNumber: 6, plannedSpend: 7.2, actualSpend: 8.4),
      const BurnRatePoint(dayNumber: 7, plannedSpend: 8.4, actualSpend: 10.1),
      const BurnRatePoint(dayNumber: 8, plannedSpend: 9.6, actualSpend: 12.0),
      const BurnRatePoint(dayNumber: 9, plannedSpend: 10.8, actualSpend: 14.5),
      const BurnRatePoint(dayNumber: 10, plannedSpend: 12.0, actualSpend: 17.0),
      const BurnRatePoint(dayNumber: 11, plannedSpend: 13.2, actualSpend: 20.4),
      const BurnRatePoint(dayNumber: 12, plannedSpend: 14.4, actualSpend: 24.0),
    ];

    return DashboardSnapshot(
      metrics: metrics,
      pendingApprovals: pendingApprovals,
      departments: departments,
      today: today,
      alerts: alerts,
      burnRate: burnRate,
    );
  }
}
