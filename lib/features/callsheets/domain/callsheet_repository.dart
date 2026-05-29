import 'callsheet_models.dart';

abstract class CallSheetRepository {
  Future<CallSheetSnapshot> getSnapshot();
  Stream<CallSheetSnapshot> watchSnapshot();

  Future<CallSheet> prepareTomorrow();
  Future<void> updateCallSheet(CallSheet sheet);
  Future<void> sendCallSheet(String id, {
    required bool whatsapp,
    required bool email,
  });

  Future<Dpr> startDpr(String callSheetId);
  Future<void> updateDpr(Dpr dpr);
  Future<void> signAndSendDpr(String dprId, {required String signedBy});
}
