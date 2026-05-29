import 'dart:ui' show PointMode;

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
import '../../../../core/widgets/f_section_header.dart';
import '../../../../core/widgets/f_snackbar.dart';
import '../../domain/callsheet_models.dart';
import '../providers/callsheet_provider.dart';
import 'widgets/callsheet_chrome.dart';

class DprScreen extends ConsumerStatefulWidget {
  const DprScreen({super.key});

  @override
  ConsumerState<DprScreen> createState() => _DprScreenState();
}

class _DprScreenState extends ConsumerState<DprScreen> {
  Dpr? _draft;
  bool _saving = false;
  final List<List<Offset>> _strokes = [];

  Future<void> _start(String callSheetId) async {
    final d = await ref.read(callSheetProvider.notifier).startDpr(callSheetId);
    setState(() => _draft = d);
  }

  Future<void> _save() async {
    if (_draft == null) return;
    setState(() => _saving = true);
    await ref.read(callSheetProvider.notifier).saveDpr(_draft!);
    if (!mounted) return;
    setState(() => _saving = false);
    FSnackbar.show(context,
        message: 'DPR saved', variant: FSnackbarVariant.success);
  }

  Future<void> _signAndSend() async {
    if (_draft == null) return;
    if (_strokes.isEmpty) {
      FSnackbar.show(context,
          message: 'Sign in the box first',
          variant: FSnackbarVariant.warning);
      return;
    }
    setState(() => _saving = true);
    await ref.read(callSheetProvider.notifier).saveDpr(_draft!);
    await ref
        .read(callSheetProvider.notifier)
        .signDpr(_draft!.id, 'Kiran (1st AD)');
    if (!mounted) return;
    setState(() => _saving = false);
    FSnackbar.show(context,
        message: 'DPR signed + sent to producer & investors',
        variant: FSnackbarVariant.success);
  }

  void _update(Dpr next) => setState(() => _draft = next);

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(callSheetProvider);

    return CallSheetPageScaffold(
      trailing: _draft == null
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FButton(
                  label: 'Save',
                  icon: Icons.save_rounded,
                  variant: FButtonVariant.secondary,
                  loading: _saving,
                  onTap: _save,
                ),
                const SizedBox(width: 8),
                FButton(
                  label: 'Sign + send',
                  icon: AppIcons.send,
                  loading: _saving,
                  onTap: _signAndSend,
                ),
              ],
            ),
      child: snapshot.when(
        loading: () => const FLoading(),
        error: (e, st) => FErrorView(message: e.toString()),
        data: (snap) {
          final today = snap.today;
          if (today == null) {
            return const FEmptyState(
              icon: AppIcons.receipt,
              title: 'No shoot today',
              subtitle: 'DPR is filed at the end of each shoot day.',
            );
          }
          // Find or start the DPR.
          if (_draft == null) {
            Dpr? existing;
            for (final d in snap.dprs) {
              if (d.callSheetId == today.id) {
                existing = d;
                break;
              }
            }
            if (existing == null) {
              // Auto-start so the editor is immediately visible. The
              // "Start" affordance is implicit at this point.
              Future.microtask(() => _start(today.id));
              return const FLoading(message: 'Starting DPR…');
            }
            _draft = existing;
          }
          return _Body(
            sheet: today,
            dpr: _draft!,
            strokes: _strokes,
            onUpdate: _update,
            onSignatureChanged: () => setState(() {}),
          );
        },
      ),
    );
  }
}

// Kept for future use when user wants explicit "Start DPR" gating.
// Currently we auto-start so the editor is immediately visible.
// ignore: unused_element
class _StartCard extends StatelessWidget {
  final CallSheet callSheet;
  final VoidCallback onStart;
  const _StartCard({required this.callSheet, required this.onStart});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: FCard(
          borderAccentColor: AppColors.accent,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Start today\'s DPR', style: AppTextStyles.h2),
              const SizedBox(height: 6),
              Text(
                'Pre-fills from call sheet — Day ${callSheet.dayNumber}, ${callSheet.scenes.length} scenes scheduled.',
                style: AppTextStyles.body.copyWith(color: AppColors.t3),
              ),
              const SizedBox(height: 18),
              FButton(
                label: 'Start DPR',
                icon: AppIcons.add,
                onTap: onStart,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final CallSheet sheet;
  final Dpr dpr;
  final List<List<Offset>> strokes;
  final ValueChanged<Dpr> onUpdate;
  final VoidCallback onSignatureChanged;

  const _Body({
    required this.sheet,
    required this.dpr,
    required this.strokes,
    required this.onUpdate,
    required this.onSignatureChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        _HeaderCard(sheet: sheet, dpr: dpr),
        const SizedBox(height: 16),
        _TimingsCard(dpr: dpr, onUpdate: onUpdate),
        const SizedBox(height: 16),
        _ScenesCard(sheet: sheet, dpr: dpr, onUpdate: onUpdate),
        const SizedBox(height: 16),
        _NotesCard(dpr: dpr, onUpdate: onUpdate),
        const SizedBox(height: 16),
        _SignatureCard(
            strokes: strokes, onChange: onSignatureChanged, dpr: dpr),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final CallSheet sheet;
  final Dpr dpr;
  const _HeaderCard({required this.sheet, required this.dpr});

  @override
  Widget build(BuildContext context) {
    final completion = dpr.totalScenes == 0
        ? 0.0
        : (dpr.doneScenes + dpr.partialScenes * 0.5) / dpr.totalScenes;
    return FCard(
      borderAccentColor:
          dpr.sent ? AppColors.green : AppColors.amber,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.15),
              borderRadius: AppRadius.md_,
            ),
            child: const Icon(AppIcons.receipt, color: AppColors.accent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('DPR · Day ${dpr.dayNumber}',
                        style: AppTextStyles.h2),
                    const SizedBox(width: 8),
                    FBadge(
                      dpr.sent ? 'SENT' : 'IN PROGRESS',
                      variant: dpr.sent
                          ? BadgeVariant.success
                          : BadgeVariant.warning,
                    ),
                  ],
                ),
                Text(
                    '${Formatters.date(dpr.shootDate)}  ·  ${sheet.locationName}',
                    style: AppTextStyles.bodySm.copyWith(color: AppColors.t3)),
              ],
            ),
          ),
          SizedBox(
            width: 140,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${(completion * 100).toStringAsFixed(0)}% complete',
                  style: AppTextStyles.label.copyWith(color: AppColors.accent),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: AppRadius.pill_,
                  child: LinearProgressIndicator(
                    value: completion.clamp(0, 1),
                    minHeight: 5,
                    backgroundColor: AppColors.bg4,
                    valueColor:
                        const AlwaysStoppedAnimation(AppColors.accent),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimingsCard extends StatelessWidget {
  final Dpr dpr;
  final ValueChanged<Dpr> onUpdate;
  const _TimingsCard({required this.dpr, required this.onUpdate});

  Future<void> _pick(BuildContext context, TimeOfDay? current,
      ValueChanged<TimeOfDay> on) async {
    final t = await showTimePicker(
        context: context, initialTime: current ?? TimeOfDay.now());
    if (t != null) on(t);
  }

  @override
  Widget build(BuildContext context) {
    return FCard(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const FSectionHeader(title: 'Day timings'),
          Row(
            children: [
              _TimeBox(
                label: 'First shot',
                value: dpr.firstShotActual,
                color: AppColors.accent,
                onTap: () => _pick(context, dpr.firstShotActual,
                    (t) => onUpdate(dpr.copyWith(firstShotActual: t))),
              ),
              const SizedBox(width: 10),
              _LunchBox(dpr: dpr, onUpdate: onUpdate),
              const SizedBox(width: 10),
              _TimeBox(
                label: 'Wrap',
                value: dpr.wrapActual,
                color: AppColors.gold,
                onTap: () => _pick(context, dpr.wrapActual,
                    (t) => onUpdate(dpr.copyWith(wrapActual: t))),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeBox extends StatelessWidget {
  final String label;
  final TimeOfDay? value;
  final Color color;
  final VoidCallback onTap;
  const _TimeBox({
    required this.label,
    required this.value,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.md_,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.bg3,
              borderRadius: AppRadius.md_,
              border: Border(
                top: BorderSide(color: color, width: 2),
                left: const BorderSide(color: AppColors.b1),
                right: const BorderSide(color: AppColors.b1),
                bottom: const BorderSide(color: AppColors.b1),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label.toUpperCase(),
                    style:
                        AppTextStyles.labelXs.copyWith(letterSpacing: 0.6)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(value != null ? fmtTime(value!) : '—',
                        style: AppTextStyles.metricMd.copyWith(fontSize: 18)),
                    const SizedBox(width: 6),
                    const Icon(Icons.edit_rounded,
                        color: AppColors.t3, size: 12),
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

class _LunchBox extends StatelessWidget {
  final Dpr dpr;
  final ValueChanged<Dpr> onUpdate;
  const _LunchBox({required this.dpr, required this.onUpdate});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.bg3,
          borderRadius: AppRadius.md_,
          border: Border(
            top: const BorderSide(color: AppColors.deptPurple, width: 2),
            left: const BorderSide(color: AppColors.b1),
            right: const BorderSide(color: AppColors.b1),
            bottom: const BorderSide(color: AppColors.b1),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('LUNCH BREAK',
                style:
                    AppTextStyles.labelXs.copyWith(letterSpacing: 0.6)),
            const SizedBox(height: 4),
            Row(
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => onUpdate(dpr.copyWith(
                      lunchBreakMinutes:
                          (dpr.lunchBreakMinutes - 5).clamp(0, 999))),
                  icon: const Icon(Icons.remove_rounded,
                      color: AppColors.t2, size: 16),
                ),
                Expanded(
                  child: Text('${dpr.lunchBreakMinutes} min',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.metricMd.copyWith(fontSize: 18)),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => onUpdate(dpr.copyWith(
                      lunchBreakMinutes: dpr.lunchBreakMinutes + 5)),
                  icon: const Icon(Icons.add_rounded,
                      color: AppColors.t2, size: 16),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ScenesCard extends StatelessWidget {
  final CallSheet sheet;
  final Dpr dpr;
  final ValueChanged<Dpr> onUpdate;
  const _ScenesCard({
    required this.sheet,
    required this.dpr,
    required this.onUpdate,
  });

  void _setStatus(SceneOutcome o, SceneStatus s) {
    final list = [
      for (final x in dpr.sceneOutcomes)
        if (x.sceneId == o.sceneId) x.copyWith(status: s) else x,
    ];
    onUpdate(dpr.copyWith(sceneOutcomes: list));
  }

  void _setPages(SceneOutcome o, double p) {
    final list = [
      for (final x in dpr.sceneOutcomes)
        if (x.sceneId == o.sceneId) x.copyWith(pagesShot: p) else x,
    ];
    onUpdate(dpr.copyWith(sceneOutcomes: list));
  }

  Scene? _sceneFor(String id) {
    for (final s in sheet.scenes) {
      if (s.id == id) return s;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return FCard(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FSectionHeader(
            title: 'Scene outcomes',
            subtitle:
                '${dpr.doneScenes} done · ${dpr.partialScenes} partial · ${dpr.carriedScenes} carried',
          ),
          for (var i = 0; i < dpr.sceneOutcomes.length; i++) ...[
            _SceneRow(
              outcome: dpr.sceneOutcomes[i],
              scene: _sceneFor(dpr.sceneOutcomes[i].sceneId),
              setStatus: (s) => _setStatus(dpr.sceneOutcomes[i], s),
              setPages: (p) => _setPages(dpr.sceneOutcomes[i], p),
            ),
            if (i < dpr.sceneOutcomes.length - 1)
              const Divider(color: AppColors.b1, height: 16),
          ],
        ],
      ),
    );
  }
}

class _SceneRow extends StatelessWidget {
  final SceneOutcome outcome;
  final Scene? scene;
  final ValueChanged<SceneStatus> setStatus;
  final ValueChanged<double> setPages;
  const _SceneRow({
    required this.outcome,
    required this.scene,
    required this.setStatus,
    required this.setPages,
  });

  Color _color(SceneStatus s) => switch (s) {
        SceneStatus.done => AppColors.green,
        SceneStatus.partial => AppColors.amber,
        SceneStatus.carried => AppColors.red,
        SceneStatus.omitted => AppColors.t3,
        _ => AppColors.t3,
      };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: AppColors.bg3,
              borderRadius: AppRadius.sm_,
            ),
            alignment: Alignment.center,
            child: Text(scene?.number ?? '?',
                style: AppTextStyles.metricSm.copyWith(fontSize: 14)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(scene?.synopsis ?? 'Unknown scene',
                    style: AppTextStyles.label),
                if (scene != null)
                  Text(
                    '${scene!.intExt} · ${scene!.dayNight} · ${scene!.pageCount} pg planned',
                    style: AppTextStyles.bodySm
                        .copyWith(color: AppColors.t3),
                  ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final s in [
                      SceneStatus.done,
                      SceneStatus.partial,
                      SceneStatus.carried,
                      SceneStatus.omitted,
                    ])
                      ChoiceChip(
                        label: Text(s.label),
                        selected: outcome.status == s,
                        onSelected: (_) => setStatus(s),
                        backgroundColor: AppColors.bg3,
                        selectedColor: _color(s).withOpacity(0.2),
                        labelStyle: AppTextStyles.labelXs.copyWith(
                          fontSize: 10,
                          letterSpacing: 0.4,
                          color: outcome.status == s
                              ? _color(s)
                              : AppColors.t2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppRadius.pill_,
                          side: BorderSide(
                            color: outcome.status == s
                                ? _color(s).withOpacity(0.4)
                                : AppColors.b2,
                          ),
                        ),
                        showCheckmark: false,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 130,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('PAGES SHOT', style: AppTextStyles.labelXs),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () =>
                          setPages((outcome.pagesShot - 0.5).clamp(0, 99)),
                      icon: const Icon(Icons.remove_rounded,
                          color: AppColors.t3, size: 14),
                    ),
                    SizedBox(
                      width: 40,
                      child: Text(outcome.pagesShot.toStringAsFixed(1),
                          textAlign: TextAlign.center,
                          style: AppTextStyles.metricSm.copyWith(fontSize: 14)),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => setPages(outcome.pagesShot + 0.5),
                      icon: const Icon(Icons.add_rounded,
                          color: AppColors.t3, size: 14),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotesCard extends StatefulWidget {
  final Dpr dpr;
  final ValueChanged<Dpr> onUpdate;
  const _NotesCard({required this.dpr, required this.onUpdate});

  @override
  State<_NotesCard> createState() => _NotesCardState();
}

class _NotesCardState extends State<_NotesCard> {
  late final TextEditingController _incCtrl;
  late final TextEditingController _notesCtrl;

  @override
  void initState() {
    super.initState();
    _incCtrl = TextEditingController(text: widget.dpr.incidents);
    _notesCtrl = TextEditingController(text: widget.dpr.notes);
  }

  @override
  void dispose() {
    _incCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FCard(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const FSectionHeader(title: 'Incidents & notes'),
          _TextArea(
            label: 'Incidents (any safety/medical/equipment)',
            controller: _incCtrl,
            onChanged: (v) =>
                widget.onUpdate(widget.dpr.copyWith(incidents: v)),
          ),
          const SizedBox(height: 12),
          _TextArea(
            label: 'General notes',
            controller: _notesCtrl,
            onChanged: (v) => widget.onUpdate(widget.dpr.copyWith(notes: v)),
          ),
        ],
      ),
    );
  }
}

class _TextArea extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  const _TextArea({
    required this.label,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelSm),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          onChanged: onChanged,
          maxLines: 3,
          style: AppTextStyles.body,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.bg3,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: AppRadius.md_,
              borderSide: const BorderSide(color: AppColors.b1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadius.md_,
              borderSide: const BorderSide(color: AppColors.b2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: AppRadius.md_,
              borderSide:
                  const BorderSide(color: AppColors.accent, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

class _SignatureCard extends StatelessWidget {
  final List<List<Offset>> strokes;
  final VoidCallback onChange;
  final Dpr dpr;

  const _SignatureCard({
    required this.strokes,
    required this.onChange,
    required this.dpr,
  });

  @override
  Widget build(BuildContext context) {
    return FCard(
      borderAccentColor: AppColors.accent,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const FSectionHeader(
                title: '1st AD signature',
                subtitle: 'Sign here, then send PDF to producer',
              ),
              const Spacer(),
              if (dpr.signedAt != null)
                FBadge('SIGNED', variant: BadgeVariant.success),
              const SizedBox(width: 6),
              TextButton.icon(
                onPressed: () {
                  strokes.clear();
                  onChange();
                },
                icon: const Icon(Icons.clear_rounded, size: 14),
                label: const Text('Clear'),
                style: TextButton.styleFrom(foregroundColor: AppColors.red),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 160,
            child: _SignaturePad(strokes: strokes, onChange: onChange),
          ),
          if (dpr.signedAt != null) ...[
            const SizedBox(height: 8),
            Text(
              'Signed by ${dpr.signedBy} at ${Formatters.dateTime(dpr.signedAt!)}',
              style: AppTextStyles.bodySm.copyWith(color: AppColors.t3),
            ),
          ],
        ],
      ),
    );
  }
}

class _SignaturePad extends StatelessWidget {
  final List<List<Offset>> strokes;
  final VoidCallback onChange;

  const _SignaturePad({required this.strokes, required this.onChange});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF6F4EE),
        borderRadius: AppRadius.md_,
        border: Border.all(color: AppColors.b2),
      ),
      child: GestureDetector(
        onPanStart: (d) {
          strokes.add(<Offset>[d.localPosition]);
          onChange();
        },
        onPanUpdate: (d) {
          if (strokes.isEmpty) return;
          strokes.last.add(d.localPosition);
          onChange();
        },
        child: CustomPaint(
          painter: _SignaturePainter(strokes: strokes),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _SignaturePainter extends CustomPainter {
  final List<List<Offset>> strokes;
  _SignaturePainter({required this.strokes});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF0F1117)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    for (final stroke in strokes) {
      if (stroke.length < 2) {
        if (stroke.length == 1) {
          canvas.drawPoints(PointMode.points, stroke, paint);
        }
        continue;
      }
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (var i = 1; i < stroke.length; i++) {
        path.lineTo(stroke[i].dx, stroke[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter old) => true;
}
