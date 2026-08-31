import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../core/repositories/repository_cache.dart';
import '../domain/plants_models.dart';
import '../domain/plants_repository.dart';

final plantIdentificationProvider = AsyncNotifierProvider<
    PlantIdentificationNotifier, PlantIdentificationResult?>(
  () => PlantIdentificationNotifier(),
  name: 'PlantIdentificationProvider',
);

final plantProfileProvider =
    AsyncNotifierProvider.family<PlantProfileNotifier, PlantModel?, String>(
  () => PlantProfileNotifier(),
  name: 'PlantProfileProvider',
);

final plantSearchProvider =
    AsyncNotifierProvider<PlantSearchNotifier, List<PlantModel>>(
  () => PlantSearchNotifier(),
  name: 'PlantSearchProvider',
);

class PlantIdentificationNotifier
    extends AsyncNotifier<PlantIdentificationResult?> {
  PlantsRepository get _repository => ref.read(plantsRepositoryProvider);

  @override
  Future<PlantIdentificationResult?> build() async {
    return null;
  }

  Future<PlantIdentificationResult?> identify(XFile image) async {
    state = const AsyncValue.loading();
    try {
      final result = await _repository.identifyPlant(image);
      state = AsyncValue.data(result);
      return result;
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }
}

class PlantProfileNotifier extends FamilyAsyncNotifier<PlantModel?, String> {
  PlantsRepository get _repository => ref.read(plantsRepositoryProvider);

  @override
  Future<PlantModel?> build(String plantId) async {
    return await _repository.fetchPlantProfile(plantId);
  }

  Future<void> refresh(String plantId) async {
    state = const AsyncValue.loading();
    state = AsyncValue.data(await _repository.fetchPlantProfile(plantId));
  }
}

class PlantSearchNotifier extends AsyncNotifier<List<PlantModel>> {
  final RepositoryCache<List<PlantModel>> _cache = RepositoryCache();
  PlantsRepository get _repository => ref.read(plantsRepositoryProvider);

  @override
  Future<List<PlantModel>> build() async {
    return _cache.getCached(() => _repository.searchPlants(''));
  }

  Future<void> search(String query, {bool forceRefresh = false}) async {
    state = const AsyncValue.loading();
    state = AsyncValue.data(
      await _cache.getCached(
        () => _repository.searchPlants(query, forceRefresh: forceRefresh),
        forceRefresh: forceRefresh,
      ),
    );
  }
}
