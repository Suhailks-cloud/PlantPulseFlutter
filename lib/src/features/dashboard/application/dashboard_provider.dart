import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/repository_providers.dart';
import '../../auth/application/auth_provider.dart';
import '../domain/dashboard_models.dart';
import '../domain/dashboard_repository.dart';

final dashboardProvider =
    AsyncNotifierProvider<DashboardNotifier, DashboardSummary>(
  () => DashboardNotifier(),
  name: 'DashboardProvider',
);

class DashboardNotifier extends AsyncNotifier<DashboardSummary> {
  DashboardRepository get _repository => ref.read(dashboardRepositoryProvider);

  @override
  Future<DashboardSummary> build() async {
    ref.watch(authProvider);
    return await _repository.fetchDashboardSummary();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = AsyncValue.data(
      await _repository.fetchDashboardSummary(forceRefresh: true),
    );
  }
}
