// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plants_models.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PlantModelAdapter extends TypeAdapter<PlantModel> {
  @override
  final int typeId = 5;

  @override
  PlantModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PlantModel(
      id: fields[0] as String,
      name: fields[1] as String,
      commonName: fields[2] as String,
      scientificName: fields[3] as String,
      description: fields[4] as String,
      plantType: fields[5] as String,
      imageUrl: fields[6] as String,
      lightNeeds: fields[7] as String,
      waterNeeds: fields[8] as String,
      difficulty: fields[9] as String,
      soilNeeds: fields[10] as String,
      humidityNeeds: fields[11] as String,
      cleaningTips: fields[12] as String,
      fertilizerTips: fields[13] as String,
      isIndoor: fields[14] as bool,
      isMedicinal: fields[15] as bool,
      isPoisonous: fields[16] as bool,
      toxicityDetails: fields[17] as String,
      propagationMethods: fields[18] as String,
      careTips: fields[19] as String,
    );
  }

  @override
  void write(BinaryWriter writer, PlantModel obj) {
    writer
      ..writeByte(20)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.commonName)
      ..writeByte(3)
      ..write(obj.scientificName)
      ..writeByte(4)
      ..write(obj.description)
      ..writeByte(5)
      ..write(obj.plantType)
      ..writeByte(6)
      ..write(obj.imageUrl)
      ..writeByte(7)
      ..write(obj.lightNeeds)
      ..writeByte(8)
      ..write(obj.waterNeeds)
      ..writeByte(9)
      ..write(obj.difficulty)
      ..writeByte(10)
      ..write(obj.soilNeeds)
      ..writeByte(11)
      ..write(obj.humidityNeeds)
      ..writeByte(12)
      ..write(obj.cleaningTips)
      ..writeByte(13)
      ..write(obj.fertilizerTips)
      ..writeByte(14)
      ..write(obj.isIndoor)
      ..writeByte(15)
      ..write(obj.isMedicinal)
      ..writeByte(16)
      ..write(obj.isPoisonous)
      ..writeByte(17)
      ..write(obj.toxicityDetails)
      ..writeByte(18)
      ..write(obj.propagationMethods)
      ..writeByte(19)
      ..write(obj.careTips);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlantModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
