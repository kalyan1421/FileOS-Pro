import 'dashboard_models.dart';

abstract class DashboardRepository {
  Future<DashboardSnapshot> getSnapshot();
  Stream<DashboardSnapshot> watchSnapshot();
  Future<void> approvePurchaseOrder(String poId, {String? note});
  Future<void> rejectPurchaseOrder(String poId, {required String note});
}
