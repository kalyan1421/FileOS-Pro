import 'revenue_models.dart';

class CreateDealInput {
  final DealType type;
  final String partyName;
  final double dealValue;
  final double advancePct;
  final double advanceAmount;
  final String? territory;
  final String? notes;
  final DealStatus status;

  const CreateDealInput({
    required this.type,
    required this.partyName,
    required this.dealValue,
    this.advancePct = 0,
    this.advanceAmount = 0,
    this.territory,
    this.notes,
    this.status = DealStatus.negotiating,
  });
}

class CreateBoxOfficeWeekInput {
  final Territory territory;
  final int weekNumber;
  final DateTime collectionDate;
  final double gross;
  final double exhibitorSharePct;

  const CreateBoxOfficeWeekInput({
    required this.territory,
    required this.weekNumber,
    required this.collectionDate,
    required this.gross,
    required this.exhibitorSharePct,
  });
}

abstract class RevenueRepository {
  Future<RevenueSnapshot> getSnapshot();
  Stream<RevenueSnapshot> watchSnapshot();

  Future<void> createDeal(CreateDealInput input);
  Future<void> markAdvanceReceived(String dealId);

  Future<void> recordBoxOfficeWeek(CreateBoxOfficeWeekInput input);
}
