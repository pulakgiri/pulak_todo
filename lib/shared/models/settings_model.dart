import 'package:hive/hive.dart';

part 'settings_model.g.dart';

@HiveType(typeId: 6)
class SettingsModel extends HiveObject {
  @HiveField(0)
  String themePreset;

  @HiveField(1)
  String themeMode; // 'dark', 'light', 'system'

  @HiveField(2)
  int? primaryColorValue;

  @HiveField(3)
  bool notificationsEnabled;

  @HiveField(4)
  bool soundEnabled;

  @HiveField(5)
  bool vibrationEnabled;

  @HiveField(6)
  int defaultReminderMinutes;

  @HiveField(7)
  int snoozeMinutes;

  @HiveField(8)
  bool pinEnabled;

  @HiveField(9)
  String? pinHash;

  @HiveField(10)
  bool biometricEnabled;

  @HiveField(11)
  double fontSize;

  @HiveField(12)
  DateTime? lastBackupDate;

  @HiveField(13)
  bool showCompletedTasks;

  @HiveField(14)
  String notificationTune;

  SettingsModel({
    this.themePreset = 'midnight',
    this.themeMode = 'dark',
    this.primaryColorValue,
    this.notificationsEnabled = true,
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.defaultReminderMinutes = 30,
    this.snoozeMinutes = 10,
    this.pinEnabled = false,
    this.pinHash,
    this.biometricEnabled = false,
    this.fontSize = 1.0,
    this.lastBackupDate,
    this.showCompletedTasks = true,
    this.notificationTune = 'Default',
  });

  SettingsModel copyWith({
    String? themePreset,
    String? themeMode,
    int? primaryColorValue,
    bool? notificationsEnabled,
    bool? soundEnabled,
    bool? vibrationEnabled,
    int? defaultReminderMinutes,
    int? snoozeMinutes,
    bool? pinEnabled,
    String? pinHash,
    bool? biometricEnabled,
    double? fontSize,
    DateTime? lastBackupDate,
    bool? showCompletedTasks,
    String? notificationTune,
  }) {
    return SettingsModel(
      themePreset: themePreset ?? this.themePreset,
      themeMode: themeMode ?? this.themeMode,
      primaryColorValue: primaryColorValue ?? this.primaryColorValue,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      defaultReminderMinutes: defaultReminderMinutes ?? this.defaultReminderMinutes,
      snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
      pinEnabled: pinEnabled ?? this.pinEnabled,
      pinHash: pinHash ?? this.pinHash,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      fontSize: fontSize ?? this.fontSize,
      lastBackupDate: lastBackupDate ?? this.lastBackupDate,
      showCompletedTasks: showCompletedTasks ?? this.showCompletedTasks,
      notificationTune: notificationTune ?? this.notificationTune,
    );
  }
}
