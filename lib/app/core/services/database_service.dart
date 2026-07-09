import 'package:hive_flutter/hive_flutter.dart';
import 'package:pulak_todo/shared/models/task_model.dart';
import 'package:pulak_todo/shared/models/category_model.dart';
import 'package:pulak_todo/shared/models/habit_model.dart';
import 'package:pulak_todo/shared/models/settings_model.dart';

class DatabaseService {
  static const String _taskBoxName = 'tasks';
  static const String _categoryBoxName = 'categories';
  static const String _habitBoxName = 'habits';
  static const String _habitEntryBoxName = 'habitEntries';
  static const String _settingsBoxName = 'settings';

  static Box<TaskModel>? _taskBox;
  static Box<CategoryModel>? _categoryBox;
  static Box<HabitModel>? _habitBox;
  static Box<HabitEntry>? _habitEntryBox;
  static Box<SettingsModel>? _settingsBox;

  static Box<TaskModel> get taskBox => _taskBox!;
  static Box<CategoryModel> get categoryBox => _categoryBox!;
  static Box<HabitModel> get habitBox => _habitBox!;
  static Box<HabitEntry> get habitEntryBox => _habitEntryBox!;
  static Box<SettingsModel> get settingsBox => _settingsBox!;

  Future<void> init() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(TaskPriorityAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(RepeatTypeAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(TaskModelAdapter());
    if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(CategoryModelAdapter());
    if (!Hive.isAdapterRegistered(4)) Hive.registerAdapter(HabitModelAdapter());
    if (!Hive.isAdapterRegistered(5)) Hive.registerAdapter(HabitEntryAdapter());
    if (!Hive.isAdapterRegistered(6)) Hive.registerAdapter(SettingsModelAdapter());

    _taskBox = await Hive.openBox<TaskModel>(_taskBoxName);
    _categoryBox = await Hive.openBox<CategoryModel>(_categoryBoxName);
    _habitBox = await Hive.openBox<HabitModel>(_habitBoxName);
    _habitEntryBox = await Hive.openBox<HabitEntry>(_habitEntryBoxName);
    _settingsBox = await Hive.openBox<SettingsModel>(_settingsBoxName);

    await _seedDefaultCategories();
    await _seedDefaultSettings();
  }

  Future<void> _seedDefaultCategories() async {
    if (_categoryBox!.isEmpty) {
      for (final cat in CategoryModel.defaults()) {
        await _categoryBox!.put(cat.id, cat);
      }
    }
  }

  Future<void> _seedDefaultSettings() async {
    if (_settingsBox!.isEmpty) {
      await _settingsBox!.put('settings', SettingsModel());
    }
  }

  SettingsModel getSettings() => _settingsBox!.get('settings') ?? SettingsModel();
  Future<void> saveSettings(SettingsModel s) => _settingsBox!.put('settings', s);

  Future<void> clearAllData() async {
    await _taskBox!.clear();
    await _habitBox!.clear();
    await _habitEntryBox!.clear();
    await _categoryBox!.clear();
    await _seedDefaultCategories();
  }

  Future<void> clearCompletedTasks() async {
    final keys = _taskBox!.values
        .where((t) => t.isCompleted)
        .map((t) => t.id)
        .toList();
    for (final k in keys) {
      await _taskBox!.delete(k);
    }
  }

  Future<void> close() async => Hive.close();
}
