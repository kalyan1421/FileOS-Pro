import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/callsheet_repository_impl.dart';
import '../../domain/callsheet_models.dart';
import '../../domain/callsheet_repository.dart';

final callSheetRepositoryProvider =
    Provider<CallSheetRepository>((ref) => CallSheetRepositoryImpl());

class CallSheetNotifier extends AsyncNotifier<CallSheetSnapshot> {
  @override
  Future<CallSheetSnapshot> build() async {
    final repo = ref.watch(callSheetRepositoryProvider);
    final sub = repo.watchSnapshot().listen((s) => state = AsyncData(s));
    ref.onDispose(sub.cancel);
    return repo.getSnapshot();
  }

  Future<void> refresh() async {
    state =
        const AsyncLoading<CallSheetSnapshot>().copyWithPrevious(state);
    state = await AsyncValue.guard(
        ref.read(callSheetRepositoryProvider).getSnapshot);
  }

  Future<CallSheet> prepareTomorrow() =>
      ref.read(callSheetRepositoryProvider).prepareTomorrow();

  Future<void> save(CallSheet sheet) =>
      ref.read(callSheetRepositoryProvider).updateCallSheet(sheet);

  Future<void> send(String id,
          {required bool whatsapp, required bool email}) =>
      ref
          .read(callSheetRepositoryProvider)
          .sendCallSheet(id, whatsapp: whatsapp, email: email);

  Future<Dpr> startDpr(String callSheetId) =>
      ref.read(callSheetRepositoryProvider).startDpr(callSheetId);

  Future<void> saveDpr(Dpr dpr) =>
      ref.read(callSheetRepositoryProvider).updateDpr(dpr);

  Future<void> signDpr(String dprId, String signedBy) =>
      ref
          .read(callSheetRepositoryProvider)
          .signAndSendDpr(dprId, signedBy: signedBy);
}

final callSheetProvider =
    AsyncNotifierProvider<CallSheetNotifier, CallSheetSnapshot>(
        CallSheetNotifier.new);
