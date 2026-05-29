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
import '../../../../core/widgets/f_error_view.dart';
import '../../../../core/widgets/f_loading.dart';
import '../../../../core/widgets/f_section_header.dart';
import '../../../../core/widgets/f_snackbar.dart';
import '../../domain/callsheet_models.dart';
import '../providers/callsheet_provider.dart';
import 'widgets/callsheet_chrome.dart';

class CallSheetPreviewScreen extends ConsumerStatefulWidget {
  final String id;
  const CallSheetPreviewScreen({super.key, required this.id});

  @override
  ConsumerState<CallSheetPreviewScreen> createState() =>
      _CallSheetPreviewScreenState();
}

class _CallSheetPreviewScreenState
    extends ConsumerState<CallSheetPreviewScreen> {
  bool _sending = false;

  Future<void> _send(bool whatsapp, bool email) async {
    setState(() => _sending = true);
    await ref
        .read(callSheetProvider.notifier)
        .send(widget.id, whatsapp: whatsapp, email: email);
    if (!mounted) return;
    setState(() => _sending = false);
    FSnackbar.show(context,
        message:
            'Sent via ${[if (whatsapp) 'WhatsApp', if (email) 'email'].join(' + ')}',
        variant: FSnackbarVariant.success);
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(callSheetProvider);
    return CallSheetPageScaffold(
      child: snapshot.when(
        loading: () => const FLoading(message: 'Loading preview…'),
        error: (e, st) => FErrorView(message: e.toString()),
        data: (snap) {
          CallSheet? sheet;
          for (final c in snap.all) {
            if (c.id == widget.id) {
              sheet = c;
              break;
            }
          }
          if (sheet == null) {
            return const FErrorView(title: 'Call sheet not found');
          }
          return _Body(
            sheet: sheet,
            sending: _sending,
            onSend: _send,
          );
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final CallSheet sheet;
  final bool sending;
  final Future<void> Function(bool whatsapp, bool email) onSend;

  const _Body({
    required this.sheet,
    required this.sending,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 900;
    if (isMobile) {
      // Mobile: actions first (primary action accessible), then preview, then receipts
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ActionsCard(sheet: sheet, sending: sending, onSend: onSend),
            const SizedBox(height: 14),
            _ReceiptTracker(sheet: sheet),
            const SizedBox(height: 14),
            _PaperPreview(sheet: sheet),
            const SizedBox(height: 24),
          ],
        ),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left: A4-styled preview document
        Expanded(
          flex: 5,
          child: SingleChildScrollView(
            child: _PaperPreview(sheet: sheet),
          ),
        ),
        const SizedBox(width: 16),
        // Right rail: actions + receipt tracker
        SizedBox(
          width: 360,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ActionsCard(sheet: sheet, sending: sending, onSend: onSend),
                const SizedBox(height: 16),
                _ReceiptTracker(sheet: sheet),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PaperPreview extends StatelessWidget {
  final CallSheet sheet;
  const _PaperPreview({required this.sheet});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF6F4EE), // paper
        borderRadius: AppRadius.lg_,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(32),
      child: DefaultTextStyle(
        style: const TextStyle(color: Color(0xFF1A1F2C), fontSize: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PaperHeader(sheet: sheet),
            const SizedBox(height: 16),
            _PaperLocation(sheet: sheet),
            const SizedBox(height: 14),
            _PaperScenes(sheet: sheet),
            const SizedBox(height: 14),
            _PaperCast(sheet: sheet),
            const SizedBox(height: 14),
            _PaperDepts(sheet: sheet),
            const SizedBox(height: 14),
            _PaperTransport(sheet: sheet),
            if (sheet.safetyNotes.isNotEmpty) ...[
              const SizedBox(height: 14),
              _PaperSafety(sheet: sheet),
            ],
            if (sheet.advanceSchedule.isNotEmpty) ...[
              const SizedBox(height: 14),
              _PaperAdvance(sheet: sheet),
            ],
            const SizedBox(height: 18),
            _PaperFooter(sheet: sheet),
          ],
        ),
      ),
    );
  }
}

class _PaperHeader extends StatelessWidget {
  final CallSheet sheet;
  const _PaperHeader({required this.sheet});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 10),
      decoration: const BoxDecoration(
        border: Border(
            bottom: BorderSide(color: AppColors.accent, width: 2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('AMARA',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F1117))),
                Text('PRODUCTION DAY 12 — CALL SHEET',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accentOnLight,
                        letterSpacing: 1.2)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(Formatters.date(sheet.shootDate),
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 12)),
              Text('Rev ${sheet.revisionNum}',
                  style: const TextStyle(fontSize: 10, color: Color(0xFF6B7590))),
              const SizedBox(height: 2),
              const Text('CONFIDENTIAL',
                  style: TextStyle(
                      fontSize: 9,
                      letterSpacing: 0.8,
                      color: Color(0xFFC03030),
                      fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}

class _PaperLocation extends StatelessWidget {
  final CallSheet sheet;
  const _PaperLocation({required this.sheet});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const _PaperLabel('LOCATION'),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${sheet.locationName}${sheet.locationAddress != null ? '  ·  ${sheet.locationAddress}' : ''}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            const _PaperLabel('GENERAL CALL'),
            const SizedBox(width: 8),
            Text(fmtTime(sheet.generalCall),
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(width: 14),
            if (sheet.sunrise != null) ...[
              const _PaperLabel('SUNRISE'),
              const SizedBox(width: 6),
              Text(sheet.sunrise!),
              const SizedBox(width: 14),
            ],
            if (sheet.weather != null) ...[
              const _PaperLabel('WEATHER'),
              const SizedBox(width: 6),
              Text(sheet.weather!),
            ],
          ],
        ),
        if (sheet.nearestHospital != null) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              const _PaperLabel('HOSPITAL'),
              const SizedBox(width: 8),
              Text(sheet.nearestHospital!),
            ],
          ),
        ],
      ],
    );
  }
}

class _PaperLabel extends StatelessWidget {
  final String text;
  const _PaperLabel(this.text);
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 92,
      child: Text(text,
          style: const TextStyle(
              fontSize: 9,
              letterSpacing: 1.0,
              fontWeight: FontWeight.w800,
              color: Color(0xFF6B7590))),
    );
  }
}

class _PaperSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _PaperSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFD0D4DF))),
      ),
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(),
              style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.accentOnLight,
                  letterSpacing: 1.0)),
          const SizedBox(height: 6),
          ...children,
        ],
      ),
    );
  }
}

class _PaperScenes extends StatelessWidget {
  final CallSheet sheet;
  const _PaperScenes({required this.sheet});

  @override
  Widget build(BuildContext context) {
    return _PaperSection(
      title: 'Scenes today',
      children: [
        for (final s in sheet.scenes)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 50,
                  child: Text('Sc ${s.number}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
                SizedBox(
                  width: 80,
                  child: Text('${s.intExt} · ${s.dayNight}',
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.accentOnLight)),
                ),
                Expanded(child: Text(s.synopsis)),
                SizedBox(
                  width: 80,
                  child: Text('${s.pageCount} pg · ${s.estHours}h',
                      textAlign: TextAlign.right,
                      style: const TextStyle(color: Color(0xFF6B7590))),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PaperCast extends StatelessWidget {
  final CallSheet sheet;
  const _PaperCast({required this.sheet});

  @override
  Widget build(BuildContext context) {
    return _PaperSection(
      title: 'Cast call times',
      children: [
        for (final c in sheet.castCalls)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.actorName,
                          style:
                              const TextStyle(fontWeight: FontWeight.w700)),
                      Text(c.characterName,
                          style: const TextStyle(
                              fontSize: 11, color: Color(0xFF6B7590))),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text('Makeup ${fmtTime(c.makeupTime)}',
                      style: const TextStyle(color: Color(0xFFB88E20))),
                ),
                Expanded(
                  flex: 2,
                  child: Text('Costume ${fmtTime(c.costumeTime)}',
                      style: const TextStyle(color: Color(0xFFC03030))),
                ),
                Expanded(
                  flex: 2,
                  child: Text('On-set ${fmtTime(c.onSetTime)}',
                      style:
                          const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PaperDepts extends StatelessWidget {
  final CallSheet sheet;
  const _PaperDepts({required this.sheet});

  @override
  Widget build(BuildContext context) {
    return _PaperSection(
      title: 'Department notes',
      children: [
        for (final d in sheet.deptNotes)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 80,
                  child: Text(d.deptName,
                      style:
                          const TextStyle(fontWeight: FontWeight.w700)),
                ),
                SizedBox(
                  width: 100,
                  child: Text(
                      'Call ${fmtTime(d.callTime)}\n${d.crewCount} crew',
                      style: const TextStyle(
                          fontSize: 11, color: Color(0xFF6B7590))),
                ),
                Expanded(child: Text(d.notes)),
              ],
            ),
          ),
      ],
    );
  }
}

class _PaperTransport extends StatelessWidget {
  final CallSheet sheet;
  const _PaperTransport({required this.sheet});

  @override
  Widget build(BuildContext context) {
    return _PaperSection(
      title: 'Transport',
      children: [
        for (final t in sheet.transport)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                SizedBox(
                  width: 140,
                  child: Text(t.vehicle,
                      style:
                          const TextStyle(fontWeight: FontWeight.w700)),
                ),
                SizedBox(
                  width: 110,
                  child: Text('Pickup ${fmtTime(t.pickupTime)}',
                      style:
                          const TextStyle(color: AppColors.accentOnLight)),
                ),
                Expanded(
                  child: Text(t.pickupLocation,
                      style: const TextStyle(color: Color(0xFF6B7590))),
                ),
                Expanded(child: Text(t.passengers.join(', '))),
              ],
            ),
          ),
      ],
    );
  }
}

class _PaperSafety extends StatelessWidget {
  final CallSheet sheet;
  const _PaperSafety({required this.sheet});

  @override
  Widget build(BuildContext context) {
    return _PaperSection(
      title: 'Safety',
      children: [
        for (final s in sheet.safetyNotes)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text('• $s',
                style: const TextStyle(color: Color(0xFFC03030))),
          ),
      ],
    );
  }
}

class _PaperAdvance extends StatelessWidget {
  final CallSheet sheet;
  const _PaperAdvance({required this.sheet});

  @override
  Widget build(BuildContext context) {
    return _PaperSection(
      title: 'Advance schedule',
      children: [
        for (final a in sheet.advanceSchedule)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text('• $a'),
          ),
      ],
    );
  }
}

class _PaperFooter extends StatelessWidget {
  final CallSheet sheet;
  const _PaperFooter({required this.sheet});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFD0D4DF))),
      ),
      padding: const EdgeInsets.only(top: 8),
      child: Text(
          '1st AD: ${sheet.sentBy ?? '—'}  ·  Generated ${sheet.sentAt != null ? Formatters.dateTime(sheet.sentAt!) : 'not sent'}  ·  Rev ${sheet.revisionNum}  ·  CONFIDENTIAL',
          style: const TextStyle(
              fontSize: 10, color: Color(0xFF6B7590))),
    );
  }
}

class _ActionsCard extends StatelessWidget {
  final CallSheet sheet;
  final bool sending;
  final Future<void> Function(bool whatsapp, bool email) onSend;

  const _ActionsCard({
    required this.sheet,
    required this.sending,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return FCard(
      borderAccentColor: AppColors.accent,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Distribute', style: AppTextStyles.h3),
          const SizedBox(height: 4),
          Text(
            'Department groups get only their section. Cast get personalised messages.',
            style: AppTextStyles.bodySm.copyWith(color: AppColors.t3),
          ),
          const SizedBox(height: 12),
          FButton(
            label: 'Send to WhatsApp',
            icon: AppIcons.whatsapp,
            loading: sending,
            onTap: () => onSend(true, false),
          ),
          const SizedBox(height: 8),
          FButton(
            label: 'Send by Email',
            icon: Icons.email_rounded,
            variant: FButtonVariant.secondary,
            onTap: () => onSend(false, true),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.bg3,
              borderRadius: AppRadius.sm_,
            ),
            child: Row(
              children: [
                Icon(
                  sheet.whatsappSent
                      ? AppIcons.success
                      : AppIcons.info,
                  color: sheet.whatsappSent ? AppColors.green : AppColors.t3,
                  size: 14,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    sheet.whatsappSent
                        ? 'Sent ${Formatters.dateTime(sheet.sentAt!)} by ${sheet.sentBy ?? '—'}'
                        : 'Not sent yet',
                    style: AppTextStyles.bodySm
                        .copyWith(color: AppColors.t2),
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

class _ReceiptTracker extends StatelessWidget {
  final CallSheet sheet;
  const _ReceiptTracker({required this.sheet});

  @override
  Widget build(BuildContext context) {
    final confirmedDepts =
        sheet.receipts.map((r) => r.deptCode).toSet();
    final unconfirmed = sheet.deptNotes
        .where((d) => !confirmedDepts.contains(d.deptCode))
        .toList();

    return FCard(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FSectionHeader(
              title: 'Read receipts',
              subtitle:
                  '${sheet.receipts.length} of ${sheet.deptNotes.length} confirmed'),
          if (sheet.receipts.isNotEmpty) ...[
            for (final r in sheet.receipts)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    const Icon(AppIcons.success,
                        color: AppColors.green, size: 14),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.name, style: AppTextStyles.label),
                          Text(
                            '${r.deptCode}  ·  ${r.channel.name}  ·  ${_ago(r.confirmedAt)}',
                            style: AppTextStyles.bodySm
                                .copyWith(color: AppColors.t3),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
          if (unconfirmed.isNotEmpty) ...[
            const SizedBox(height: 6),
            const Divider(color: AppColors.b1, height: 1),
            const SizedBox(height: 6),
            Text('AWAITING',
                style: AppTextStyles.labelXs
                    .copyWith(color: AppColors.amber, letterSpacing: 0.6)),
            const SizedBox(height: 6),
            for (final d in unconfirmed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    const Icon(Icons.schedule_rounded,
                        color: AppColors.amber, size: 14),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Row(
                        children: [
                          FCodeBadge(d.deptCode),
                          const SizedBox(width: 6),
                          Text(d.deptName, style: AppTextStyles.label),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 6),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: FBadge('AUTO REMINDER AT 10 PM',
                  variant: BadgeVariant.warning),
            ),
          ],
        ],
      ),
    );
  }

  String _ago(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 60) return '${d.inMinutes}m ago';
    if (d.inHours < 24) return '${d.inHours}h ago';
    return '${d.inDays}d ago';
  }
}
