import '../domain/revenue_models.dart';

class RevenueMockData {
  RevenueMockData._();

  static const _costs = ProductionCosts(
    production: 85000000,   // ₹8.5Cr
    marketing: 25000000,    // ₹2.5Cr
    distribution: 10000000, // ₹1Cr
  );

  static List<RevenueDeal> _deals() => [
        RevenueDeal(
          id: 'deal-ott-1',
          type: DealType.ott,
          partyName: 'Netflix',
          dealValue: 60000000,
          advancePct: 40,
          advanceAmount: 24000000,
          advanceReceived: true,
          advanceDate: DateTime.now().subtract(const Duration(days: 60)),
          territory: 'India + Worldwide',
          notes: '6-month premiere window, 5-year exclusivity',
          status: DealStatus.advancePaid,
        ),
        RevenueDeal(
          id: 'deal-sat-1',
          type: DealType.satellite,
          partyName: 'Star Maa',
          dealValue: 35000000,
          advancePct: 50,
          advanceAmount: 17500000,
          advanceReceived: true,
          advanceDate: DateTime.now().subtract(const Duration(days: 90)),
          territory: 'AP + TS',
          notes: 'First telecast 30 days post-theatrical, 8 repeats',
          status: DealStatus.advancePaid,
        ),
        RevenueDeal(
          id: 'deal-mus-1',
          type: DealType.music,
          partyName: 'Lahari Music',
          dealValue: 12000000,
          advancePct: 100,
          advanceAmount: 12000000,
          advanceReceived: true,
          advanceDate: DateTime.now().subtract(const Duration(days: 30)),
          notes: 'Outright sale + 15% quarterly royalty split',
          status: DealStatus.completed,
        ),
        const RevenueDeal(
          id: 'deal-dub-1',
          type: DealType.dubbing,
          partyName: 'Sony Pictures',
          dealValue: 8500000,
          advancePct: 25,
          advanceAmount: 2125000,
          advanceReceived: false,
          territory: 'Hindi dubbed',
          notes: 'Delivery within 45 days of theatrical release',
          status: DealStatus.signed,
        ),
        RevenueDeal(
          id: 'deal-dub-2',
          type: DealType.dubbing,
          partyName: 'Aha Tamil',
          dealValue: 4500000,
          advancePct: 30,
          advanceAmount: 1350000,
          advanceReceived: true,
          advanceDate: DateTime.now().subtract(const Duration(days: 15)),
          territory: 'Tamil dubbed',
          status: DealStatus.advancePaid,
        ),
        RevenueDeal(
          id: 'deal-brand-1',
          type: DealType.brand,
          partyName: 'KTM (Hero MotoCorp)',
          dealValue: 4500000,
          advancePct: 50,
          advanceAmount: 2250000,
          advanceReceived: true,
          advanceDate: DateTime.now().subtract(const Duration(days: 20)),
          notes: 'Hero ride sequence in Sc 38 + climax chase',
          status: DealStatus.advancePaid,
        ),
        RevenueDeal(
          id: 'deal-brand-2',
          type: DealType.brand,
          partyName: 'Thums Up',
          dealValue: 2200000,
          advancePct: 100,
          advanceAmount: 2200000,
          advanceReceived: true,
          advanceDate: DateTime.now().subtract(const Duration(days: 10)),
          notes: 'Wedding sequence brand placement',
          status: DealStatus.completed,
        ),
        const RevenueDeal(
          id: 'deal-os-1',
          type: DealType.overseas,
          partyName: 'FunAsia (USA)',
          dealValue: 6000000,
          advancePct: 30,
          advanceAmount: 1800000,
          advanceReceived: false,
          territory: 'USA',
          status: DealStatus.negotiating,
        ),
      ];

  static List<TerritoryDistribution> _territories() => [
        const TerritoryDistribution(
          territory: Territory.apTs,
          distributorName: 'Sri Venkateswara Creations',
          contactName: 'Naga Vamsi',
          contactPhone: '+91 98765 11111',
          mgAmount: 32000000,
          advancePaid: 16000000,
          exhibitorSharePct: 55,
          weeks: [],
        ),
        const TerritoryDistribution(
          territory: Territory.karnataka,
          distributorName: 'KRG Studios',
          contactName: 'Karthik Gowda',
          contactPhone: '+91 98765 22222',
          mgAmount: 8500000,
          advancePaid: 4250000,
          exhibitorSharePct: 52,
        ),
        const TerritoryDistribution(
          territory: Territory.tamilNadu,
          distributorName: 'Red Giant Movies',
          contactName: 'Udhayanidhi',
          mgAmount: 6500000,
          advancePaid: 3250000,
          exhibitorSharePct: 50,
        ),
        const TerritoryDistribution(
          territory: Territory.kerala,
          distributorName: 'Phars Film',
          mgAmount: 3200000,
          advancePaid: 1600000,
          exhibitorSharePct: 48,
        ),
        const TerritoryDistribution(
          territory: Territory.maharashtra,
          distributorName: 'AA Films',
          mgAmount: 4500000,
          advancePaid: 2250000,
          exhibitorSharePct: 52,
        ),
        const TerritoryDistribution(
          territory: Territory.usa,
          distributorName: 'CineGalaxy',
          mgAmount: 5500000,
          advancePaid: 1650000,
          exhibitorSharePct: 60,
        ),
        const TerritoryDistribution(
          territory: Territory.uk,
          distributorName: 'Cinestaan',
          mgAmount: 1800000,
          advancePaid: 540000,
          exhibitorSharePct: 60,
        ),
        const TerritoryDistribution(
          territory: Territory.gulf,
          distributorName: 'Phars Films Gulf',
          mgAmount: 2200000,
          advancePaid: 660000,
          exhibitorSharePct: 60,
        ),
      ];

  static List<InvestorShare> _investors() => const [
        InvestorShare(
          id: 'inv-1',
          name: 'AMARA Productions (in-house)',
          investmentAmount: 35000000,
          sharePct: 41.18,
          email: 'producer@amaraprod.in',
        ),
        InvestorShare(
          id: 'inv-2',
          name: 'KVN Productions',
          investmentAmount: 30000000,
          sharePct: 35.29,
          email: 'finance@kvnprod.in',
        ),
        InvestorShare(
          id: 'inv-3',
          name: 'Annapurna Studios (equity)',
          investmentAmount: 12000000,
          sharePct: 14.12,
        ),
        InvestorShare(
          id: 'inv-4',
          name: 'Private financier — Mr. Reddy',
          investmentAmount: 8000000,
          sharePct: 9.41,
        ),
      ];

  static List<RevenueTimelinePoint> _timeline() {
    final now = DateTime.now();
    return [
      RevenueTimelinePoint(
        date: now.subtract(const Duration(days: 90)),
        label: 'Star Maa satellite advance',
        cumulativeRevenue: 17500000,
      ),
      RevenueTimelinePoint(
        date: now.subtract(const Duration(days: 60)),
        label: 'Netflix OTT advance',
        cumulativeRevenue: 41500000,
      ),
      RevenueTimelinePoint(
        date: now.subtract(const Duration(days: 30)),
        label: 'Lahari music outright',
        cumulativeRevenue: 53500000,
      ),
      RevenueTimelinePoint(
        date: now.subtract(const Duration(days: 20)),
        label: 'KTM brand integration',
        cumulativeRevenue: 55750000,
      ),
      RevenueTimelinePoint(
        date: now.subtract(const Duration(days: 15)),
        label: 'Aha Tamil dubbing advance',
        cumulativeRevenue: 57100000,
      ),
      RevenueTimelinePoint(
        date: now.subtract(const Duration(days: 10)),
        label: 'Thums Up placement',
        cumulativeRevenue: 59300000,
      ),
      RevenueTimelinePoint(
        date: now,
        label: 'Today',
        cumulativeRevenue: 59300000 + 24875000,
      ),
    ];
  }

  static RevenueSnapshot build() => RevenueSnapshot(
        costs: _costs,
        deals: _deals(),
        territories: _territories(),
        investors: _investors(),
        timeline: _timeline(),
      );
}
