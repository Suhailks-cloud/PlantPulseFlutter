import 'package:hive/hive.dart';

part 'plants_models.g.dart';

@HiveType(typeId: 5)
class PlantModel extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String commonName;
  @HiveField(3)
  final String scientificName;
  @HiveField(4)
  final String description;
  @HiveField(5)
  final String plantType;
  @HiveField(6)
  final String imageUrl;
  @HiveField(7)
  final String lightNeeds;
  @HiveField(8)
  final String waterNeeds;
  @HiveField(9)
  final String difficulty;
  @HiveField(10)
  final String soilNeeds;
  @HiveField(11)
  final String humidityNeeds;
  @HiveField(12)
  final String cleaningTips;
  @HiveField(13)
  final String fertilizerTips;
  @HiveField(14)
  final bool isIndoor;
  @HiveField(15)
  final bool isMedicinal;
  @HiveField(16)
  final bool isPoisonous;
  @HiveField(17)
  final String toxicityDetails;
  @HiveField(18)
  final String propagationMethods;
  @HiveField(19)
  final String careTips;

  PlantModel({
    required this.id,
    required this.name,
    required this.commonName,
    required this.scientificName,
    required this.description,
    required this.plantType,
    required this.imageUrl,
    required this.lightNeeds,
    required this.waterNeeds,
    required this.difficulty,
    required this.soilNeeds,
    required this.humidityNeeds,
    required this.cleaningTips,
    required this.fertilizerTips,
    required this.isIndoor,
    required this.isMedicinal,
    required this.isPoisonous,
    required this.toxicityDetails,
    required this.propagationMethods,
    required this.careTips,
  });

  factory PlantModel.fromJson(Map<String, dynamic> json) {
    return PlantModel(
      id: json['id'].toString(),
      name: json['name'] as String? ?? '',
      commonName: json['common_name'] as String? ?? '',
      scientificName: json['scientific_name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      plantType: json['plant_type'] as String? ?? '',
      imageUrl: json['image'] as String? ?? '', // Django uses 'image'
      lightNeeds: json['light_needs'] as String? ?? '',
      waterNeeds: json['water_needs'] as String? ?? '',
      difficulty: json['difficulty'] as String? ?? '',
      soilNeeds: json['soil_needs'] as String? ?? '',
      humidityNeeds: json['humidity_needs'] as String? ?? '',
      cleaningTips: json['cleaning_tips'] as String? ?? '',
      fertilizerTips: json['fertilizer_tips'] as String? ?? '',
      isIndoor: json['is_indoor'] as bool? ?? true,
      isMedicinal: json['is_medicinal'] as bool? ?? false,
      isPoisonous: json['is_poisonous'] as bool? ?? false,
      toxicityDetails: json['toxicity_details'] as String? ?? '',
      propagationMethods: json['propagation_methods'] as String? ?? '',
      careTips: json['care_tips'] as String? ?? '',
    );
  }
}

class PlantIdentificationResult {
  final String id;
  final String name;
  final String confidence;
  final String imageUrl;
  final String keyCareTip;

  PlantIdentificationResult({
    required this.id,
    required this.name,
    required this.confidence,
    required this.imageUrl,
    required this.keyCareTip,
  });

  factory PlantIdentificationResult.fromJson(Map<String, dynamic> json) {
    return PlantIdentificationResult(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      confidence: json['confidence']?.toString() ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      keyCareTip: json['key_care_tip'] as String? ?? '',
    );
  }
}
