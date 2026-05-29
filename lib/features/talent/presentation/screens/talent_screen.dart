import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/f_badge.dart';
import '../../../../core/widgets/f_card.dart';

enum _Tab { cast, crew, attendance }

class _Person {
  final String name;
  final String role;
  final String? agent;
  final String? phone;
  final double dailyRate;
  final int daysCommitted;
  final String type; // 'lead' | 'supporting' | 'crew'
  const _Person({
    required this.name,
    required this.role,
    this.agent,
    this.phone,
    required this.dailyRate,
    required this.daysCommitted,
    required this.type,
  });
}

class _AttendanceRow {
  final String name;
  final String deptOrRole;
  final String checkIn;
  final String? checkOut;
  final bool overtime;
  final bool present;
  const _AttendanceRow({
    required this.name,
    required this.deptOrRole,
    required this.checkIn,
    this.checkOut,
    this.overtime = false,
    this.present = true,
  });
}

class TalentScreen extends StatefulWidget {
  const TalentScreen({super.key});

  @override
  State<TalentScreen> createState() => _TalentScreenState();
}

class _TalentScreenState extends State<TalentScreen> {
  _Tab _tab = _Tab.cast;

  static const _cast = <_Person>[
    _Person(
        name: 'Arjun Verma',
        role: 'Vikram (lead)',
        agent: 'Ravi Talents',
        phone: '+91 98765 12345',
        dailyRate: 1500000,
        daysCommitted: 45,
        type: 'lead'),
    _Person(
        name: 'Priya Shankar',
        role: 'Anjali (lead)',
        agent: 'Self managed',
        phone: '+91 98765 67890',
        dailyRate: 800000,
        daysCommitted: 38,
        type: 'lead'),
    _Person(
        name: 'Raghav Reddy',
        role: 'Villain (supporting)',
        agent: 'Reddy Stars',
        phone: '+91 98765 33333',
        dailyRate: 350000,
        daysCommitted: 22,
        type: 'supporting'),
    _Person(
        name: 'Murthy Sharma',
        role: 'Pandit',
        phone: '+91 98765 11122',
        dailyRate: 25000,
        daysCommitted: 8,
        type: 'supporting'),
    _Person(
        name: 'Lakshmi Devi',
        role: 'Anjali\'s mother',
        phone: '+91 98765 22244',
        dailyRate: 80000,
        daysCommitted: 14,
        type: 'supporting'),
  ];

  static const _crew = <_Person>[
    _Person(
        name: 'Suresh Kumar',
        role: 'Director',
        dailyRate: 500000,
        daysCommitted: 90,
        type: 'crew'),
    _Person(
        name: 'Vikram (DOP)',
        role: 'Director of Photography',
        dailyRate: 250000,
        daysCommitted: 45,
        type: 'crew'),
    _Person(
        name: 'Manisha Reddy',
        role: 'Production designer',
        dailyRate: 150000,
        daysCommitted: 60,
        type: 'crew'),
    _Person(
        name: 'Anand Mohan',
        role: 'Sound recordist',
        dailyRate: 35000,
        daysCommitted: 45,
        type: 'crew'),
    _Person(
        name: 'Kiran Reddy',
        role: '1st Assistant Director',
        dailyRate: 22000,
        daysCommitted: 90,
        type: 'crew'),
    _Person(
        name: 'Sai Karthik',
        role: 'Music director',
        dailyRate: 0,
        daysCommitted: 0,
        type: 'crew'),
  ];

  static const _attendance = <_AttendanceRow>[
    _AttendanceRow(
        name: 'Vikram (DOP)',
        deptOrRole: 'CAM-002',
        checkIn: '05:28 AM',
        checkOut: null),
    _AttendanceRow(
        name: 'Manisha Reddy',
        deptOrRole: 'ART-003',
        checkIn: '03:02 AM',
        checkOut: null),
    _AttendanceRow(
        name: 'Anand Mohan',
        deptOrRole: 'SND-005',
        checkIn: '05:33 AM',
        checkOut: null),
    _AttendanceRow(
        name: 'Priya Shankar',
        deptOrRole: 'Lead cast',
        checkIn: '04:34 AM',
        checkOut: null),
    _AttendanceRow(
        name: 'Arjun Verma',
        deptOrRole: 'Lead cast',
        checkIn: '05:42 AM',
        checkOut: null),
    _AttendanceRow(
        name: 'Ramesh Babu',
        deptOrRole: 'LGT-004',
        checkIn: '05:01 AM',
        checkOut: null,
        overtime: true),
    _AttendanceRow(
        name: 'Raghav Reddy',
        deptOrRole: 'Supporting cast',
        checkIn: '—',
        checkOut: null,
        present: false),
  ];

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.bg0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 12),
            child: Row(
              children: [
                Text('Talent & Crew', style: AppTextStyles.h1),
                const SizedBox(width: 16),
                _Pill(
                  label: 'Cast (${_cast.length})',
                  icon: AppIcons.person,
                  active: _tab == _Tab.cast,
                  onTap: () => setState(() => _tab = _Tab.cast),
                ),
                const SizedBox(width: 6),
                _Pill(
                  label: 'Crew (${_crew.length})',
                  icon: AppIcons.talent,
                  active: _tab == _Tab.crew,
                  onTap: () => setState(() => _tab = _Tab.crew),
                ),
                const SizedBox(width: 6),
                _Pill(
                  label: 'Attendance',
                  icon: AppIcons.qr,
                  active: _tab == _Tab.attendance,
                  onTap: () => setState(() => _tab = _Tab.attendance),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: switch (_tab) {
                _Tab.cast => _PeopleList(people: _cast),
                _Tab.crew => _PeopleList(people: _crew),
                _Tab.attendance =>
                  const _AttendanceList(rows: _attendance),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  const _Pill({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.md_,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: active
                ? AppColors.accent.withOpacity(0.18)
                : AppColors.bg2,
            borderRadius: AppRadius.md_,
            border: Border.all(
                color: active
                    ? AppColors.accent.withOpacity(0.3)
                    : AppColors.b1),
          ),
          child: Row(
            children: [
              Icon(icon,
                  size: 14,
                  color: active ? AppColors.accent2 : AppColors.t2),
              const SizedBox(width: 6),
              Text(label,
                  style: AppTextStyles.label.copyWith(
                      color: active
                          ? AppColors.accent2
                          : AppColors.t2)),
            ],
          ),
        ),
      ),
    );
  }
}

class _PeopleList extends StatelessWidget {
  final List<_Person> people;
  const _PeopleList({required this.people});

  Color _typeColor(String t) => switch (t) {
        'lead' => AppColors.accent,
        'supporting' => AppColors.deptPink,
        'crew' => AppColors.deptCyan,
        _ => AppColors.t3,
      };

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: people.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final p = people[i];
        final totalFee = p.dailyRate * p.daysCommitted;
        return FCard(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: _typeColor(p.type).withOpacity(0.2),
                child: Text(
                  p.name.split(' ').map((s) => s[0]).take(2).join(),
                  style: AppTextStyles.label
                      .copyWith(color: _typeColor(p.type)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(p.name,
                            style:
                                AppTextStyles.h3.copyWith(fontSize: 14)),
                        const SizedBox(width: 8),
                        FBadge(p.type.toUpperCase(),
                            customColor: _typeColor(p.type)),
                      ],
                    ),
                    Text(p.role,
                        style: AppTextStyles.bodySm
                            .copyWith(color: AppColors.t3)),
                    if (p.agent != null || p.phone != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          [p.agent, p.phone]
                              .where((s) => s != null)
                              .join('  ·  '),
                          style: AppTextStyles.bodySm
                              .copyWith(color: AppColors.t4),
                        ),
                      ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (p.dailyRate > 0) ...[
                    Text(
                      '₹${(p.dailyRate / 1000).toStringAsFixed(0)}K/day',
                      style: AppTextStyles.label
                          .copyWith(color: AppColors.gold),
                    ),
                    Text('${p.daysCommitted} days',
                        style: AppTextStyles.bodySm
                            .copyWith(color: AppColors.t3)),
                    if (totalFee > 0)
                      Text(
                        '= ₹${(totalFee / 100000).toStringAsFixed(1)}L',
                        style: AppTextStyles.metricSm.copyWith(fontSize: 13),
                      ),
                  ] else
                    Text('Royalty deal',
                        style: AppTextStyles.label
                            .copyWith(color: AppColors.t3)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AttendanceList extends StatelessWidget {
  final List<_AttendanceRow> rows;
  const _AttendanceList({required this.rows});

  @override
  Widget build(BuildContext context) {
    final present = rows.where((r) => r.present).length;
    final absent = rows.length - present;
    final ot = rows.where((r) => r.overtime).length;

    return Column(
      children: [
        Row(
          children: [
            _Stat(label: 'Present', value: '$present', color: AppColors.green),
            const SizedBox(width: 10),
            _Stat(label: 'Absent', value: '$absent', color: AppColors.red),
            const SizedBox(width: 10),
            _Stat(label: 'OT today', value: '$ot', color: AppColors.amber),
            const SizedBox(width: 10),
            _Stat(label: 'Total expected', value: '${rows.length}', color: AppColors.accent),
          ],
        ),
        const SizedBox(height: 14),
        Expanded(
          child: ListView.separated(
            itemCount: rows.length,
            separatorBuilder: (_, __) => const SizedBox(height: 6),
            itemBuilder: (_, i) {
              final r = rows[i];
              return FCard(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                child: Row(
                  children: [
                    Container(
                      width: 30, height: 30,
                      decoration: BoxDecoration(
                        color: (r.present ? AppColors.green : AppColors.red)
                            .withOpacity(0.15),
                        borderRadius: AppRadius.sm_,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        r.present ? AppIcons.qr : Icons.help_outline_rounded,
                        color: r.present ? AppColors.green : AppColors.red,
                        size: 14,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.name, style: AppTextStyles.label),
                          Text(r.deptOrRole,
                              style: AppTextStyles.bodySm
                                  .copyWith(color: AppColors.t3)),
                        ],
                      ),
                    ),
                    if (!r.present)
                      const FBadge('NO SHOW', variant: BadgeVariant.error)
                    else ...[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(r.checkIn,
                              style: AppTextStyles.label
                                  .copyWith(color: AppColors.green)),
                          Text('Check-in',
                              style: AppTextStyles.labelXs
                                  .copyWith(letterSpacing: 0.4)),
                        ],
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(r.checkOut ?? 'On set',
                              style: AppTextStyles.label.copyWith(
                                  color: r.checkOut == null
                                      ? AppColors.accent2
                                      : AppColors.t2)),
                          Text('Check-out',
                              style: AppTextStyles.labelXs
                                  .copyWith(letterSpacing: 0.4)),
                        ],
                      ),
                      const SizedBox(width: 12),
                      if (r.overtime)
                        const FBadge('OT', variant: BadgeVariant.warning),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _Stat(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                style: AppTextStyles.labelXs.copyWith(letterSpacing: 0.5)),
            const SizedBox(height: 4),
            Text(value, style: AppTextStyles.metric.copyWith(fontSize: 24, color: color)),
          ],
        ),
      ),
    );
  }
}
