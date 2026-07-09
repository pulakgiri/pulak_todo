// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TaskModelAdapter extends TypeAdapter<TaskModel> {
  @override
  final int typeId = 2;

  @override
  TaskModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TaskModel(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String?,
      notes: fields[3] as String?,
      categoryId: fields[4] as String,
      priority: fields[5] as TaskPriority,
      dueDate: fields[6] as DateTime?,
      dueTime: fields[7] as DateTime?,
      reminderTime: fields[8] as DateTime?,
      notificationEnabled: fields[9] as bool,
      soundEnabled: fields[10] as bool,
      vibrationEnabled: fields[11] as bool,
      customRingtone: fields[12] as String?,
      repeatType: fields[13] as RepeatType,
      repeatInterval: fields[14] as int,
      repeatDays: fields[15] as String?,
      colorTag: fields[16] as String?,
      isCompleted: fields[17] as bool,
      isArchived: fields[18] as bool,
      createdAt: fields[19] as DateTime?,
      updatedAt: fields[20] as DateTime?,
      completedAt: fields[21] as DateTime?,
      soundPath: fields[22] as String?,
      notificationId: fields[23] as int,
    );
  }

  @override
  void write(BinaryWriter writer, TaskModel obj) {
    writer
      ..writeByte(24)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.notes)
      ..writeByte(4)
      ..write(obj.categoryId)
      ..writeByte(5)
      ..write(obj.priority)
      ..writeByte(6)
      ..write(obj.dueDate)
      ..writeByte(7)
      ..write(obj.dueTime)
      ..writeByte(8)
      ..write(obj.reminderTime)
      ..writeByte(9)
      ..write(obj.notificationEnabled)
      ..writeByte(10)
      ..write(obj.soundEnabled)
      ..writeByte(11)
      ..write(obj.vibrationEnabled)
      ..writeByte(12)
      ..write(obj.customRingtone)
      ..writeByte(13)
      ..write(obj.repeatType)
      ..writeByte(14)
      ..write(obj.repeatInterval)
      ..writeByte(15)
      ..write(obj.repeatDays)
      ..writeByte(16)
      ..write(obj.colorTag)
      ..writeByte(17)
      ..write(obj.isCompleted)
      ..writeByte(18)
      ..write(obj.isArchived)
      ..writeByte(19)
      ..write(obj.createdAt)
      ..writeByte(20)
      ..write(obj.updatedAt)
      ..writeByte(21)
      ..write(obj.completedAt)
      ..writeByte(22)
      ..write(obj.soundPath)
      ..writeByte(23)
      ..write(obj.notificationId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TaskPriorityAdapter extends TypeAdapter<TaskPriority> {
  @override
  final int typeId = 0;

  @override
  TaskPriority read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return TaskPriority.low;
      case 1:
        return TaskPriority.medium;
      case 2:
        return TaskPriority.high;
      case 3:
        return TaskPriority.critical;
      default:
        return TaskPriority.low;
    }
  }

  @override
  void write(BinaryWriter writer, TaskPriority obj) {
    switch (obj) {
      case TaskPriority.low:
        writer.writeByte(0);
        break;
      case TaskPriority.medium:
        writer.writeByte(1);
        break;
      case TaskPriority.high:
        writer.writeByte(2);
        break;
      case TaskPriority.critical:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskPriorityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class RepeatTypeAdapter extends TypeAdapter<RepeatType> {
  @override
  final int typeId = 1;

  @override
  RepeatType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return RepeatType.none;
      case 1:
        return RepeatType.daily;
      case 2:
        return RepeatType.weekly;
      case 3:
        return RepeatType.monthly;
      case 4:
        return RepeatType.yearly;
      case 5:
        return RepeatType.custom;
      default:
        return RepeatType.none;
    }
  }

  @override
  void write(BinaryWriter writer, RepeatType obj) {
    switch (obj) {
      case RepeatType.none:
        writer.writeByte(0);
        break;
      case RepeatType.daily:
        writer.writeByte(1);
        break;
      case RepeatType.weekly:
        writer.writeByte(2);
        break;
      case RepeatType.monthly:
        writer.writeByte(3);
        break;
      case RepeatType.yearly:
        writer.writeByte(4);
        break;
      case RepeatType.custom:
        writer.writeByte(5);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RepeatTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
