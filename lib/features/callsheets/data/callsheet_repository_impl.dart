import 'dart:async';

import '../../../core/services/supabase_service.dart';
import '../domain/callsheet_models.dart';
import '../domain/callsheet_repository.dart';
import 'callsheet_mock_data.dart';

class CallSheetRepositoryImpl implements CallSheetRepository {
  CallSheetSnapshot _snap = CallSheetMockData.build();
  final _controller = StreamController<CallSheetSnapshot>.broadcast();
  void _emit() => _controller.add(_snap);

  @override
  Future<CallSheetSnapshot> getSnapshot() async {
    if (!SupabaseService.isInitialized) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      return _snap;
    }
    // TODO(phase-supabase): SELECT call_sheets, call_sheet_receipts, dprs.
    return _snap;
  }

  @override
  Stream<CallSheetSnapshot> watchSnapshot() async* {
    yield await getSnapshot();
    yield* _controller.stream;
  }

  @override
  Future<CallSheet> prepareTomorrow() async {
    final draft = _snap.tomorrowDraft ?? CallSheetMockData.buildTomorrowDraft();
    _snap = CallSheetSnapshot(
      all: [draft, ..._snap.all.where((c) => c.id != draft.id)],
      today: _snap.today,
      tomorrowDraft: draft,
      dprs: _snap.dprs,
    );
    _emit();
    return draft;
  }

  @override
  Future<void> updateCallSheet(CallSheet sheet) async {
    _snap = CallSheetSnapshot(
      all: [
        for (final c in _snap.all)
          if (c.id == sheet.id) sheet else c,
      ],
      today: _snap.today?.id == sheet.id ? sheet : _snap.today,
      tomorrowDraft:
          _snap.tomorrowDraft?.id == sheet.id ? sheet : _snap.tomorrowDraft,
      dprs: _snap.dprs,
    );
    _emit();
  }

  @override
  Future<void> sendCallSheet(String id,
      {required bool whatsapp, required bool email}) async {
    // TODO(phase-supabase): invoke 'send-call-sheet' Edge Function.
    final sheet = _snap.all.firstWhere((c) => c.id == id);
    final updated = sheet.copyWith(
      status: CallSheetStatus.sent,
      whatsappSent: whatsapp || sheet.whatsappSent,
      emailSent: email || sheet.emailSent,
      sentAt: DateTime.now(),
      sentBy: 'You',
    );
    await updateCallSheet(updated);
  }

  @override
  Future<Dpr> startDpr(String callSheetId) async {
    final sheet = _snap.all.firstWhere((c) => c.id == callSheetId);
    final existing =
        _snap.dprs.where((d) => d.callSheetId == callSheetId).toList();
    if (existing.isNotEmpty) return existing.first;

    final dpr = Dpr(
      id: 'dpr-${DateTime.now().microsecondsSinceEpoch}',
      callSheetId: callSheetId,
      dayNumber: sheet.dayNumber,
      shootDate: sheet.shootDate,
      sceneOutcomes: [
        for (final s in sheet.scenes)
          SceneOutcome(
            sceneId: s.id,
            status: SceneStatus.scheduled,
            pagesShot: 0,
          ),
      ],
      crewByDept: {
        for (final d in sheet.deptNotes) d.deptCode: d.crewCount,
      },
    );
    _snap = CallSheetSnapshot(
      all: _snap.all,
      today: _snap.today,
      tomorrowDraft: _snap.tomorrowDraft,
      dprs: [dpr, ..._snap.dprs],
    );
    _emit();
    return dpr;
  }

  @override
  Future<void> updateDpr(Dpr dpr) async {
    _snap = CallSheetSnapshot(
      all: _snap.all,
      today: _snap.today,
      tomorrowDraft: _snap.tomorrowDraft,
      dprs: [
        for (final d in _snap.dprs)
          if (d.id == dpr.id) dpr else d,
      ],
    );
    _emit();
  }

  @override
  Future<void> signAndSendDpr(String dprId,
      {required String signedBy}) async {
    _snap = CallSheetSnapshot(
      all: _snap.all,
      today: _snap.today,
      tomorrowDraft: _snap.tomorrowDraft,
      dprs: [
        for (final d in _snap.dprs)
          if (d.id == dprId)
            d.copyWith(
              signedBy: signedBy,
              signedAt: DateTime.now(),
              sent: true,
            )
          else
            d,
      ],
    );
    _emit();
  }
}
