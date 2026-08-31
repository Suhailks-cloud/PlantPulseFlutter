import 'dart:convert';

import 'package:hive/hive.dart';
import '../../../core/exceptions/api_exception.dart';
import '../../../core/local/token_storage.dart';
import '../../auth/domain/auth_models.dart';
import '../../garden/domain/garden_models.dart';
import '../../marketplace/domain/marketplace_models.dart';
import '../domain/dashboard_models.dart';
import '../domain/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl({required this.tokenStorage})
      : _userPlantsBox = Hive.box<UserPlantModel>('user_plants'),
        _careTasksBox = Hive.box<CareTaskModel>('care_tasks'),
        _listingsBox = Hive.box<ListingModel>('listings'),
        _messagesBox = Hive.box<MessageModel>('messages');

  final TokenStorage tokenStorage;
  final Box<UserPlantModel> _userPlantsBox;
  final Box<CareTaskModel> _careTasksBox;
  final Box<ListingModel> _listingsBox;
  final Box<MessageModel> _messagesBox;

  @override
  Future<DashboardSummary> fetchDashboardSummary(
      {bool forceRefresh = false}) async {
    final currentUser = await _currentUser();
    final ownedPlantIds = _userPlantsBox.values
        .where((plant) => plant.ownerId == currentUser.id)
        .map((plant) => plant.id)
        .toSet();

    final totalPlants = ownedPlantIds.length;
    final upcomingTasks = _careTasksBox.values.where((task) {
      final nextDue = task.nextDueDate;
      return ownedPlantIds.contains(task.userPlantId) &&
          nextDue != null &&
          nextDue.isBefore(DateTime.now().add(const Duration(days: 1)));
    }).length;
    final marketplaceListings = _listingsBox.length;

    final activeConversations = _messagesBox.values
        .where((message) =>
            message.senderId == currentUser.id ||
            message.recipientId == currentUser.id)
        .map((message) => message.conversationId ?? message.senderId)
        .toSet()
        .length;

    return DashboardSummary(
      totalPlants: totalPlants,
      upcomingTasks: upcomingTasks,
      activeConversations: activeConversations,
      marketplaceListings: marketplaceListings,
    );
  }

  Future<User> _currentUser() async {
    final userJson = await tokenStorage.userJson;
    if (userJson == null) {
      throw ApiException('Please sign in first.');
    }
    return User.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
  }
}
