import 'package:hive/hive.dart';

part 'task_model.g.dart';

@HiveType(typeId: 0)
enum TaskPriority {
  @HiveField(0)
  low,
  @HiveField(1)
  medium,
  @HiveField(2)
  high,
  @HiveField(3)
  critical,
}

@HiveType(typeId: 1)
enum RepeatType {
  @HiveField(0)
  none,
  @HiveField(1)
  daily,
  @HiveField(2)
  weekly,
  @HiveField(3)
  monthly,
  @HiveField(4)
  yearly,
  @HiveField(5)
  custom,
}

@HiveType(typeId: 2)
class TaskModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String? description;

  @HiveField(3)
  String? notes;

  @HiveField(4)
  String categoryId;

  @HiveField(5)
  TaskPriority priority;

  @HiveField(6)
  DateTime? dueDate;

  @HiveField(7)
  DateTime? dueTime;

  @HiveField(8)
  DateTime? reminderTime;

  @HiveField(9)
  bool notificationEnabled;

  @HiveField(10)
  bool soundEnabled;

  @HiveField(11)
  bool vibrationEnabled;

  @HiveField(12)
  String? customRingtone;

  @HiveField(13)
  RepeatType repeatType;

  @HiveField(14)
  int repeatInterval;

  @HiveField(15)
  String? repeatDays;

  @HiveField(16)
  String? colorTag;

  @HiveField(17)
  bool isCompleted;

  @HiveField(18)
  bool isArchived;

  @HiveField(19)
  DateTime createdAt;

  @HiveField(20)
  DateTime updatedAt;

  @HiveField(21)
  DateTime? completedAt;

  @HiveField(22)
  String? soundPath;

  @HiveField(23)
  int notificationId;

  TaskModel({
    required this.id,
    required this.title,
    this.description,
    this.notes,
    this.categoryId = '',
    this.priority = TaskPriority.medium,
    this.dueDate,
    this.dueTime,
    this.reminderTime,
    this.notificationEnabled = true,
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.customRingtone,
    this.repeatType = RepeatType.none,
    this.repeatInterval = 1,
    this.repeatDays,
    this.colorTag,
    this.isCompleted = false,
    this.isArchived = false,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.completedAt,
    this.soundPath,
    this.notificationId = 0,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    String? notes,
    String? categoryId,
    TaskPriority? priority,
    DateTime? dueDate,
    DateTime? dueTime,
    DateTime? reminderTime,
    bool? notificationEnabled,
    bool? soundEnabled,
    bool? vibrationEnabled,
    String? customRingtone,
    RepeatType? repeatType,
    int? repeatInterval,
    String? repeatDays,
    String? colorTag,
    bool? isCompleted,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
    String? soundPath,
    int? notificationId,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      notes: notes ?? this.notes,
      categoryId: categoryId ?? this.categoryId,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      dueTime: dueTime ?? this.dueTime,
      reminderTime: reminderTime ?? this.reminderTime,
      notificationEnabled: notificationEnabled ?? this.notificationEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      customRingtone: customRingtone ?? this.customRingtone,
      repeatType: repeatType ?? this.repeatType,
      repeatInterval: repeatInterval ?? this.repeatInterval,
      repeatDays: repeatDays ?? this.repeatDays,
      colorTag: colorTag ?? this.colorTag,
      isCompleted: isCompleted ?? this.isCompleted,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      completedAt: completedAt ?? this.completedAt,
      soundPath: soundPath ?? this.soundPath,
      notificationId: notificationId ?? this.notificationId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'notes': notes,
        'categoryId': categoryId,
        'priority': priority.index,
        'dueDate': dueDate?.toIso8601String(),
        'dueTime': dueTime?.toIso8601String(),
        'reminderTime': reminderTime?.toIso8601String(),
        'notificationEnabled': notificationEnabled,
        'soundEnabled': soundEnabled,
        'vibrationEnabled': vibrationEnabled,
        'customRingtone': customRingtone,
        'repeatType': repeatType.index,
        'repeatInterval': repeatInterval,
        'repeatDays': repeatDays,
        'colorTag': colorTag,
        'isCompleted': isCompleted,
        'isArchived': isArchived,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
        'soundPath': soundPath,
        'notificationId': notificationId,
      };

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String?,
        notes: json['notes'] as String?,
        categoryId: json['categoryId'] as String? ?? '',
        priority: TaskPriority.values[json['priority'] as int? ?? 1],
        dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate'] as String) : null,
        dueTime: json['dueTime'] != null ? DateTime.parse(json['dueTime'] as String) : null,
        reminderTime: json['reminderTime'] != null ? DateTime.parse(json['reminderTime'] as String) : null,
        notificationEnabled: json['notificationEnabled'] as bool? ?? true,
        soundEnabled: json['soundEnabled'] as bool? ?? true,
        vibrationEnabled: json['vibrationEnabled'] as bool? ?? true,
        customRingtone: json['customRingtone'] as String?,
        repeatType: RepeatType.values[json['repeatType'] as int? ?? 0],
        repeatInterval: json['repeatInterval'] as int? ?? 1,
        repeatDays: json['repeatDays'] as String?,
        colorTag: json['colorTag'] as String?,
        isCompleted: json['isCompleted'] as bool? ?? false,
        isArchived: json['isArchived'] as bool? ?? false,
        createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'] as String) : DateTime.now(),
        updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt'] as String) : DateTime.now(),
        completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt'] as String) : null,
        soundPath: json['soundPath'] as String?,
        notificationId: json['notificationId'] as int? ?? 0,
      );
}
