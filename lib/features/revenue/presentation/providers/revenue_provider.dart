import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/revenue_repository_impl.dart';
import '../../domain/revenue_models.dart';
import '../../domain/revenue_repository.dart';

final revenueRepositoryProvider =
    Provider<RevenueRepository>((ref) => RevenueRepositoryImpl());

class RevenueNotifier extends AsyncNotifier<RevenueSnapshot> {
  @override
  Future<RevenueSnapshot> build() async {
    final repo = ref.watch(revenueRepositoryProvider);
    final sub = repo.watchSnapshot().listen((s) => state = AsyncData(s));
    ref.onDispose(sub.cancel);
    return repo.getSnapshot();
  }

  Future<void> refresh() async {
    state =
        const AsyncLoading<RevenueSnapshot>().copyWithPrevious(state);
    state = await AsyncValue.guard(
        ref.read(revenueRepositoryProvider).getSnapshot);
  }

  Future<void> createDeal(CreateDealInput input) =>
      ref.read(revenueRepositoryProvider).createDeal(input);
  Future<void> markAdvanceReceived(String dealId) =>
      ref.read(revenueRepositoryProvider).markAdvanceReceived(dealId);
  Future<void> recordBoWeek(CreateBoxOfficeWeekInput input) =>
      ref.read(revenueRepositoryProvider).recordBoxOfficeWeek(input);
}

final revenueProvider =
    AsyncNotifierProvider<RevenueNotifier, RevenueSnapshot>(
        RevenueNotifier.new);
