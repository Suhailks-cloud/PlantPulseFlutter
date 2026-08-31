// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'garden_models.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserPlantModelAdapter extends TypeAdapter<UserPlantModel> {
  @override
  final int typeId = 0;

  @override
  UserPlantModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserPlantModel(
      id: fields[0] as String,
      nickname: fields[1] as String,
      plantId: fields[2] as String?,
      imageUrl: fields[3] as String?,
      notes: fields[4] as String,
      dateAdded: fields[5] as DateTime,
      ownerId: fields[6] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, UserPlantModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.nickname)
      ..writeByte(2)
      ..write(obj.plantId)
      ..writeByte(3)
      ..write(obj.imageUrl)
      ..writeByte(4)
      ..write(obj.notes)
      ..writeByte(5)
      ..write(obj.dateAdded)
      ..writeByte(6)
      ..write(obj.ownerId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserPlantModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CareTaskModelAdapter extends TypeAdapter<CareTaskModel> {
  @override
  final int typeId = 1;

  @override
  CareTaskModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CareTaskModel(
      id: fields[0] as String,
      userPlantId: fields[1] as String,
      taskType: fields[2] as String,
      frequencyDays: fields[3] as int,
      lastPerformed: fields[4] as DateTime?,
      nextDueDate: fields[5] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, CareTaskModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userPlantId)
      ..writeByte(2)
      ..write(obj.taskType)
      ..writeByte(3)
      ..write(obj.frequencyDays)
      ..writeByte(4)
      ..write(obj.lastPerformed)
      ..writeByte(5)
      ..write(obj.nextDueDate);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CareTaskModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CareLogModelAdapter extends TypeAdapter<CareLogModel> {
  @override
  final int typeId = 2;

  @override
  CareLogModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CareLogModel(
      id: fields[0] as String,
      userPlantId: fields[1] as String,
      taskType: fields[2] as String,
      datePerformed: fields[3] as DateTime,
      notes: fields[4] as String,
    );
  }

  @override
  void write(BinaryWriter writer, CareLogModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userPlantId)
      ..writeByte(2)
      ..write(obj.taskType)
      ..writeByte(3)
      ..write(obj.datePerformed)
      ..writeByte(4)
      ..write(obj.notes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CareLogModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
