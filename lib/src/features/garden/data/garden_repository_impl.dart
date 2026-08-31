import 'dart:convert';

import 'package:hive/hive.dart';
import '../../../core/exceptions/api_exception.dart';
import '../../../core/local/token_storage.dart';
import '../../auth/domain/auth_models.dart';
import '../domain/garden_models.dart';
import '../domain/garden_repository.dart';

class GardenRepositoryImpl implements GardenRepository {
  GardenRepositoryImpl({required this.tokenStorage})
      : _userPlantsBox = Hive.box<UserPlantModel>('user_plants'),
        _careTasksBox = Hive.box<CareTaskModel>('care_tasks');

  final TokenStorage tokenStorage;
  final Box<UserPlantModel> _userPlantsBox;
  final Box<CareTaskModel> _careTasksBox;

  @override
  Future<List<UserPlantModel>> fetchUserPlants(
      {bool forceRefresh = false}) async {
    final currentUser = await _currentUser();
    return _userPlantsBox.values
        .where((plant) => plant.ownerId == currentUser.id)
        .toList();
  }

  @override
  Future<List<CareTaskModel>> fetchCareTasks(
      {bool forceRefresh = false}) async {
    final currentUser = await _currentUser();
    final ownedPlantIds = _userPlantsBox.values
        .where((plant) => plant.ownerId == currentUser.id)
        .map((plant) => plant.id)
        .toSet();
    return _careTasksBox.values
        .where((task) => ownedPlantIds.contains(task.userPlantId))
        .toList();
  }

  @override
  Future<UserPlantModel> fetchUserPlantDetail(String plantId) async {
    final currentUser = await _currentUser();
    final plant = _userPlantsBox.get(plantId);
    if (plant == null || plant.ownerId != currentUser.id) {
      throw ApiException('Plant not found in your garden.');
    }
    return plant;
  }

  @override
  Future<void> addUserPlant(
      {required String plantId,
      required String nickname,
      String? imageUrl}) async {
    final currentUser = await _currentUser();
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final newPlant = UserPlantModel(
      id: id,
      nickname: nickname,
      plantId: plantId,
      imageUrl: imageUrl,
      notes: '',
      dateAdded: DateTime.now(),
      ownerId: currentUser.id,
    );
    await _userPlantsBox.put(id, newPlant);

    // Auto-create a watering task
    final taskId = '${id}_water';
    final task = CareTaskModel(
      id: taskId,
      userPlantId: id,
      taskType: 'WATER',
      frequencyDays: 7,
      nextDueDate: DateTime.now().add(const Duration(days: 7)),
    );
    await _careTasksBox.put(taskId, task);
  }

  @override
  Future<void> updateCareTask(
      {required String taskId, required Map<String, dynamic> updates}) async {
    final task = _careTasksBox.get(taskId);
    if (task != null) {
      await _ensureOwnsUserPlant(task.userPlantId);
      final updatedTask = CareTaskModel(
        id: task.id,
        userPlantId: task.userPlantId,
        taskType: updates['task_type'] ?? task.taskType,
        frequencyDays: updates['frequency_days'] ?? task.frequencyDays,
        lastPerformed: updates['last_performed'] != null
            ? DateTime.parse(updates['last_performed'])
            : task.lastPerformed,
        nextDueDate: updates['next_due_date'] != null
            ? DateTime.parse(updates['next_due_date'])
            : task.nextDueDate,
      );
      await _careTasksBox.put(taskId, updatedTask);
    }
  }

  @override
  Future<void> deleteUserPlant(String plantId) async {
    await _ensureOwnsUserPlant(plantId);
    await _userPlantsBox.delete(plantId);
    final relatedTaskIds = _careTasksBox.values
        .where((t) => t.userPlantId == plantId)
        .map((t) => t.id)
        .toList();
    for (final taskId in relatedTaskIds) {
      await _careTasksBox.delete(taskId);
    }
  }

  @override
  Future<void> addCareTask({
    required String userPlantId,
    required String taskType,
    required int frequencyDays,
    required DateTime dueDate,
  }) async {
    await _ensureOwnsUserPlant(userPlantId);
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final task = CareTaskModel(
      id: id,
      userPlantId: userPlantId,
      taskType: taskType,
      frequencyDays: frequencyDays,
      nextDueDate: dueDate,
    );
    await _careTasksBox.put(id, task);
  }

  Future<User> _currentUser() async {
    final userJson = await tokenStorage.userJson;
    if (userJson == null) {
      throw ApiException('Please sign in first.');
    }
    return User.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
  }

  Future<void> _ensureOwnsUserPlant(String userPlantId) async {
    final currentUser = await _currentUser();
    final plant = _userPlantsBox.get(userPlantId);
    if (plant == null || plant.ownerId != currentUser.id) {
      throw ApiException('This plant is not in your garden.');
    }
  }
}
