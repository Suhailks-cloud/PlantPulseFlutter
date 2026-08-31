import 'package:hive_flutter/hive_flutter.dart';
import '../../features/garden/domain/garden_models.dart';
import '../../features/marketplace/domain/marketplace_models.dart';
import '../../features/plants/domain/plants_models.dart';

class HiveService {
  static Future<void> init() async {
    await Hive.initFlutter('plantpulse_hive_db');

    // Register Adapters
    Hive.registerAdapter(UserPlantModelAdapter());
    Hive.registerAdapter(CareTaskModelAdapter());
    Hive.registerAdapter(CareLogModelAdapter());
    Hive.registerAdapter(ListingModelAdapter());
    Hive.registerAdapter(MessageModelAdapter());
    Hive.registerAdapter(PlantModelAdapter());

    // Open Boxes
    await Hive.openBox<UserPlantModel>('user_plants');
    await Hive.openBox<CareTaskModel>('care_tasks');
    await Hive.openBox<CareLogModel>('care_logs');
    await Hive.openBox<ListingModel>('listings');
    await Hive.openBox<MessageModel>('messages');
    await Hive.openBox<PlantModel>('plants_library');
    await Hive.openBox<String>('auth_session');
    await Hive.openBox('auth_accounts');
    await Hive.openBox('auth_otp_sessions');

    await _removeDemoMarketplaceListings();
  }

  static Future<void> _removeDemoMarketplaceListings() async {
    final listingsBox = Hive.box<ListingModel>('listings');
    for (final id in ['seller_monstera_1', 'seller_snake_1']) {
      await listingsBox.delete(id);
    }
  }
}
