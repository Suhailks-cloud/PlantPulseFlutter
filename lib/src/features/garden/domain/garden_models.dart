import 'package:hive/hive.dart';

part 'garden_models.g.dart';

@HiveType(typeId: 0)
class UserPlantModel extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String nickname;
  @HiveField(2)
  final String? plantId;
  @HiveField(3)
  final String? imageUrl;
  @HiveField(4)
  final String notes;
  @HiveField(5)
  final DateTime dateAdded;
  @HiveField(6)
  final String? ownerId;

  UserPlantModel({
    required this.id,
    required this.nickname,
    this.plantId,
    this.imageUrl,
    required this.notes,
    required this.dateAdded,
    this.ownerId,
  });

  factory UserPlantModel.fromJson(Map<String, dynamic> json) {
    return UserPlantModel(
      id: json['id'].toString(),
      nickname: json['nickname'] as String? ?? '',
      plantId: json['plant']?.toString(), // Django uses 'plant' for the ID
      imageUrl: json['image'] as String?, // Django uses 'image'
      notes: json['notes'] as String? ?? '',
      dateAdded: json['date_added'] != null
          ? DateTime.parse(json['date_added'])
          : DateTime.now(),
      ownerId: json['owner_id']?.toString() ?? json['ownerId']?.toString(),
    );
  }
}

@HiveType(typeId: 1)
class CareTaskModel extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String userPlantId;
  @HiveField(2)
  final String taskType;
  @HiveField(3)
  final int frequencyDays;
  @HiveField(4)
  final DateTime? lastPerformed;
  @HiveField(5)
  final DateTime? nextDueDate;

  CareTaskModel({
    required this.id,
    required this.userPlantId,
    required this.taskType,
    required this.frequencyDays,
    this.lastPerformed,
    this.nextDueDate,
  });

  factory CareTaskModel.fromJson(Map<String, dynamic> json) {
    return CareTaskModel(
      id: json['id'].toString(),
      userPlantId: json['user_plant'].toString(),
      taskType: json['task_type'] as String? ?? 'OTHER',
      frequencyDays: json['frequency_days'] as int? ?? 7,
      lastPerformed: json['last_performed'] != null
          ? DateTime.parse(json['last_performed'])
          : null,
      nextDueDate: json['next_due_date'] != null
          ? DateTime.parse(json['next_due_date'])
          : null,
    );
  }

  String get title => taskType;
  int get frequency => frequencyDays;
  DateTime? get nextDue => nextDueDate;
}

@HiveType(typeId: 2)
class CareLogModel extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String userPlantId;
  @HiveField(2)
  final String taskType;
  @HiveField(3)
  final DateTime datePerformed;
  @HiveField(4)
  final String notes;

  CareLogModel({
    required this.id,
    required this.userPlantId,
    required this.taskType,
    required this.datePerformed,
    required this.notes,
  });

  factory CareLogModel.fromJson(Map<String, dynamic> json) {
    return CareLogModel(
      id: json['id'].toString(),
      userPlantId: json['user_plant'].toString(),
      taskType: json['task_type'] as String? ?? 'OTHER',
      datePerformed: DateTime.parse(json['date_performed']),
      notes: json['notes'] as String? ?? '',
    );
  }
}
