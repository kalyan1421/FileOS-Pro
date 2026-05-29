import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/f_badge.dart';
import '../../../../core/widgets/f_card.dart';
import '../../../../core/widgets/f_section_header.dart';

enum _Tab { sceneLog, gantt, stripBoard }

class _Scene {
  final String number;
  final String title;
  final String intExt;
  final String dayNight;
  final String location;
  final double pages;
  final String status; // not_scheduled | scheduled | done | partial | reshoot
  final List<String> cast;
  final List<String> requires;
  const _Scene({
    required this.number,
    required this.title,
    required this.intExt,
    required this.dayNight,
    required this.location,
    required this.pages,
    required this.status,
    required this.cast,
    this.requires = const [],
  });
}

class _Phase {
  final String label;
  final IconData icon;
  final Color color;
  final int startDay;
  final int duration;
  final double progress;
  const _Phase({
    required this.label,
    required this.icon,
    required this.color,
    required this.startDay,
    required this.duration,
    required this.progress,
  });
}

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  _Tab _tab = _Tab.sceneLog;

  static const _scenes = <_Scene>[
    _Scene(
        number: '33',
        title: 'Hospital reveal',
        intExt: 'INT',
        dayNight: 'NIGHT',
        location: 'Apollo Hosp. set',
        pages: 6.0,
        status: 'done',
        cast: ['Arjun', 'Priya']),
    _Scene(
        number: '34',
        title: 'Phone call confrontation',
        intExt: 'INT',
        dayNight: 'DAY',
        location: 'Apollo Hosp. set',
        pages: 5.0,
        status: 'partial',
        cast: ['Arjun', 'Villain']),
    _Scene(
        number: '35',
        title: 'Wedding ceremony',
        intExt: 'EXT',
        dayNight: 'DAY',
        location: 'Annapurna F3 temple',
        pages: 8.0,
        status: 'scheduled',
        cast: ['Arjun', 'Priya', 'Pandit'],
        requires: ['Crowd 80+', 'Drone']),
    _Scene(
        number: '36',
        title: 'Villain reveal',
        intExt: 'INT',
        dayNight: 'DAY',
        location: 'Annapurna F3 hall',
        pages: 4.0,
        status: 'scheduled',
        cast: ['Arjun', 'Villain'],
        requires: ['Smoke FX']),
    _Scene(
        number: '37',
        title: 'Song — Roja, beach montage',
        intExt: 'EXT',
        dayNight: 'DAWN',
        location: 'Vizag Beach',
        pages: 3.0,
        status: 'scheduled',
        cast: ['Arjun', 'Priya'],
        requires: ['Crane', 'Drone', 'Wind machine']),
    _Scene(
        number: '38',
        title: 'Stunt — wave rescue',
        intExt: 'EXT',
        dayNight: 'DAY',
        location: 'Vizag Beach',
        pages: 5.0,
        status: 'scheduled',
        cast: ['Arjun', 'Priya', 'Stunt double'],
        requires: ['Stunt coord', 'Safety boat']),
    _Scene(
        number: '39',
        title: 'Aerial chase',
        intExt: 'EXT',
        dayNight: 'DAY',
        location: 'Araku Valley road',
        pages: 7.0,
        status: 'not_scheduled',
        cast: ['Arjun', 'Villain', 'Stunt double'],
        requires: ['Drones × 2', 'Stunt cars', 'Permit pending']),
    _Scene(
        number: '40',
        title: 'Hilltop dialogue',
        intExt: 'EXT',
        dayNight: 'DUSK',
        location: 'Araku viewpoint',
        pages: 3.5,
        status: 'not_scheduled',
        cast: ['Arjun', 'Priya']),
  ];

  static final _phases = <_Phase>[
    _Phase(
        label: 'Pre-production',
        icon: Icons.fact_check_rounded,
        color: AppColors.deptCyan,
        startDay: -45,
        duration: 45,
        progress: 1.0),
    _Phase(
        label: 'Principal photography — Hyderabad',
        icon: AppIcons.camera,
        color: AppColors.accent,
        startDay: 0,
        duration: 28,
        progress: 0.42),
    _Phase(
        label: 'Principal photography — Vizag',
        icon: AppIcons.camera,
        color: AppColors.accent,
        startDay: 28,
        duration: 12,
        progress: 0.0),
    _Phase(
        label: 'Principal photography — Araku',
        icon: AppIcons.camera,
        color: AppColors.accent,
        startDay: 40,
        duration: 5,
        progress: 0.0),
    _Phase(
        label: 'VFX pipeline',
        icon: Icons.auto_awesome_rounded,
        color: AppColors.deptGreen,
        startDay: 14,
        duration: 90,
        progress: 0.05),
    _Phase(
        label: 'Music & score',
        icon: Icons.music_note_rounded,
        color: AppColors.deptPink,
        startDay: 30,
        duration: 45,
        progress: 0.0),
    _Phase(
        label: 'Editing',
        icon: Icons.cut_rounded,
        color: AppColors.deptPurple,
        startDay: 45,
        duration: 30,
        progress: 0.0),
    _Phase(
        label: 'Post-production (Sound + DI)',
        icon: Icons.tune_rounded,
        color: AppColors.deptOrange,
        startDay: 60,
        duration: 30,
        progress: 0.0),
    _Phase(
        label: 'CBFC + theatrical release prep',
        icon: AppIcons.ticket,
        color: AppColors.gold,
        startDay: 90,
        duration: 14,
        progress: 0.0),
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
                _PillTab(
                  label: 'Scene log',
                  icon: Icons.list_alt_rounded,
                  active: _tab == _Tab.sceneLog,
                  onTap: () => setState(() => _tab = _Tab.sceneLog),
                ),
                const SizedBox(width: 8),
                _PillTab(
                  label: 'Gantt',
                  icon: Icons.timeline_rounded,
                  active: _tab == _Tab.gantt,
                  onTap: () => setState(() => _tab = _Tab.gantt),
                ),
                const SizedBox(width: 8),
                _PillTab(
                  label: 'Strip board',
                  icon: Icons.dashboard_rounded,
                  active: _tab == _Tab.stripBoard,
                  onTap: () => setState(() => _tab = _Tab.stripBoard),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xxl, 0, AppSpacing.xxl, AppSpacing.xxl),
              child: switch (_tab) {
                _Tab.sceneLog => const _SceneLog(scenes: _scenes),
                _Tab.gantt => _Gantt(phases: _phases),
                _Tab.stripBoard => const _StripBoardComingSoon(),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PillTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _PillTab({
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: active ? AppColors.accent.withValues(alpha: 0.18) : AppColors.bg2,
            borderRadius: AppRadius.md_,
            border: Border.all(
                color: active
                    ? AppColors.accent.withValues(alpha: 0.3)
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
                      color: active ? AppColors.accent2 : AppColors.t2,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SceneLog extends StatelessWidget {
  final List<_Scene> scenes;
  const _SceneLog({required this.scenes});

  Color _statusColor(String s) => switch (s) {
        'done' => AppColors.green,
        'partial' => AppColors.amber,
        'scheduled' => AppColors.accent,
        'not_scheduled' => AppColors.t3,
        'reshoot' => AppColors.red,
        _ => AppColors.t3,
      };

  String _statusLabel(String s) => switch (s) {
        'done' => 'DONE',
        'partial' => 'PARTIAL',
        'scheduled' => 'SCHEDULED',
        'not_scheduled' => 'NOT SCHED.',
        'reshoot' => 'RESHOOT',
        _ => s,
      };

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.lg_,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.bg2,
          borderRadius: AppRadius.lg_,
          border: Border.all(color: AppColors.b1),
        ),
        child: ListView(
          children: [
            Container(
              color: AppColors.bg3,
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              child: const Row(
                children: [
                  Expanded(flex: 1, child: _Cell('Scene')),
                  Expanded(flex: 4, child: _Cell('Title')),
                  Expanded(flex: 2, child: _Cell('Int/Ext · Day/Night')),
                  Expanded(flex: 3, child: _Cell('Location')),
                  Expanded(flex: 1, child: _Cell('Pages', end: true)),
                  Expanded(flex: 3, child: _Cell('Cast')),
                  Expanded(flex: 2, child: _Cell('Status')),
                ],
              ),
            ),
            for (var i = 0; i < scenes.length; i++)
              Container(
                color: i.isEven
                    ? Colors.transparent
                    : AppColors.bg3.withValues(alpha: 0.25),
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 1,
                      child: Text('Sc ${scenes[i].number}',
                          style: AppTextStyles.metricSm.copyWith(fontSize: 14)),
                    ),
                    Expanded(
                      flex: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(scenes[i].title,
                              style: AppTextStyles.label),
                          if (scenes[i].requires.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Wrap(
                                spacing: 4,
                                runSpacing: 4,
                                children: [
                                  for (final r in scenes[i].requires)
                                    FBadge(r,
                                        customColor: AppColors.deptOrange),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Row(
                        children: [
                          FBadge(scenes[i].intExt,
                              customColor: AppColors.deptTeal),
                          const SizedBox(width: 4),
                          FBadge(scenes[i].dayNight,
                              customColor: AppColors.amber),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Row(
                        children: [
                          Icon(AppIcons.locations,
                              color: AppColors.t3, size: 13),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(scenes[i].location,
                                style: AppTextStyles.body
                                    .copyWith(color: AppColors.t2),
                                overflow: TextOverflow.ellipsis),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                          scenes[i].pages.toStringAsFixed(1),
                          textAlign: TextAlign.right,
                          style: AppTextStyles.metricSm.copyWith(fontSize: 13)),
                    ),
                    Expanded(
                      flex: 3,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: [
                            for (final c in scenes[i].cast)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.bg3,
                                  borderRadius: AppRadius.sm_,
                                  border:
                                      Border.all(color: AppColors.b2),
                                ),
                                child: Text(c,
                                    style: AppTextStyles.labelXs.copyWith(
                                        fontSize: 10,
                                        letterSpacing: 0.2,
                                        color: AppColors.t2)),
                              ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: FBadge(_statusLabel(scenes[i].status),
                          customColor: _statusColor(scenes[i].status)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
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

class _Gantt extends StatelessWidget {
  final List<_Phase> phases;
  const _Gantt({required this.phases});

  @override
  Widget build(BuildContext context) {
    const totalDays = 120;
    const labelW = 240.0;
    const dayWidth = 8.0;

    return FCard(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const FSectionHeader(
            title: 'Production timeline',
            subtitle: 'Day -45 (pre-prod) → Day 104 (release prep)',
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _GanttAxis(
                    labelW: labelW,
                    totalDays: totalDays,
                    dayWidth: dayWidth),
                const SizedBox(height: 8),
                for (final p in phases) ...[
                  _GanttRow(
                    phase: p,
                    labelW: labelW,
                    totalDays: totalDays,
                    dayWidth: dayWidth,
                  ),
                  const SizedBox(height: 6),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GanttAxis extends StatelessWidget {
  final double labelW;
  final int totalDays;
  final double dayWidth;
  const _GanttAxis({
    required this.labelW,
    required this.totalDays,
    required this.dayWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: labelW),
        for (var d = -45; d <= 105; d += 15)
          SizedBox(
            width: 15 * dayWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('D$d',
                    style: AppTextStyles.labelXs
                        .copyWith(color: AppColors.t3)),
                const SizedBox(height: 2),
                Container(width: 1, height: 6, color: AppColors.b2),
              ],
            ),
          ),
      ],
    );
  }
}

class _GanttRow extends StatelessWidget {
  final _Phase phase;
  final double labelW;
  final int totalDays;
  final double dayWidth;

  const _GanttRow({
    required this.phase,
    required this.labelW,
    required this.totalDays,
    required this.dayWidth,
  });

  @override
  Widget build(BuildContext context) {
    final offset = (phase.startDay + 45) * dayWidth;
    final width = phase.duration * dayWidth;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: labelW,
          child: Row(
            children: [
              Container(
                width: 26, height: 26,
                decoration: BoxDecoration(
                  color: phase.color.withValues(alpha: 0.15),
                  borderRadius: AppRadius.sm_,
                ),
                child: Icon(phase.icon, color: phase.color, size: 13),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(phase.label,
                    style: AppTextStyles.label,
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ),
        SizedBox(width: offset, height: 18),
        Container(
          width: width,
          height: 18,
          decoration: BoxDecoration(
            color: phase.color.withValues(alpha: 0.2),
            borderRadius: AppRadius.sm_,
            border: Border.all(color: phase.color.withValues(alpha: 0.4)),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: ClipRRect(
              borderRadius: AppRadius.sm_,
              child: FractionallySizedBox(
                widthFactor: phase.progress.clamp(0, 1),
                heightFactor: 1,
                child: Container(color: phase.color),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text('${(phase.progress * 100).toStringAsFixed(0)}%',
            style: AppTextStyles.labelXs
                .copyWith(color: phase.color, letterSpacing: 0.3)),
      ],
    );
  }
}

class _StripBoardComingSoon extends StatelessWidget {
  const _StripBoardComingSoon();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: FCard(
          borderAccentColor: AppColors.amber,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Strip board', style: AppTextStyles.h2),
              const SizedBox(height: 6),
              Text(
                'Drag-and-drop scheduler with location-colored strips and conflict detection.',
                style: AppTextStyles.body.copyWith(color: AppColors.t3),
              ),
              const SizedBox(height: 14),
              const Row(
                children: [
                  FBadge('FUTURE SCOPE', variant: BadgeVariant.warning),
                  SizedBox(width: 8),
                  FBadge('NEEDS flutter_draggable_gridview',
                      variant: BadgeVariant.neutral),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Phase 6 ships the scene log and Gantt. Strip board lands in a follow-up once we add the drag-and-drop dependency back to pubspec.',
                style: AppTextStyles.bodySm.copyWith(color: AppColors.t2),
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.bg3,
                  borderRadius: AppRadius.sm_,
                  border: Border.all(color: AppColors.b1),
                ),
                child: Row(
                  children: [
                    Icon(Icons.movie_filter_rounded,
                        color: AppColors.deptOrange, size: 14),
                    const SizedBox(width: 8),
                    Text('Tip: use the scene log for now to plan day-by-day.',
                        style: TextStyle(color: AppColors.t2, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Last updated ${Formatters.date(DateTime.now())}',
                style: AppTextStyles.bodySm.copyWith(color: AppColors.t4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
