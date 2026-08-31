import 'package:image_picker/image_picker.dart';

import 'plants_models.dart';

abstract class PlantsRepository {
  Future<PlantIdentificationResult> identifyPlant(XFile image);
  Future<PlantModel> fetchPlantProfile(String plantId);
  Future<List<PlantModel>> searchPlants(String query,
      {bool forceRefresh = false});
}
