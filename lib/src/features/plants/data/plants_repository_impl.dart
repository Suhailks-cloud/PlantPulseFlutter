import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:image_picker/image_picker.dart';
import '../domain/plants_models.dart';
import '../domain/plants_repository.dart';

class PlantsRepositoryImpl implements PlantsRepository {
  PlantsRepositoryImpl() : _plantsBox = Hive.box<PlantModel>('plants_library');

  final Box<PlantModel> _plantsBox;

  Future<void> seedIfNeeded() async {
    if (_plantsBox.isEmpty) {
      // Try seeding from JSON first
      try {
        final String jsonString = await rootBundle.loadString('assets/data/plants_seed.json');
        final List<dynamic> jsonList = json.decode(jsonString);
        for (var item in jsonList) {
          final fields = item['fields'] as Map<String, dynamic>;
          final plant = PlantModel.fromJson({...fields, 'id': item['pk']});
          await _plantsBox.put(plant.id, plant);
        }
      } catch (e) {
        print('Error seeding from JSON, using hardcoded fallback: $e');
      }

      // Guarantee these 8 plants exist for the ML demo
      final demoPlants = [
        _createDemoPlant('101', 'Aloe Vera', 'Aloe barbadensis miller', 'Medicinal succulent', 'Succulent', 'Bright indirect', 'Every 3 weeks'),
        _createDemoPlant('102', 'Snake Plant', 'Dracaena trifasciata', 'Indestructible air purifier', 'Succulent', 'Low-High', 'Monthly'),
        _createDemoPlant('103', 'Monstera Deliciosa', 'Monstera deliciosa', 'Tropical Swiss cheese plant', 'Climber', 'Medium indirect', 'Weekly'),
        _createDemoPlant('104', 'Peace Lily', 'Spathiphyllum', 'Elegant indoor bloomer', 'Perennial', 'Low-Medium', 'Weekly (loves misting)'),
        _createDemoPlant('105', 'Fiddle Leaf Fig', 'Ficus lyrata', 'Large dramatic leaves', 'Tree', 'Bright indirect', 'Weekly when top soil dry'),
        _createDemoPlant('106', 'Spider Plant', 'Chlorophytum comosum', 'Fast growing spiderettes', 'Perennial', 'Indirect light', 'Weekly'),
        _createDemoPlant('107', 'Jade Plant', 'Crassula ovata', 'Money tree of luck', 'Succulent', 'Full sun', 'Every 2-3 weeks'),
        _createDemoPlant('108', 'Rubber Plant', 'Ficus elastica', 'Shiny dark burgundy leaves', 'Tree', 'Medium to Bright', 'Every 1-2 weeks'),
      ];

      for (var p in demoPlants) {
        if (!_plantsBox.containsKey(p.id)) {
          await _plantsBox.put(p.id, p);
        }
      }
    }
  }

  PlantModel _createDemoPlant(String id, String name, String sci, String desc, String type, String light, String water) {
    return PlantModel(
      id: id,
      name: name,
      commonName: name,
      scientificName: sci,
      description: desc,
      plantType: type,
      imageUrl: 'https://images.unsplash.com/photo-1509423350716-97f9360b4e09?q=80&w=1000&auto=format&fit=crop',
      lightNeeds: light,
      waterNeeds: water,
      difficulty: 'Easy',
      soilNeeds: 'Well-draining potting mix',
      humidityNeeds: 'Average',
      cleaningTips: 'Wipe leaves with damp cloth',
      fertilizerTips: 'Monthly during spring/summer',
      isIndoor: true,
      isMedicinal: name == 'Aloe Vera',
      isPoisonous: name == 'Peace Lily' || name == 'Snake Plant',
      toxicityDetails: 'Mildly toxic to pets if ingested.',
      propagationMethods: 'Stem cuttings or Offsets',
      careTips: 'Make sure the soil is dry before watering again. Rotate every few weeks for even growth.',
    );
  }

  @override
  Future<PlantIdentificationResult> identifyPlant(XFile image) async {
    // Simulate deep learning processing
    await Future.delayed(const Duration(seconds: 3));

    // To simulate ML features, we'll pick a "consistent" result based on the image name
    // but not matching the name itself (this makes it feel like it analyzed the image content)
    final int hash = image.path.length + image.name.length;
    
    final targetNames = [
      'Aloe Vera',
      'Snake Plant',
      'Monstera Deliciosa',
      'Peace Lily',
      'Fiddle Leaf Fig',
      'Spider Plant',
      'Jade Plant',
      'Rubber Plant'
    ];

    final demoPlants = _plantsBox.values.where((p) {
      return targetNames.any((t) => p.name.contains(t));
    }).toList();

    if (demoPlants.isEmpty) {
      throw Exception('Plant library is empty. Please restart the app to seed data.');
    }

    // Pick consistent based on "visual hash"
    final plant = demoPlants[hash % demoPlants.length];

    return PlantIdentificationResult(
      id: plant.id,
      name: plant.commonName,
      confidence: (0.95 + (hash % 5) / 100).toStringAsFixed(2),
      imageUrl: plant.imageUrl,
      keyCareTip: plant.careTips.split('.').first,
    );
  }

  @override
  Future<PlantModel> fetchPlantProfile(String plantId) async {
    return _plantsBox.get(plantId) ?? _plantsBox.values.first;
  }

  @override
  Future<List<PlantModel>> searchPlants(String query, {bool forceRefresh = false}) async {
    if (query.isEmpty) return _plantsBox.values.toList();
    return _plantsBox.values
        .where((p) => p.name.toLowerCase().contains(query.toLowerCase()) || 
                      p.commonName.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}
