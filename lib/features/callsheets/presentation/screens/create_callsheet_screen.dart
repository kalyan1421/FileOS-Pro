import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/f_badge.dart';
import '../../../../core/widgets/f_button.dart';
import '../../../../core/widgets/f_card.dart';
import '../../../../core/widgets/f_code_badge.dart';
import '../../../../core/widgets/f_empty_state.dart';
import '../../../../core/widgets/f_error_view.dart';
import '../../../../core/widgets/f_loading.dart';
import '../../../../core/widgets/f_section_header.dart';
import '../../../../core/widgets/f_snackbar.dart';
import '../../domain/callsheet_models.dart';
import '../providers/callsheet_provider.dart';
import 'widgets/callsheet_chrome.dart';

class CreateCallSheetScreen extends ConsumerStatefulWidget {
  const CreateCallSheetScreen({super.key});

  @override
  ConsumerState<CreateCallSheetScreen> createState() =>
      _CreateCallSheetScreenState();
}

class _CreateCallSheetScreenState
    extends ConsumerState<CreateCallSheetScreen> {
  CallSheet? _draft;
  bool _saving = false;

  Future<void> _save() async {
    if (_draft == null) return;
    setState(() => _saving = true);
    await ref.read(callSheetProvider.notifier).save(_draft!);
    if (!mounted) return;
    setState(() => _saving = false);
    FSnackbar.show(context,
        message: 'Draft saved', variant: FSnackbarVariant.success);
  }

  void _goPreview() {
    if (_draft == null) return;
    context.go(RoutePaths.callsheetPreview(_draft!.id));
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(callSheetProvider);

    return CallSheetPageScaffold(
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FButton(
            label: 'Save draft',
            icon: Icons.save_rounded,
            variant: FButtonVariant.secondary,
            loading: _saving,
            onTap: _save,
          ),
          const SizedBox(width: 8),
          FButton(
            label: 'Preview',
            icon: Icons.visibility_rounded,
            onTap: _goPreview,
          ),
        ],
      ),
      child: snapshot.when(
        loading: () => const FLoading(message: 'Loading…'),
        error: (e, st) => FErrorView(message: e.toString()),
        data: (snap) {
          final draft = snap.tomorrowDraft;
          if (draft == null) {
            return const FEmptyState(
              icon: AppIcons.add,
              title: 'No draft started',
              subtitle: 'Click "Prepare tomorrow" on the list.',
            );
          }
          _draft ??= draft;
          return _Editor(
            initial: _draft!,
            onChanged: (next) => setState(() => _draft = next),
          );
        },
      ),
    );
  }
}

class _Editor extends StatefulWidget {
  final CallSheet initial;
  final ValueChanged<CallSheet> onChanged;
  const _Editor({required this.initial, required this.onChanged});

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  late CallSheet _sheet;

  @override
  void initState() {
    super.initState();
    _sheet = widget.initial;
  }

  void _set(CallSheet next) {
    setState(() => _sheet = next);
    widget.onChanged(next);
  }

  Future<void> _pickTime(TimeOfDay current, ValueChanged<TimeOfDay> onPick) async {
    final picked = await showTimePicker(context: context, initialTime: current);
    if (picked != null) onPick(picked);
  }

  void _updateCast(int index, CastCall next) {
    final list = [..._sheet.castCalls];
    list[index] = next;
    _set(_sheet.copyWith(castCalls: list));
  }

  void _updateDept(int index, DeptNote next) {
    final list = [..._sheet.deptNotes];
    list[index] = next;
    _set(_sheet.copyWith(deptNotes: list));
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        _HeaderCard(sheet: _sheet, onPickTime: _pickTime, set: _set),
        const SizedBox(height: 16),
        _ScenesCard(scenes: _sheet.scenes),
        const SizedBox(height: 16),
        _CastEditor(
          castCalls: _sheet.castCalls,
          onUpdate: _updateCast,
          onPickTime: _pickTime,
        ),
        const SizedBox(height: 16),
        _DeptEditor(
          deptNotes: _sheet.deptNotes,
          onUpdate: _updateDept,
          onPickTime: _pickTime,
        ),
        const SizedBox(height: 16),
        _TransportCard(transport: _sheet.transport),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final CallSheet sheet;
  final Future<void> Function(TimeOfDay, ValueChanged<TimeOfDay>) onPickTime;
  final ValueChanged<CallSheet> set;

  const _HeaderCard({
    required this.sheet,
    required this.onPickTime,
    required this.set,
  });

  @override
  Widget build(BuildContext context) {
    return FCard(
      borderAccentColor: AppColors.accent,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Day ${sheet.dayNumber} · ${sheet.locationName}',
                  style: AppTextStyles.h2),
              const SizedBox(width: 10),
              const FBadge('DRAFT', variant: BadgeVariant.warning),
            ],
          ),
          if (sheet.locationAddress != null)
            Text(sheet.locationAddress!,
                style: AppTextStyles.body.copyWith(color: AppColors.t3)),
          const SizedBox(height: 14),
          Row(
            children: [
              _TimeChip(
                  label: 'General call',
                  time: sheet.generalCall,
                  onTap: () => onPickTime(sheet.generalCall,
                      (t) => set(sheet.copyWith(generalCall: t)))),
              const SizedBox(width: 10),
              _TimeChip(
                  label: 'First shot',
                  time: sheet.firstShot,
                  onTap: () => onPickTime(sheet.firstShot,
                      (t) => set(sheet.copyWith(firstShot: t)))),
              const SizedBox(width: 10),
              _TimeChip(
                  label: 'Wrap',
                  time: sheet.wrap,
                  onTap: () => onPickTime(sheet.wrap,
                      (t) => set(sheet.copyWith(wrap: t)))),
              const Spacer(),
              if (sheet.weather != null)
                Row(
                  children: [
                    const Icon(Icons.wb_sunny_rounded,
                        color: AppColors.amber, size: 14),
                    const SizedBox(width: 6),
                    Text(sheet.weather!,
                        style: AppTextStyles.bodySm
                            .copyWith(color: AppColors.t2)),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeChip extends StatelessWidget {
  final String label;
  final TimeOfDay time;
  final VoidCallback onTap;
  const _TimeChip(
      {required this.label, required this.time, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.md_,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.bg3,
            borderRadius: AppRadius.md_,
            border: Border.all(color: AppColors.b2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label.toUpperCase(), style: AppTextStyles.labelXs),
              const SizedBox(height: 2),
              Row(
                children: [
                  Text(fmtTime(time),
                      style:
                          AppTextStyles.metricSm.copyWith(fontSize: 14)),
                  const SizedBox(width: 4),
                  const Icon(Icons.edit_rounded,
                      color: AppColors.t3, size: 12),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScenesCard extends StatelessWidget {
  final List<Scene> scenes;
  const _ScenesCard({required this.scenes});

  @override
  Widget build(BuildContext context) {
    return FCard(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FSectionHeader(
              title: 'Scenes',
              subtitle:
                  '${scenes.length} · ${scenes.fold(0.0, (s, x) => s + x.pageCount).toStringAsFixed(1)} pages'),
          for (final s in scenes) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.bg3,
                      borderRadius: AppRadius.sm_,
                    ),
                    alignment: Alignment.center,
                    child: Text(s.number,
                        style: AppTextStyles.metricSm.copyWith(fontSize: 14)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            FBadge(s.intExt,
                                customColor: AppColors.deptTeal),
                            const SizedBox(width: 4),
                            FBadge(s.dayNight,
                                customColor: AppColors.amber),
                            const SizedBox(width: 6),
                            Text('${s.pageCount} pg · ~${s.estHours}h',
                                style: AppTextStyles.bodySm
                                    .copyWith(color: AppColors.t3)),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(s.synopsis,
                            style: AppTextStyles.body
                                .copyWith(color: AppColors.t1)),
                        if (s.specialReqs.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Wrap(
                              spacing: 4,
                              children: [
                                for (final r in s.specialReqs)
                                  FBadge(r,
                                      customColor: AppColors.deptOrange),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CastEditor extends StatelessWidget {
  final List<CastCall> castCalls;
  final void Function(int, CastCall) onUpdate;
  final Future<void> Function(TimeOfDay, ValueChanged<TimeOfDay>) onPickTime;

  const _CastEditor({
    required this.castCalls,
    required this.onUpdate,
    required this.onPickTime,
  });

  @override
  Widget build(BuildContext context) {
    return FCard(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FSectionHeader(
              title: 'Cast call times',
              subtitle: 'Per actor — makeup + costume offset → on-set'),
          for (var i = 0; i < castCalls.length; i++) ...[
            _CastRow(
              cast: castCalls[i],
              onChange: (next) => onUpdate(i, next),
              onPickTime: onPickTime,
            ),
            if (i < castCalls.length - 1)
              const Divider(color: AppColors.b1, height: 16),
          ],
        ],
      ),
    );
  }
}

class _CastRow extends StatelessWidget {
  final CastCall cast;
  final ValueChanged<CastCall> onChange;
  final Future<void> Function(TimeOfDay, ValueChanged<TimeOfDay>) onPickTime;

  const _CastRow({
    required this.cast,
    required this.onChange,
    required this.onPickTime,
  });

  Widget _box(String label, String value, {VoidCallback? onTap, Color? color}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.sm_,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.bg3,
            borderRadius: AppRadius.sm_,
            border: Border.all(color: AppColors.b2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label.toUpperCase(),
                  style: AppTextStyles.labelXs.copyWith(letterSpacing: 0.4)),
              const SizedBox(height: 1),
              Text(value,
                  style: AppTextStyles.label.copyWith(color: color)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: AppColors.bg3,
              borderRadius: AppRadius.sm_,
            ),
            alignment: Alignment.center,
            child: Text(
              cast.actorName.split(' ').map((p) => p[0]).take(2).join(),
              style: AppTextStyles.label,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(cast.actorName, style: AppTextStyles.label),
                Text(cast.characterName,
                    style:
                        AppTextStyles.bodySm.copyWith(color: AppColors.t3)),
                if (cast.agentContact != null)
                  Text(cast.agentContact!,
                      style: AppTextStyles.bodySm
                          .copyWith(color: AppColors.t4)),
              ],
            ),
          ),
          _box('Makeup', fmtTime(cast.makeupTime), color: AppColors.deptPink),
          const SizedBox(width: 6),
          _box('Costume', fmtTime(cast.costumeTime),
              color: AppColors.deptOrange),
          const SizedBox(width: 6),
          _box('On-set', fmtTime(cast.onSetTime),
              color: AppColors.accent2,
              onTap: () => onPickTime(cast.onSetTime,
                  (t) => onChange(cast.copyWith(onSetTime: t)))),
        ],
      ),
    );
  }
}

class _DeptEditor extends StatelessWidget {
  final List<DeptNote> deptNotes;
  final void Function(int, DeptNote) onUpdate;
  final Future<void> Function(TimeOfDay, ValueChanged<TimeOfDay>) onPickTime;

  const _DeptEditor({
    required this.deptNotes,
    required this.onUpdate,
    required this.onPickTime,
  });

  @override
  Widget build(BuildContext context) {
    return FCard(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const FSectionHeader(
              title: 'Department notes',
              subtitle: 'Sent only to that department\'s WhatsApp group'),
          for (var i = 0; i < deptNotes.length; i++) ...[
            _DeptRow(
              dept: deptNotes[i],
              onChange: (next) => onUpdate(i, next),
              onPickTime: onPickTime,
            ),
            if (i < deptNotes.length - 1)
              const Divider(color: AppColors.b1, height: 16),
          ],
        ],
      ),
    );
  }
}

class _DeptRow extends StatefulWidget {
  final DeptNote dept;
  final ValueChanged<DeptNote> onChange;
  final Future<void> Function(TimeOfDay, ValueChanged<TimeOfDay>) onPickTime;
  const _DeptRow({
    required this.dept,
    required this.onChange,
    required this.onPickTime,
  });

  @override
  State<_DeptRow> createState() => _DeptRowState();
}

class _DeptRowState extends State<_DeptRow> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.dept.notes);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FCodeBadge(widget.dept.deptCode),
              const SizedBox(width: 8),
              Text(widget.dept.deptName, style: AppTextStyles.label),
              const Spacer(),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => widget.onPickTime(
                    widget.dept.callTime,
                    (t) => widget.onChange(widget.dept.copyWith(callTime: t)),
                  ),
                  borderRadius: AppRadius.sm_,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.bg3,
                      borderRadius: AppRadius.sm_,
                      border: Border.all(color: AppColors.b2),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(AppIcons.clock,
                            color: AppColors.t3, size: 12),
                        const SizedBox(width: 5),
                        Text('Call ${fmtTime(widget.dept.callTime)}',
                            style: AppTextStyles.label),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.bg3,
                  borderRadius: AppRadius.sm_,
                  border: Border.all(color: AppColors.b2),
                ),
                child: Text('${widget.dept.crewCount} crew',
                    style: AppTextStyles.labelXs
                        .copyWith(letterSpacing: 0.3, fontSize: 11)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _ctrl,
            onChanged: (v) =>
                widget.onChange(widget.dept.copyWith(notes: v)),
            maxLines: 2,
            style: AppTextStyles.body,
            decoration: InputDecoration(
              hintText: 'Notes for this dept…',
              hintStyle:
                  AppTextStyles.bodySm.copyWith(color: AppColors.t3),
              filled: true,
              fillColor: AppColors.bg3,
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 10),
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
      ),
    );
  }
}

class _TransportCard extends StatelessWidget {
  final List<TransportItem> transport;
  const _TransportCard({required this.transport});

  @override
  Widget build(BuildContext context) {
    return FCard(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FSectionHeader(
              title: 'Transport',
              subtitle: '${transport.length} pickups'),
          if (transport.isEmpty)
            Text('No transport configured yet.',
                style: AppTextStyles.bodySm.copyWith(color: AppColors.t3))
          else
            for (var i = 0; i < transport.length; i++) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 32, height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.bg3,
                        borderRadius: AppRadius.sm_,
                      ),
                      child: const Icon(Icons.directions_car_rounded,
                          color: AppColors.t2, size: 16),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(transport[i].vehicle,
                              style: AppTextStyles.label),
                          Text(
                              '${transport[i].pickupLocation}  ·  Pickup ${fmtTime(transport[i].pickupTime)}',
                              style: AppTextStyles.bodySm
                                  .copyWith(color: AppColors.t3)),
                          if (transport[i].passengers.isNotEmpty)
                            Text(transport[i].passengers.join(', '),
                                style: AppTextStyles.bodySm
                                    .copyWith(color: AppColors.t4)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (i < transport.length - 1)
                const Divider(color: AppColors.b1, height: 1),
            ],
        ],
      ),
    );
  }
}
