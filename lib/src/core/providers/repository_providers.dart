import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../local/token_storage.dart';
import '../../features/auth/data/auth_repository_impl.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/dashboard/data/dashboard_repository_impl.dart';
import '../../features/dashboard/domain/dashboard_repository.dart';
import '../../features/garden/data/garden_repository_impl.dart';
import '../../features/garden/domain/garden_repository.dart';
import '../../features/plants/data/plants_repository_impl.dart';
import '../../features/plants/domain/plants_repository.dart';
import '../../features/marketplace/data/marketplace_repository_impl.dart';
import '../../features/marketplace/domain/marketplace_repository.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final tokenStorage = ref.read(tokenStorageProvider);
  return AuthRepositoryImpl(tokenStorage: tokenStorage);
});

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  final tokenStorage = ref.read(tokenStorageProvider);
  return DashboardRepositoryImpl(tokenStorage: tokenStorage);
});

final gardenRepositoryProvider = Provider<GardenRepository>((ref) {
  final tokenStorage = ref.read(tokenStorageProvider);
  return GardenRepositoryImpl(tokenStorage: tokenStorage);
});

final plantsRepositoryProvider = Provider<PlantsRepository>((ref) {
  return PlantsRepositoryImpl();
});

final marketplaceRepositoryProvider = Provider<MarketplaceRepository>((ref) {
  final tokenStorage = ref.read(tokenStorageProvider);
  return MarketplaceRepositoryImpl(tokenStorage: tokenStorage);
});
