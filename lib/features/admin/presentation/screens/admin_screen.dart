import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/f_badge.dart';
import '../../../../core/widgets/f_button.dart';
import '../../../../core/widgets/f_card.dart';
import '../../../../core/widgets/f_section_header.dart';

enum _Tab { users, thresholds, notifications, audit }

class _User {
  final String name;
  final String email;
  final String role;
  final String? deptCode;
  final bool active;
  const _User({
    required this.name,
    required this.email,
    required this.role,
    this.deptCode,
    this.active = true,
  });
}

class _AuditEntry {
  final DateTime when;
  final String user;
  final String action;
  final String detail;
  final String severity;
  const _AuditEntry({
    required this.when,
    required this.user,
    required this.action,
    required this.detail,
    required this.severity,
  });
}

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  _Tab _tab = _Tab.users;

  static const _users = <_User>[
    _User(
        name: 'AK (you)',
        email: 'akprojects1431@gmail.com',
        role: 'super_admin'),
    _User(
        name: 'Krishna Producer',
        email: 'producer@amaraprod.in',
        role: 'producer'),
    _User(
        name: 'Ravi (Line Prod)',
        email: 'ravi.lp@amaraprod.in',
        role: 'line_producer'),
    _User(
        name: 'Kiran (1st AD)',
        email: 'kiran.ad@amaraprod.in',
        role: 'first_ad'),
    _User(
        name: 'Vikram (DOP)',
        email: 'vikram@amaraprod.in',
        role: 'hod',
        deptCode: 'CAM-002'),
    _User(
        name: 'Manisha (Art Dir)',
        email: 'manisha@amaraprod.in',
        role: 'hod',
        deptCode: 'ART-003'),
    _User(
        name: 'Anand (Sound)',
        email: 'anand@amaraprod.in',
        role: 'hod',
        deptCode: 'SND-005'),
    _User(
        name: 'Anuradha (Accountant)',
        email: 'accounts@amaraprod.in',
        role: 'accountant'),
    _User(
        name: 'KVN Productions',
        email: 'finance@kvnprod.in',
        role: 'investor',
        active: true),
    _User(
        name: 'Old Vendor User',
        email: 'old@example.com',
        role: 'hod',
        active: false),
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
                Text('Super Admin', style: AppTextStyles.h1),
                const SizedBox(width: 12),
                const FBadge('RESTRICTED', variant: BadgeVariant.error),
                const SizedBox(width: 20),
                _Pill(
                    label: 'Users',
                    icon: AppIcons.talent,
                    active: _tab == _Tab.users,
                    onTap: () => setState(() => _tab = _Tab.users)),
                const SizedBox(width: 6),
                _Pill(
                    label: 'Approval thresholds',
                    icon: AppIcons.budget,
                    active: _tab == _Tab.thresholds,
                    onTap: () => setState(() => _tab = _Tab.thresholds)),
                const SizedBox(width: 6),
                _Pill(
                    label: 'Notifications',
                    icon: AppIcons.alert,
                    active: _tab == _Tab.notifications,
                    onTap: () => setState(() => _tab = _Tab.notifications)),
                const SizedBox(width: 6),
                _Pill(
                    label: 'Audit log',
                    icon: Icons.history_rounded,
                    active: _tab == _Tab.audit,
                    onTap: () => setState(() => _tab = _Tab.audit)),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: switch (_tab) {
                _Tab.users => _UsersTab(users: _users),
                _Tab.thresholds => _ThresholdsTab(),
                _Tab.notifications => _NotificationsTab(),
                _Tab.audit => _AuditTab(),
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
            color: active ? AppColors.accent.withOpacity(0.18) : AppColors.bg2,
            borderRadius: AppRadius.md_,
            border: Border.all(
                color: active
                    ? AppColors.accent.withOpacity(0.3)
                    : AppColors.b1),
          ),
          child: Row(
            children: [
              Icon(icon,
                  size: 13,
                  color: active ? AppColors.accent2 : AppColors.t2),
              const SizedBox(width: 6),
              Text(label,
                  style: AppTextStyles.label.copyWith(
                      color: active ? AppColors.accent2 : AppColors.t2)),
            ],
          ),
        ),
      ),
    );
  }
}

class _UsersTab extends StatelessWidget {
  final List<_User> users;
  const _UsersTab({required this.users});

  Color _roleColor(String role) => switch (role) {
        'super_admin' => AppColors.red,
        'producer' => AppColors.gold,
        'line_producer' => AppColors.deptOrange,
        'first_ad' => AppColors.accent,
        'hod' => AppColors.deptCyan,
        'accountant' => AppColors.deptPurple,
        'investor' => AppColors.deptPink,
        _ => AppColors.t3,
      };

  @override
  Widget build(BuildContext context) {
    final byRole = <String, int>{};
    for (final u in users) {
      byRole[u.role] = (byRole[u.role] ?? 0) + 1;
    }
    return ListView(
      children: [
        Row(
          children: [
            for (final entry in byRole.entries) ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _roleColor(entry.key).withOpacity(0.15),
                  borderRadius: AppRadius.pill_,
                  border: Border.all(
                      color: _roleColor(entry.key).withOpacity(0.3)),
                ),
                child: Text(
                  '${entry.key.replaceAll('_', ' ').toUpperCase()}: ${entry.value}',
                  style: AppTextStyles.labelXs.copyWith(
                      color: _roleColor(entry.key), letterSpacing: 0.4),
                ),
              ),
              const SizedBox(width: 8),
            ],
            const Spacer(),
            FButton(label: 'Invite user', icon: AppIcons.add, onTap: () {}),
          ],
        ),
        const SizedBox(height: 14),
        FCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              Container(
                color: AppColors.bg3,
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 11),
                child: Row(
                  children: const [
                    Expanded(flex: 4, child: _Cell('User')),
                    Expanded(flex: 3, child: _Cell('Email')),
                    Expanded(flex: 2, child: _Cell('Role')),
                    Expanded(flex: 1, child: _Cell('Dept')),
                    Expanded(flex: 1, child: _Cell('Status')),
                    Expanded(flex: 1, child: _Cell('Actions', end: true)),
                  ],
                ),
              ),
              for (var i = 0; i < users.length; i++)
                Container(
                  color: i.isEven
                      ? Colors.transparent
                      : AppColors.bg3.withOpacity(0.25),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 14,
                              backgroundColor:
                                  _roleColor(users[i].role).withOpacity(0.2),
                              child: Text(
                                users[i].name[0].toUpperCase(),
                                style: AppTextStyles.label
                                    .copyWith(color: _roleColor(users[i].role)),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(users[i].name, style: AppTextStyles.label),
                          ],
                        ),
                      ),
                      Expanded(
                          flex: 3,
                          child: Text(users[i].email,
                              style: AppTextStyles.bodySm
                                  .copyWith(color: AppColors.t3))),
                      Expanded(
                        flex: 2,
                        child: FBadge(
                          users[i].role.replaceAll('_', ' ').toUpperCase(),
                          customColor: _roleColor(users[i].role),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Text(users[i].deptCode ?? '—',
                            style: AppTextStyles.bodySm
                                .copyWith(color: AppColors.t3)),
                      ),
                      Expanded(
                        flex: 1,
                        child: FBadge(
                            users[i].active ? 'ACTIVE' : 'DISABLED',
                            variant: users[i].active
                                ? BadgeVariant.success
                                : BadgeVariant.neutral),
                      ),
                      Expanded(
                        flex: 1,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Edit',
                                visualDensity: VisualDensity.compact,
                                onPressed: () {},
                                icon: const Icon(AppIcons.edit,
                                    color: AppColors.t2, size: 14),
                              ),
                              IconButton(
                                tooltip: 'Disable',
                                visualDensity: VisualDensity.compact,
                                onPressed: () {},
                                icon: const Icon(AppIcons.delete,
                                    color: AppColors.red, size: 14),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  final String label;
  final bool end;
  const _Cell(this.label, {this.end = false});
  @override
  Widget build(BuildContext context) {
    return Text(label.toUpperCase(),
        textAlign: end ? TextAlign.right : TextAlign.left,
        style: AppTextStyles.labelXs.copyWith(letterSpacing: 0.5));
  }
}

class _ThresholdsTab extends StatelessWidget {
  static const _thresholds = <(String, double, Color)>[
    ('HOD auto-approve', 10000, AppColors.accent),
    ('Line Producer ceiling', 100000, AppColors.amber),
    ('Producer ceiling', 1000000, AppColors.deptOrange),
    ('Producer + Board > ', 1000000, AppColors.red),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        FCard(
          borderAccentColor: AppColors.accent,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FSectionHeader(
                title: 'Purchase order approval ladder',
                subtitle:
                    'POs are auto-routed up the chain based on amount.',
              ),
              for (var i = 0; i < _thresholds.length; i++) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor:
                            _thresholds[i].$3.withOpacity(0.2),
                        child: Text('${i + 1}',
                            style: AppTextStyles.label.copyWith(
                                color: _thresholds[i].$3)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(_thresholds[i].$1,
                            style: AppTextStyles.label),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.bg3,
                          borderRadius: AppRadius.md_,
                          border: Border.all(color: AppColors.b2),
                        ),
                        child: Row(
                          children: [
                            Text('≤  ${Formatters.rupee(_thresholds[i].$2)}',
                                style: AppTextStyles.metricSm
                                    .copyWith(fontSize: 14)),
                            const SizedBox(width: 6),
                            const Icon(Icons.edit_rounded,
                                color: AppColors.t3, size: 12),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (i < _thresholds.length - 1)
                  const Divider(color: AppColors.b1, height: 1),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        FCard(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FSectionHeader(title: 'Other gates'),
              const _ToggleRow(
                  label: 'Require 2nd approval over ₹50L', value: true),
              const _ToggleRow(
                  label: 'Require Producer call confirmation over ₹10L',
                  value: true),
              const _ToggleRow(
                  label: 'Auto-cancel PO if not paid in 30 days',
                  value: false),
            ],
          ),
        ),
      ],
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String label;
  final bool value;
  const _ToggleRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTextStyles.body)),
          Switch(value: value, onChanged: (_) {}),
        ],
      ),
    );
  }
}

class _NotificationsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        FCard(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: const [
              FSectionHeader(
                  title: 'WhatsApp groups',
                  subtitle:
                      'Per-department group number for call-sheet distribution'),
              _GroupRow(dept: 'CAM-002', name: 'Camera', number: '+91 98765 50001'),
              _GroupRow(dept: 'ART-003', name: 'Art', number: '+91 98765 50002'),
              _GroupRow(dept: 'SND-005', name: 'Sound', number: '+91 98765 50003'),
              _GroupRow(dept: 'COS-006', name: 'Costume', number: '+91 98765 50004'),
              _GroupRow(dept: 'MKP-007', name: 'Makeup', number: '+91 98765 50005'),
              _GroupRow(
                  dept: 'PRD-011',
                  name: 'Production',
                  number: '+91 98765 50006'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FCard(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: const [
              FSectionHeader(title: 'Channels per role'),
              _ChannelRow(
                  role: 'Producer',
                  channels: ['Push', 'Email', 'WhatsApp']),
              _ChannelRow(role: 'Line Producer', channels: ['Push', 'WhatsApp']),
              _ChannelRow(role: '1st AD', channels: ['Push']),
              _ChannelRow(role: 'HOD', channels: ['WhatsApp']),
              _ChannelRow(role: 'Accountant', channels: ['Email']),
              _ChannelRow(role: 'Investor', channels: ['Email']),
            ],
          ),
        ),
      ],
    );
  }
}

class _GroupRow extends StatelessWidget {
  final String dept;
  final String name;
  final String number;
  const _GroupRow(
      {required this.dept, required this.name, required this.number});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.bg3,
              borderRadius: AppRadius.sm_,
              border: Border.all(color: AppColors.b2),
            ),
            child: Text(dept,
                style: AppTextStyles.code),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(name, style: AppTextStyles.label)),
          Text(number,
              style: AppTextStyles.body
                  .copyWith(color: AppColors.deptCyan)),
          const SizedBox(width: 10),
          const Icon(Icons.edit_rounded, color: AppColors.t3, size: 14),
        ],
      ),
    );
  }
}

class _ChannelRow extends StatelessWidget {
  final String role;
  final List<String> channels;
  const _ChannelRow({required this.role, required this.channels});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 140, child: Text(role, style: AppTextStyles.label)),
          for (final ch in channels) ...[
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.15),
                borderRadius: AppRadius.pill_,
                border: Border.all(color: AppColors.accent.withOpacity(0.3)),
              ),
              child: Text(ch.toUpperCase(),
                  style: AppTextStyles.labelXs
                      .copyWith(color: AppColors.accent2, letterSpacing: 0.4)),
            ),
            const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

class _AuditTab extends StatelessWidget {
  late final List<_AuditEntry> _entries = () {
    final now = DateTime.now();
    return [
      _AuditEntry(
          when: now.subtract(const Duration(minutes: 12)),
          user: 'Producer',
          action: 'Approved PO-2026-0142',
          detail: '₹1.85L · SkyLens Drone Rentals',
          severity: 'info'),
      _AuditEntry(
          when: now.subtract(const Duration(minutes: 45)),
          user: 'Vikram (DOP)',
          action: 'Created PO-2026-0142',
          detail: 'CAM-002 · Drone rental Sc 38',
          severity: 'info'),
      _AuditEntry(
          when: now.subtract(const Duration(hours: 2)),
          user: 'Line Producer',
          action: 'Rejected PO-2026-0139',
          detail: '₹2.8L · Costume budget exhausted',
          severity: 'warning'),
      _AuditEntry(
          when: now.subtract(const Duration(hours: 6)),
          user: 'Kiran (1st AD)',
          action: 'Sent call sheet · Day 12',
          detail: 'WhatsApp · 6 dept groups',
          severity: 'info'),
      _AuditEntry(
          when: now.subtract(const Duration(days: 1)),
          user: 'Accountant',
          action: 'Released payment',
          detail: 'PO-2026-0140 · ₹9.5L to Annapurna Studios',
          severity: 'critical'),
      _AuditEntry(
          when: now.subtract(const Duration(days: 1, hours: 4)),
          user: 'AK (you)',
          action: 'Updated approval threshold',
          detail: 'LP ceiling 75K → 100K',
          severity: 'critical'),
      _AuditEntry(
          when: now.subtract(const Duration(days: 2)),
          user: 'Producer',
          action: 'Created project AMARA',
          detail: '45-day shoot · ₹8.5Cr budget',
          severity: 'info'),
    ];
  }();

  Color _severityColor(String s) => switch (s) {
        'critical' => AppColors.red,
        'warning' => AppColors.amber,
        _ => AppColors.t3,
      };

  String _ago(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 60) return '${d.inMinutes}m ago';
    if (d.inHours < 24) return '${d.inHours}h ago';
    return '${d.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        Row(
          children: [
            const FBadge('IMMUTABLE', variant: BadgeVariant.error),
            const SizedBox(width: 10),
            Text(
              'All financial actions are logged with old + new values. Entries cannot be deleted.',
              style: AppTextStyles.bodySm.copyWith(color: AppColors.t3),
            ),
            const Spacer(),
            FButton(
                label: 'Export CSV',
                icon: AppIcons.download,
                variant: FButtonVariant.secondary,
                onTap: () {}),
          ],
        ),
        const SizedBox(height: 14),
        for (final e in _entries) ...[
          FCard(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                Container(
                  width: 6, height: 36,
                  decoration: BoxDecoration(
                    color: _severityColor(e.severity),
                    borderRadius: AppRadius.pill_,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(e.user, style: AppTextStyles.label),
                          const SizedBox(width: 6),
                          Text('·',
                              style: AppTextStyles.label
                                  .copyWith(color: AppColors.t3)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(e.action,
                                style: AppTextStyles.body),
                          ),
                        ],
                      ),
                      Text(e.detail,
                          style: AppTextStyles.bodySm
                              .copyWith(color: AppColors.t3)),
                    ],
                  ),
                ),
                Text(_ago(e.when),
                    style: AppTextStyles.labelXs
                        .copyWith(color: AppColors.t4)),
              ],
            ),
          ),
          const SizedBox(height: 6),
        ],
      ],
    );
  }
}
