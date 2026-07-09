// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SettingsModelAdapter extends TypeAdapter<SettingsModel> {
  @override
  final int typeId = 6;

  @override
  SettingsModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SettingsModel(
      themePreset: fields[0] as String,
      themeMode: fields[1] as String,
      primaryColorValue: fields[2] as int?,
      notificationsEnabled: fields[3] as bool,
      soundEnabled: fields[4] as bool,
      vibrationEnabled: fields[5] as bool,
      defaultReminderMinutes: fields[6] as int,
      snoozeMinutes: fields[7] as int,
      pinEnabled: fields[8] as bool,
      pinHash: fields[9] as String?,
      biometricEnabled: fields[10] as bool,
      fontSize: fields[11] as double,
      lastBackupDate: fields[12] as DateTime?,
      showCompletedTasks: fields[13] as bool,
      notificationTune: fields[14] as String? ?? 'Default',
    );
  }

  @override
  void write(BinaryWriter writer, SettingsModel obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.themePreset)
      ..writeByte(1)
      ..write(obj.themeMode)
      ..writeByte(2)
      ..write(obj.primaryColorValue)
      ..writeByte(3)
      ..write(obj.notificationsEnabled)
      ..writeByte(4)
      ..write(obj.soundEnabled)
      ..writeByte(5)
      ..write(obj.vibrationEnabled)
      ..writeByte(6)
      ..write(obj.defaultReminderMinutes)
      ..writeByte(7)
      ..write(obj.snoozeMinutes)
      ..writeByte(8)
      ..write(obj.pinEnabled)
      ..writeByte(9)
      ..write(obj.pinHash)
      ..writeByte(10)
      ..write(obj.biometricEnabled)
      ..writeByte(11)
      ..write(obj.fontSize)
      ..writeByte(12)
      ..write(obj.lastBackupDate)
      ..writeByte(13)
      ..write(obj.showCompletedTasks)
      ..writeByte(14)
      ..write(obj.notificationTune);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SettingsModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
