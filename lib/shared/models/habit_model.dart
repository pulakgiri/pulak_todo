import 'package:hive/hive.dart';

part 'habit_model.g.dart';

@HiveType(typeId: 4)
class HabitModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String? description;

  @HiveField(3)
  int colorValue;

  @HiveField(4)
  String icon;

  /// 'daily', 'weekly', 'custom'
  @HiveField(5)
  String frequency;

  /// 1=Mon, 2=Tue, ..., 7=Sun
  @HiveField(6)
  List<int> customDays;

  @HiveField(7)
  DateTime? reminderTime;

  @HiveField(8)
  bool isArchived;

  @HiveField(9)
  DateTime createdAt;

  @HiveField(10)
  DateTime updatedAt;

  @HiveField(11)
  int currentStreak;

  @HiveField(12)
  int longestStreak;

  HabitModel({
    required this.id,
    required this.name,
    this.description,
    required this.colorValue,
    this.icon = 'loop',
    this.frequency = 'daily',
    List<int>? customDays,
    this.reminderTime,
    this.isArchived = false,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.currentStreak = 0,
    this.longestStreak = 0,
  })  : customDays = customDays ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'colorValue': colorValue,
        'icon': icon,
        'frequency': frequency,
        'customDays': customDays,
        'reminderTime': reminderTime?.toIso8601String(),
        'isArchived': isArchived,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'currentStreak': currentStreak,
        'longestStreak': longestStreak,
      };

  factory HabitModel.fromJson(Map<String, dynamic> json) => HabitModel(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String?,
        colorValue: json['colorValue'] as int,
        icon: json['icon'] as String? ?? 'loop',
        frequency: json['frequency'] as String? ?? 'daily',
        customDays: (json['customDays'] as List<dynamic>?)
                ?.map((e) => e as int)
                .toList() ??
            [],
        reminderTime: json['reminderTime'] != null
            ? DateTime.parse(json['reminderTime'] as String)
            : null,
        isArchived: json['isArchived'] as bool? ?? false,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now(),
        updatedAt: json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'] as String)
            : DateTime.now(),
        currentStreak: json['currentStreak'] as int? ?? 0,
        longestStreak: json['longestStreak'] as int? ?? 0,
      );
}

@HiveType(typeId: 5)
class HabitEntry extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String habitId;

  @HiveField(2)
  DateTime date;

  @HiveField(3)
  bool completed;

  @HiveField(4)
  String? note;

  @HiveField(5)
  DateTime createdAt;

  HabitEntry({
    required this.id,
    required this.habitId,
    required this.date,
    this.completed = false,
    this.note,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'habitId': habitId,
        'date': date.toIso8601String(),
        'completed': completed,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  factory HabitEntry.fromJson(Map<String, dynamic> json) => HabitEntry(
        id: json['id'] as String,
        habitId: json['habitId'] as String,
        date: DateTime.parse(json['date'] as String),
        completed: json['completed'] as bool? ?? false,
        note: json['note'] as String?,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now(),
      );
}
