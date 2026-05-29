enum DealType {
  ott,
  satellite,
  music,
  dubbing,
  brand,
  overseas,
}

extension DealTypeX on DealType {
  String get label => switch (this) {
        DealType.ott => 'OTT',
        DealType.satellite => 'Satellite',
        DealType.music => 'Music',
        DealType.dubbing => 'Dubbing',
        DealType.brand => 'Brand integration',
        DealType.overseas => 'Overseas theatrical',
      };
  String get shortLabel => switch (this) {
        DealType.ott => 'OTT',
        DealType.satellite => 'Satellite',
        DealType.music => 'Music',
        DealType.dubbing => 'Dubbing',
        DealType.brand => 'Brand',
        DealType.overseas => 'Overseas',
      };
}

enum DealStatus { negotiating, signed, advancePaid, delivered, completed }

extension DealStatusX on DealStatus {
  String get label => switch (this) {
        DealStatus.negotiating => 'Negotiating',
        DealStatus.signed => 'Signed',
        DealStatus.advancePaid => 'Advance paid',
        DealStatus.delivered => 'Delivered',
        DealStatus.completed => 'Completed',
      };
}

class RevenueDeal {
  final String id;
  final DealType type;
  final String partyName;
  final double dealValue;
  final double advancePct;
  final double advanceAmount;
  final bool advanceReceived;
  final DateTime? advanceDate;
  final String? territory;
  final String? notes;
  final DealStatus status;

  const RevenueDeal({
    required this.id,
    required this.type,
    required this.partyName,
    required this.dealValue,
    this.advancePct = 0,
    this.advanceAmount = 0,
    this.advanceReceived = false,
    this.advanceDate,
    this.territory,
    this.notes,
    required this.status,
  });

  double get received => advanceReceived ? advanceAmount : 0;
  double get pending => dealValue - received;
}

enum Territory {
  apTs,
  karnataka,
  tamilNadu,
  kerala,
  maharashtra,
  delhiUp,
  restIndia,
  usa,
  uk,
  australia,
  gulf,
}

extension TerritoryX on Territory {
  String get label => switch (this) {
        Territory.apTs => 'AP + TS',
        Territory.karnataka => 'Karnataka',
        Territory.tamilNadu => 'Tamil Nadu',
        Territory.kerala => 'Kerala',
        Territory.maharashtra => 'Maharashtra',
        Territory.delhiUp => 'Delhi + UP',
        Territory.restIndia => 'Rest of India',
        Territory.usa => 'USA',
        Territory.uk => 'UK',
        Territory.australia => 'Australia / NZ',
        Territory.gulf => 'Gulf',
      };
  String get flag => switch (this) {
        Territory.apTs => '🇮🇳',
        Territory.karnataka => '🇮🇳',
        Territory.tamilNadu => '🇮🇳',
        Territory.kerala => '🇮🇳',
        Territory.maharashtra => '🇮🇳',
        Territory.delhiUp => '🇮🇳',
        Territory.restIndia => '🇮🇳',
        Territory.usa => '🇺🇸',
        Territory.uk => '🇬🇧',
        Territory.australia => '🇦🇺',
        Territory.gulf => '🇦🇪',
      };
  bool get isOverseas => switch (this) {
        Territory.usa || Territory.uk || Territory.australia || Territory.gulf =>
          true,
        _ => false,
      };
}

class TerritoryDistribution {
  final Territory territory;
  final String distributorName;
  final String? contactName;
  final String? contactPhone;
  final double mgAmount;
  final double advancePaid;
  final double exhibitorSharePct;
  final List<BoxOfficeWeek> weeks;

  const TerritoryDistribution({
    required this.territory,
    required this.distributorName,
    this.contactName,
    this.contactPhone,
    required this.mgAmount,
    this.advancePaid = 0,
    this.exhibitorSharePct = 50,
    this.weeks = const [],
  });

  double get totalGross =>
      weeks.fold(0.0, (s, w) => s + w.gross);
  double get totalNett =>
      weeks.fold(0.0, (s, w) => s + w.nett);
  double get totalProducerShare =>
      weeks.fold(0.0, (s, w) => s + w.producerShare);
  double get balanceDue => mgAmount - advancePaid;

  /// Overage: amount producer would earn beyond MG.
  double get overage =>
      totalProducerShare > mgAmount ? totalProducerShare - mgAmount : 0;
}

class BoxOfficeWeek {
  final int weekNumber;
  final DateTime collectionDate;
  final double gross;
  final double exhibitorShare;
  final double nett;
  final double producerShare;

  const BoxOfficeWeek({
    required this.weekNumber,
    required this.collectionDate,
    required this.gross,
    required this.exhibitorShare,
    required this.nett,
    required this.producerShare,
  });
}

class InvestorShare {
  final String id;
  final String name;
  final double investmentAmount;
  final double sharePct;
  final String? email;

  const InvestorShare({
    required this.id,
    required this.name,
    required this.investmentAmount,
    required this.sharePct,
    this.email,
  });
}

class ProductionCosts {
  final double production;
  final double marketing;
  final double distribution;

  const ProductionCosts({
    required this.production,
    required this.marketing,
    required this.distribution,
  });

  double get total => production + marketing + distribution;
}

class RevenueTimelinePoint {
  final DateTime date;
  final String label;
  final double cumulativeRevenue;

  const RevenueTimelinePoint({
    required this.date,
    required this.label,
    required this.cumulativeRevenue,
  });
}

class RevenueSnapshot {
  final ProductionCosts costs;
  final List<RevenueDeal> deals;
  final List<TerritoryDistribution> territories;
  final List<InvestorShare> investors;
  final List<RevenueTimelinePoint> timeline;

  const RevenueSnapshot({
    required this.costs,
    required this.deals,
    required this.territories,
    required this.investors,
    required this.timeline,
  });

  double get preSalesReceived =>
      deals.fold(0.0, (s, d) => s + d.received);
  double get preSalesContracted =>
      deals.fold(0.0, (s, d) => s + d.dealValue);
  double get boxOfficeShare =>
      territories.fold(0.0, (s, t) => s + t.totalProducerShare);
  double get totalRevenue => preSalesReceived + boxOfficeShare;

  double get recoveryRatio => costs.total == 0
      ? 0
      : (totalRevenue / costs.total).clamp(0, 5);
  double get remainingToBreakeven =>
      (costs.total - totalRevenue).clamp(0, double.infinity);

  Map<DealType, double> get preSalesByType {
    final m = <DealType, double>{};
    for (final d in deals) {
      m[d.type] = (m[d.type] ?? 0) + d.dealValue;
    }
    return m;
  }
}
