import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/repository_providers.dart';
import '../../auth/application/auth_provider.dart';
import '../domain/garden_models.dart';
import '../domain/garden_repository.dart';

final gardenPlantsProvider =
    AsyncNotifierProvider<GardenPlantsNotifier, List<UserPlantModel>>(
  () => GardenPlantsNotifier(),
  name: 'GardenPlantsProvider',
);

final gardenCareTasksProvider =
    AsyncNotifierProvider<GardenCareTasksNotifier, List<CareTaskModel>>(
  () => GardenCareTasksNotifier(),
  name: 'GardenCareTasksProvider',
);

final gardenPlantDetailProvider = AsyncNotifierProvider.family<
    GardenPlantDetailNotifier, UserPlantModel?, String>(
  () => GardenPlantDetailNotifier(),
  name: 'GardenPlantDetailProvider',
);

class GardenPlantsNotifier extends AsyncNotifier<List<UserPlantModel>> {
  GardenRepository get _repository => ref.read(gardenRepositoryProvider);

  @override
  Future<List<UserPlantModel>> build() async {
    ref.watch(authProvider);
    return _repository.fetchUserPlants();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state =
        AsyncValue.data(await _repository.fetchUserPlants(forceRefresh: true));
  }

  Future<void> addPlant(
      {required String plantId,
      required String nickname,
      String? imageUrl}) async {
    state = const AsyncValue.loading();
    try {
      await _repository.addUserPlant(
          plantId: plantId, nickname: nickname, imageUrl: imageUrl);
      ref.invalidate(gardenCareTasksProvider);
      state = AsyncValue.data(
          await _repository.fetchUserPlants(forceRefresh: true));
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> deletePlant(String plantId) async {
    state = const AsyncValue.loading();
    try {
      await _repository.deleteUserPlant(plantId);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    } finally {
      ref.invalidate(gardenCareTasksProvider);
      state = AsyncValue.data(
          await _repository.fetchUserPlants(forceRefresh: true));
    }
  }
}

class GardenCareTasksNotifier extends AsyncNotifier<List<CareTaskModel>> {
  GardenRepository get _repository => ref.read(gardenRepositoryProvider);

  @override
  Future<List<CareTaskModel>> build() async {
    ref.watch(authProvider);
    return _repository.fetchCareTasks();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state =
        AsyncValue.data(await _repository.fetchCareTasks(forceRefresh: true));
  }

  Future<void> addTask({
    required String userPlantId,
    required String taskType,
    required int frequencyDays,
    required DateTime dueDate,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _repository.addCareTask(
        userPlantId: userPlantId,
        taskType: taskType,
        frequencyDays: frequencyDays,
        dueDate: dueDate,
      );
      state =
          AsyncValue.data(await _repository.fetchCareTasks(forceRefresh: true));
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> completeTask(CareTaskModel task) async {
    state = const AsyncValue.loading();
    try {
      final completedAt = DateTime.now();
      await _repository.updateCareTask(
        taskId: task.id,
        updates: {
          'last_performed': completedAt.toIso8601String(),
          'next_due_date': completedAt
              .add(Duration(days: task.frequencyDays))
              .toIso8601String(),
        },
      );
      state =
          AsyncValue.data(await _repository.fetchCareTasks(forceRefresh: true));
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }
}

class GardenPlantDetailNotifier
    extends FamilyAsyncNotifier<UserPlantModel?, String> {
  GardenRepository get _repository => ref.read(gardenRepositoryProvider);

  @override
  Future<UserPlantModel?> build(String plantId) async {
    ref.watch(authProvider);
    return await _repository.fetchUserPlantDetail(plantId);
  }

  Future<void> refresh(String plantId) async {
    state = const AsyncValue.loading();
    state = AsyncValue.data(await _repository.fetchUserPlantDetail(plantId));
  }
}
