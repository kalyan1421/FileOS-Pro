import 'dart:async';

import '../../../core/services/supabase_service.dart';
import '../domain/revenue_models.dart';
import '../domain/revenue_repository.dart';
import 'revenue_mock_data.dart';

class RevenueRepositoryImpl implements RevenueRepository {
  RevenueSnapshot _snap = RevenueMockData.build();
  final _controller = StreamController<RevenueSnapshot>.broadcast();
  void _emit() => _controller.add(_snap);

  @override
  Future<RevenueSnapshot> getSnapshot() async {
    if (!SupabaseService.isInitialized) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      return _snap;
    }
    // TODO(phase-supabase): SELECT revenue_deals, distributors, bo_collections, investors.
    return _snap;
  }

  @override
  Stream<RevenueSnapshot> watchSnapshot() async* {
    yield await getSnapshot();
    yield* _controller.stream;
  }

  @override
  Future<void> createDeal(CreateDealInput input) async {
    final deal = RevenueDeal(
      id: 'deal-${DateTime.now().microsecondsSinceEpoch}',
      type: input.type,
      partyName: input.partyName,
      dealValue: input.dealValue,
      advancePct: input.advancePct,
      advanceAmount: input.advanceAmount,
      territory: input.territory,
      notes: input.notes,
      status: input.status,
    );
    _snap = _withDeals([deal, ..._snap.deals]);
    _emit();
  }

  @override
  Future<void> markAdvanceReceived(String dealId) async {
    _snap = _withDeals([
      for (final d in _snap.deals)
        if (d.id == dealId)
          RevenueDeal(
            id: d.id,
            type: d.type,
            partyName: d.partyName,
            dealValue: d.dealValue,
            advancePct: d.advancePct,
            advanceAmount: d.advanceAmount,
            advanceReceived: true,
            advanceDate: DateTime.now(),
            territory: d.territory,
            notes: d.notes,
            status: DealStatus.advancePaid,
          )
        else
          d,
    ]);
    _emit();
  }

  @override
  Future<void> recordBoxOfficeWeek(CreateBoxOfficeWeekInput input) async {
    final exhibitorAmt = input.gross * (input.exhibitorSharePct / 100);
    final nett = input.gross - exhibitorAmt;
    final producerShare = nett * 0.5; // simplified split

    final week = BoxOfficeWeek(
      weekNumber: input.weekNumber,
      collectionDate: input.collectionDate,
      gross: input.gross,
      exhibitorShare: exhibitorAmt,
      nett: nett,
      producerShare: producerShare,
    );

    _snap = _withTerritories([
      for (final t in _snap.territories)
        if (t.territory == input.territory)
          TerritoryDistribution(
            territory: t.territory,
            distributorName: t.distributorName,
            contactName: t.contactName,
            contactPhone: t.contactPhone,
            mgAmount: t.mgAmount,
            advancePaid: t.advancePaid,
            exhibitorSharePct: t.exhibitorSharePct,
            weeks: [...t.weeks, week]..sort((a, b) => a.weekNumber.compareTo(b.weekNumber)),
          )
        else
          t,
    ]);
    _emit();
  }

  RevenueSnapshot _withDeals(List<RevenueDeal> deals) => RevenueSnapshot(
        costs: _snap.costs,
        deals: deals,
        territories: _snap.territories,
        investors: _snap.investors,
        timeline: _snap.timeline,
      );

  RevenueSnapshot _withTerritories(List<TerritoryDistribution> t) =>
      RevenueSnapshot(
        costs: _snap.costs,
        deals: _snap.deals,
        territories: t,
        investors: _snap.investors,
        timeline: _snap.timeline,
      );
}
