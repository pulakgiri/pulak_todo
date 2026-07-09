import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pulak_todo/app/core/services/database_service.dart';
import 'package:pulak_todo/app/core/theme/theme_controller.dart';
import 'package:pulak_todo/shared/models/settings_model.dart';

class SettingsController extends GetxController {
  final settings = SettingsModel().obs;

  DatabaseService get _db => Get.find<DatabaseService>();

  @override
  void onInit() {
    super.onInit();
    loadSettings();
  }

  void loadSettings() {
    settings.value = _db.getSettings();
  }

  Future<void> saveSettings() async => await _db.saveSettings(settings.value);

  Future<void> updateThemePreset(String preset) async {
    settings.value.themePreset = preset;
    settings.refresh();
    await saveSettings();
    Get.find<ThemeController>().setPreset(preset);
  }

  Future<void> toggleNotifications(bool v) async {
    settings.value.notificationsEnabled = v;
    settings.refresh();
    await saveSettings();
  }

  Future<void> toggleSound(bool v) async {
    settings.value.soundEnabled = v;
    settings.refresh();
    await saveSettings();
  }

  Future<void> toggleVibration(bool v) async {
    settings.value.vibrationEnabled = v;
    settings.refresh();
    await saveSettings();
  }

  Future<void> setDefaultReminder(int mins) async {
    settings.value.defaultReminderMinutes = mins;
    settings.refresh();
    await saveSettings();
  }

  Future<void> setNotificationTune(String tune) async {
    settings.value.notificationTune = tune;
    settings.refresh();
    await saveSettings();
  }

  Future<void> updateThemeMode(String mode) async {
    settings.value.themeMode = mode;
    settings.refresh();
    await saveSettings();
    final tm = mode == 'light'
        ? ThemeMode.light
        : mode == 'system'
            ? ThemeMode.system
            : ThemeMode.dark;
    Get.find<ThemeController>().setThemeMode(tm);
  }

  Future<void> enablePin(String pin) async {
    settings.value.pinEnabled = true;
    settings.value.pinHash = _hash(pin);
    settings.refresh();
    await saveSettings();
  }

  Future<void> disablePin() async {
    settings.value.pinEnabled = false;
    settings.value.pinHash = null;
    settings.refresh();
    await saveSettings();
  }

  bool verifyPin(String pin) => _hash(pin) == settings.value.pinHash;

  Future<void> clearCompletedTasks() async {
    await _db.clearCompletedTasks();
    Get.snackbar('Done', 'Completed tasks cleared.', snackPosition: SnackPosition.BOTTOM);
  }

  Future<void> resetAll() async {
    await _db.clearAllData();
    Get.snackbar('Done', 'All data has been reset.', snackPosition: SnackPosition.BOTTOM);
  }

  String _hash(String s) => s.codeUnits.fold(0, (a, b) => a + b).toString();
}
