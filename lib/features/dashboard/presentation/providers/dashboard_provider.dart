import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/dashboard_repository_impl.dart';
import '../../domain/dashboard_models.dart';
import '../../domain/dashboard_repository.dart';

final dashboardRepositoryProvider =
    Provider<DashboardRepository>((ref) => DashboardRepositoryImpl());

class DashboardNotifier extends AsyncNotifier<DashboardSnapshot> {
  @override
  Future<DashboardSnapshot> build() async {
    final repo = ref.watch(dashboardRepositoryProvider);
    return repo.getSnapshot();
  }

  Future<void> refresh() async {
    state = const AsyncLoading<DashboardSnapshot>().copyWithPrevious(state);
    final repo = ref.read(dashboardRepositoryProvider);
    state = await AsyncValue.guard(repo.getSnapshot);
  }

  Future<void> approve(String poId) async {
    final repo = ref.read(dashboardRepositoryProvider);
    await repo.approvePurchaseOrder(poId);
    await refresh();
  }

  Future<void> reject(String poId, String note) async {
    final repo = ref.read(dashboardRepositoryProvider);
    await repo.rejectPurchaseOrder(poId, note: note);
    await refresh();
  }
}

final dashboardProvider =
    AsyncNotifierProvider<DashboardNotifier, DashboardSnapshot>(
        DashboardNotifier.new);
