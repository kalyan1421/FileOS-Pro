import 'dart:async';

import '../../../core/services/supabase_service.dart';
import '../domain/dashboard_models.dart';
import '../domain/dashboard_repository.dart';
import 'dashboard_mock_data.dart';

/// Dashboard repository.
///
/// In Phase 2 we ship the mock implementation. When Supabase is configured
/// (Phase 3 onwards), the same interface is satisfied by hitting `budget_heads`,
/// `purchase_orders`, `shoot_days`, etc.
class DashboardRepositoryImpl implements DashboardRepository {
  @override
  Future<DashboardSnapshot> getSnapshot() async {
    if (!SupabaseService.isInitialized) {
      // Tiny delay to simulate async load — keeps the loading state visible
      // long enough for users to confirm the spinner renders.
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return DashboardMockData.build();
    }
    // TODO(phase-3): assemble real snapshot from Supabase tables.
    return DashboardMockData.build();
  }

  @override
  Stream<DashboardSnapshot> watchSnapshot() async* {
    yield await getSnapshot();
    // TODO(phase-3): subscribe to Supabase Realtime on budget_heads,
    // purchase_orders, call_sheet_receipts and re-emit on change.
  }

  @override
  Future<void> approvePurchaseOrder(String poId, {String? note}) async {
    if (!SupabaseService.isInitialized) return;
    // TODO(phase-3): UPDATE purchase_orders SET status = 'approved' ...
  }

  @override
  Future<void> rejectPurchaseOrder(String poId, {required String note}) async {
    if (!SupabaseService.isInitialized) return;
    // TODO(phase-3): UPDATE purchase_orders SET status = 'rejected' ...
  }
}
