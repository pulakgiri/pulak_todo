import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pulak_todo/app/core/services/database_service.dart';
import 'package:pulak_todo/app/core/utils/date_utils.dart';
import 'package:pulak_todo/shared/models/task_model.dart';
import 'package:pulak_todo/shared/models/category_model.dart';
import 'package:pulak_todo/shared/models/habit_model.dart';

class BackupController extends GetxController {
  final isExporting = false.obs;
  final isImporting = false.obs;
  final lastBackupDate = Rx<DateTime?>(null);

  DatabaseService get _db => Get.find<DatabaseService>();

  String get lastBackupString {
    final d = lastBackupDate.value;
    if (d == null) return 'Never';
    return AppDateUtils.formatDateTime(d);
  }

  @override
  void onInit() {
    super.onInit();
    lastBackupDate.value = _db.getSettings().lastBackupDate;
  }

  Future<void> exportData() async {
    isExporting.value = true;
    try {
      final data = {
        'exportedAt': DateTime.now().toIso8601String(),
        'tasks': DatabaseService.taskBox.values.map((t) => t.toJson()).toList(),
        'categories':
            DatabaseService.categoryBox.values.map((c) => c.toJson()).toList(),
        'habits':
            DatabaseService.habitBox.values.map((h) => h.toJson()).toList(),
        'habitEntries': DatabaseService.habitEntryBox.values
            .map((e) => e.toJson())
            .toList(),
      };
      final json = const JsonEncoder.withIndent('  ').convert(data);
      final filename =
          'pulak_todo_backup_${DateTime.now().millisecondsSinceEpoch}.json';

      if (kIsWeb) {
        Get.snackbar('Export', 'Web file export not yet supported.',
            snackPosition: SnackPosition.BOTTOM);
      } else {
        final dir = await getApplicationDocumentsDirectory();
        final file = File('${dir.path}/$filename');
        await file.writeAsString(json);
        await Share.shareXFiles([XFile(file.path)],
            subject: 'Pulak To Do Backup');
        final settings = _db.getSettings();
        settings.lastBackupDate = DateTime.now();
        await _db.saveSettings(settings);
        lastBackupDate.value = settings.lastBackupDate;
        Get.snackbar('✅ Exported', 'Backup saved.',
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('Error', 'Export failed: $e',
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isExporting.value = false;
    }
  }

  Future<void> importData() async {
    isImporting.value = true;
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) {
        isImporting.value = false;
        return;
      }

      final bytes = result.files.first.bytes;
      String jsonStr;
      if (bytes != null) {
        jsonStr = utf8.decode(bytes);
      } else {
        final path = result.files.first.path;
        if (path == null) {
          isImporting.value = false;
          return;
        }
        jsonStr = await File(path).readAsString();
      }

      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      int taskCount = 0, habitCount = 0;

      for (final t in (data['tasks'] as List<dynamic>? ?? [])) {
        final task = TaskModel.fromJson(t as Map<String, dynamic>);
        await DatabaseService.taskBox.put(task.id, task);
        taskCount++;
      }
      for (final c in (data['categories'] as List<dynamic>? ?? [])) {
        final cat = CategoryModel.fromJson(c as Map<String, dynamic>);
        await DatabaseService.categoryBox.put(cat.id, cat);
      }
      for (final h in (data['habits'] as List<dynamic>? ?? [])) {
        final habit = HabitModel.fromJson(h as Map<String, dynamic>);
        await DatabaseService.habitBox.put(habit.id, habit);
        habitCount++;
      }
      for (final e in (data['habitEntries'] as List<dynamic>? ?? [])) {
        final entry = HabitEntry.fromJson(e as Map<String, dynamic>);
        await DatabaseService.habitEntryBox.put(entry.id, entry);
      }

      Get.snackbar(
          '✅ Imported', 'Restored $taskCount tasks & $habitCount habits.',
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Import failed: $e',
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isImporting.value = false;
    }
  }
}
