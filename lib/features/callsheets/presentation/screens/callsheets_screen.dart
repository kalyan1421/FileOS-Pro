import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/f_badge.dart';
import '../../../../core/widgets/f_button.dart';
import '../../../../core/widgets/f_card.dart';
import '../../../../core/widgets/f_error_view.dart';
import '../../../../core/widgets/f_loading.dart';
import '../../../../core/widgets/f_section_header.dart';
import '../../../../core/widgets/f_snackbar.dart';
import '../../domain/callsheet_models.dart';
import '../providers/callsheet_provider.dart';
import 'widgets/callsheet_chrome.dart';

class CallSheetsScreen extends ConsumerWidget {
  const CallSheetsScreen({super.key});

  Future<void> _prepareTomorrow(
      BuildContext context, WidgetRef ref) async {
    final draft = await ref.read(callSheetProvider.notifier).prepareTomorrow();
    if (context.mounted) {
      context.go(RoutePaths.callsheetsCreate);
      FSnackbar.show(context,
          message: 'Draft prepared for Day ${draft.dayNumber}',
          variant: FSnackbarVariant.success);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(callSheetProvider);

    return CallSheetPageScaffold(
      trailing: FButton(
        label: 'Prepare tomorrow',
        icon: AppIcons.add,
        onTap: () => _prepareTomorrow(context, ref),
      ),
      child: snapshot.when(
        loading: () => const FLoading(message: 'Loading call sheets…'),
        error: (e, st) => FErrorView(
          title: 'Call sheets unavailable',
          message: e.toString(),
          onRetry: () => ref.read(callSheetProvider.notifier).refresh(),
        ),
        data: (snap) => _Body(snap: snap),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  final CallSheetSnapshot snap;
  const _Body({required this.snap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = snap.today;
    final tomorrow = snap.tomorrowDraft;
    final history = snap.all.where((c) =>
        c.id != today?.id && c.id != tomorrow?.id).toList();

    return RefreshIndicator(
      onRefresh: () => ref.read(callSheetProvider.notifier).refresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (today != null) ...[
            const FSectionHeader(title: 'Today'),
            _TodayCard(sheet: today),
            const SizedBox(height: 18),
          ],
          if (tomorrow != null) ...[
            const FSectionHeader(
                title: 'Tomorrow — draft', subtitle: 'Not sent yet'),
            _DraftCard(sheet: tomorrow),
            const SizedBox(height: 18),
          ],
          if (history.isNotEmpty) ...[
            FSectionHeader(
                title: 'Previous sheets',
                subtitle: '${history.length} archived'),
            for (final c in history) ...[
              _HistoryCard(sheet: c),
              const SizedBox(height: 8),
            ],
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  final CallSheet sheet;
  const _TodayCard({required this.sheet});

  @override
  Widget build(BuildContext context) {
    final confirmed = sheet.receipts.length;
    final expected = sheet.expectedReceipts == 0
        ? sheet.deptNotes.length
        : sheet.expectedReceipts;
    final confirmRatio = expected == 0 ? 0.0 : confirmed / expected;

    return FCard(
      borderAccentColor: AppColors.green,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: AppColors.green.withOpacity(0.15),
                  borderRadius: AppRadius.md_,
                ),
                child:
                    const Icon(AppIcons.callsheets, color: AppColors.green),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Day ${sheet.dayNumber} of ${sheet.totalDays}',
                          style: AppTextStyles.h2,
                        ),
                        const SizedBox(width: 10),
                        FBadge('REV ${sheet.revisionNum}',
                            variant: BadgeVariant.info),
                        const SizedBox(width: 6),
                        if (sheet.whatsappSent)
                          const FBadge('WHATSAPP',
                              variant: BadgeVariant.success),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      sheet.locationName,
                      style:
                          AppTextStyles.body.copyWith(color: AppColors.t2),
                    ),
                    if (sheet.locationAddress != null)
                      Text(sheet.locationAddress!,
                          style: AppTextStyles.bodySm
                              .copyWith(color: AppColors.t3)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(Formatters.date(sheet.shootDate),
                      style: AppTextStyles.label),
                  Text(fmtTime(sheet.generalCall),
                      style: AppTextStyles.metricSm.copyWith(fontSize: 18)),
                  Text('GENERAL CALL', style: AppTextStyles.labelXs),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, c) {
              final stats = <Widget>[
                _Stat(
                    label: 'Scenes',
                    value: '${sheet.scenes.length}',
                    color: AppColors.accent),
                _Stat(
                    label: 'Pages',
                    value: sheet.pageCount.toStringAsFixed(1),
                    color: AppColors.amber),
                _Stat(
                    label: 'Cast called',
                    value: '${sheet.castCalls.length}',
                    color: AppColors.deptPurple),
                _Stat(
                    label: 'Departments',
                    value: '${sheet.deptNotes.length}',
                    color: AppColors.deptTeal),
              ];
              final cols = c.maxWidth >= 600 ? 4 : 2;
              const gap = 8.0;
              final tileW = (c.maxWidth - gap * (cols - 1)) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final s in stats) SizedBox(width: tileW, child: s),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.bg3,
              borderRadius: AppRadius.md_,
              border: Border.all(color: AppColors.b1),
            ),
            child: Row(
              children: [
                const Icon(AppIcons.success, color: AppColors.green, size: 16),
                const SizedBox(width: 8),
                Text(
                    '$confirmed / $expected confirmed receipts',
                    style: AppTextStyles.label),
                const SizedBox(width: 10),
                Expanded(
                  child: ClipRRect(
                    borderRadius: AppRadius.pill_,
                    child: LinearProgressIndicator(
                      value: confirmRatio.clamp(0, 1),
                      minHeight: 4,
                      backgroundColor: AppColors.bg4,
                      valueColor:
                          const AlwaysStoppedAnimation(AppColors.green),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text('${(confirmRatio * 100).toStringAsFixed(0)}%',
                    style: AppTextStyles.label
                        .copyWith(color: AppColors.green)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              FButton(
                label: 'Preview',
                icon: Icons.visibility_rounded,
                variant: FButtonVariant.secondary,
                onTap: () => context.go(RoutePaths.callsheetPreview(sheet.id)),
              ),
              const SizedBox(width: 10),
              FButton(
                label: 'Open DPR',
                icon: AppIcons.receipt,
                onTap: () => context.go(RoutePaths.callsheetsDpr),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DraftCard extends ConsumerWidget {
  final CallSheet sheet;
  const _DraftCard({required this.sheet});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FCard(
      borderAccentColor: AppColors.amber,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: AppColors.amber.withOpacity(0.15),
              borderRadius: AppRadius.md_,
            ),
            child: const Icon(Icons.edit_rounded,
                color: AppColors.amber, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Day ${sheet.dayNumber}',
                        style: AppTextStyles.h3.copyWith(fontSize: 15)),
                    const SizedBox(width: 8),
                    const FBadge('DRAFT', variant: BadgeVariant.warning),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                    '${sheet.locationName}  ·  ${sheet.scenes.length} scenes  ·  Call ${fmtTime(sheet.generalCall)}',
                    style:
                        AppTextStyles.bodySm.copyWith(color: AppColors.t3)),
              ],
            ),
          ),
          FButton(
            label: 'Continue editing',
            icon: AppIcons.edit,
            variant: FButtonVariant.secondary,
            onTap: () => context.go(RoutePaths.callsheetsCreate),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final CallSheet sheet;
  const _HistoryCard({required this.sheet});

  @override
  Widget build(BuildContext context) {
    return FCard(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
      onTap: () => context.go(RoutePaths.callsheetPreview(sheet.id)),
      child: Row(
        children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              color: AppColors.bg3,
              borderRadius: AppRadius.sm_,
            ),
            alignment: Alignment.center,
            child: Text('${sheet.dayNumber}',
                style: AppTextStyles.metricSm.copyWith(fontSize: 14)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(sheet.locationName, style: AppTextStyles.label),
                Text(
                    '${Formatters.dateShort(sheet.shootDate)}  ·  Call ${fmtTime(sheet.generalCall)}  ·  Wrap ${fmtTime(sheet.wrap)}',
                    style: AppTextStyles.bodySm
                        .copyWith(color: AppColors.t3)),
              ],
            ),
          ),
          FBadge(sheet.status.label.toUpperCase(),
              variant: sheet.status == CallSheetStatus.completed
                  ? BadgeVariant.success
                  : BadgeVariant.neutral),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right_rounded,
              color: AppColors.t3, size: 18),
        ],
      ),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
              style: AppTextStyles.labelXs.copyWith(letterSpacing: 0.5)),
          const SizedBox(height: 2),
          Text(value,
              style: AppTextStyles.metricMd.copyWith(fontSize: 18)),
        ],
      ),
    );
  }
}
