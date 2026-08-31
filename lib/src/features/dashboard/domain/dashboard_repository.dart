import 'dashboard_models.dart';

abstract class DashboardRepository {
  Future<DashboardSummary> fetchDashboardSummary({bool forceRefresh = false});
}
