import 'package:flutter/widgets.dart';

class DashboardMetric {
  final String label;
  final String value;
  final String? sub;
  final String? trend;
  final Color accentColor;

  const DashboardMetric({
    required this.label,
    required this.value,
    required this.accentColor,
    this.sub,
    this.trend,
  });
}

class PendingApproval {
  final String id;
  final String poNumber;
  final String vendorName;
  final String deptCode;
  final String deptName;
  final double amount;
  final String requestedBy;
  final DateTime requestedAt;
  final String? note;
  final String urgency; // 'normal' | 'urgent' | 'critical'

  const PendingApproval({
    required this.id,
    required this.poNumber,
    required this.vendorName,
    required this.deptCode,
    required this.deptName,
    required this.amount,
    required this.requestedBy,
    required this.requestedAt,
    this.note,
    this.urgency = 'normal',
  });
}

class DeptBudget {
  final String code;
  final String name;
  final IconData icon;
  final Color color;
  final double allocated;
  final double spent;
  final double committed;
  final int crewCount;

  const DeptBudget({
    required this.code,
    required this.name,
    required this.icon,
    required this.color,
    required this.allocated,
    required this.spent,
    required this.committed,
    required this.crewCount,
  });

  double get balance => allocated - spent - committed;
  double get spentRatio => allocated == 0 ? 0 : spent / allocated;
  double get committedRatio => allocated == 0 ? 0 : (spent + committed) / allocated;

  String get status {
    final r = committedRatio;
    if (r >= 0.9) return 'critical';
    if (r >= 0.75) return 'monitor';
    return 'on_track';
  }
}

class TodayShoot {
  final int dayNumber;
  final int totalDays;
  final String locationName;
  final String? locationAddress;
  final String generalCall;
  final String? firstShot;
  final List<String> sceneNumbers;
  final String? weather;
  final String status; // 'scheduled' | 'in_progress' | 'wrapped'
  final int crewExpected;

  const TodayShoot({
    required this.dayNumber,
    required this.totalDays,
    required this.locationName,
    this.locationAddress,
    required this.generalCall,
    this.firstShot,
    required this.sceneNumbers,
    this.weather,
    required this.status,
    required this.crewExpected,
  });
}

enum AlertLevel { critical, warning, info, success }

class DashboardAlert {
  final String id;
  final AlertLevel level;
  final String title;
  final String description;
  final DateTime when;
  final String? actionLabel;
  final String? actionRoute;

  const DashboardAlert({
    required this.id,
    required this.level,
    required this.title,
    required this.description,
    required this.when,
    this.actionLabel,
    this.actionRoute,
  });
}

class BurnRatePoint {
  final int dayNumber;
  final double plannedSpend;
  final double actualSpend;

  const BurnRatePoint({
    required this.dayNumber,
    required this.plannedSpend,
    required this.actualSpend,
  });
}

class DashboardSnapshot {
  final List<DashboardMetric> metrics;
  final List<PendingApproval> pendingApprovals;
  final List<DeptBudget> departments;
  final TodayShoot today;
  final List<DashboardAlert> alerts;
  final List<BurnRatePoint> burnRate;

  const DashboardSnapshot({
    required this.metrics,
    required this.pendingApprovals,
    required this.departments,
    required this.today,
    required this.alerts,
    required this.burnRate,
  });
}
