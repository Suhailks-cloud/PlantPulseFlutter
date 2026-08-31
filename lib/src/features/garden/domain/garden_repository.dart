import '../domain/garden_models.dart';

abstract class GardenRepository {
  Future<List<UserPlantModel>> fetchUserPlants({bool forceRefresh = false});
  Future<List<CareTaskModel>> fetchCareTasks({bool forceRefresh = false});
  Future<UserPlantModel> fetchUserPlantDetail(String plantId);
  Future<void> addUserPlant({required String plantId, required String nickname, String? imageUrl});
  Future<void> deleteUserPlant(String plantId);
  Future<void> updateCareTask({required String taskId, required Map<String, dynamic> updates});
  Future<void> addCareTask({
    required String userPlantId,
    required String taskType,
    required int frequencyDays,
    required DateTime dueDate,
  });
}
