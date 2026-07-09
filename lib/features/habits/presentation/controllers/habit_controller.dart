import 'dart:math' as math;
import 'package:get/get.dart';
import 'package:pulak_todo/app/core/services/database_service.dart';
import 'package:pulak_todo/app/core/utils/date_utils.dart';
import 'package:pulak_todo/shared/models/habit_model.dart';

class HabitController extends GetxController {
  final habits = <HabitModel>[].obs;
  final entries = <HabitEntry>[].obs;
  final todayCompletions = <String, bool>{}.obs;
  final isLoading = false.obs;

  String _generateId() =>
      '${DateTime.now().microsecondsSinceEpoch}_${math.Random().nextInt(99999)}';

  @override
  void onInit() {
    super.onInit();
    loadHabits();
  }

  void loadHabits() {
    isLoading.value = true;
    final all = DatabaseService.habitBox.values
        .where((h) => !h.isArchived)
        .toList();
    all.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    habits.assignAll(all);
    _loadEntries();
    _loadTodayCompletions();
    isLoading.value = false;
  }

  void _loadEntries() {
    entries.assignAll(DatabaseService.habitEntryBox.values.toList());
  }

  void _loadTodayCompletions() {
    final today = DateTime.now();
    final map = <String, bool>{};
    for (final h in habits) {
      final todayEntry = entries.firstWhereOrNull((e) =>
          e.habitId == h.id && AppDateUtils.isSameDay(e.date, today));
      map[h.id] = todayEntry?.completed ?? false;
    }
    todayCompletions.assignAll(map);
  }

  Future<void> addHabit(HabitModel h) async {
    h.id = _generateId();
    await DatabaseService.habitBox.put(h.id, h);
    loadHabits();
  }

  Future<void> updateHabit(HabitModel h) async {
    h.updatedAt = DateTime.now();
    await DatabaseService.habitBox.put(h.id, h);
    loadHabits();
  }

  Future<void> deleteHabit(String id) async {
    await DatabaseService.habitBox.delete(id);
    // Delete related entries
    final toDelete = DatabaseService.habitEntryBox.values
        .where((e) => e.habitId == id)
        .map((e) => e.id)
        .toList();
    for (final key in toDelete) {
      await DatabaseService.habitEntryBox.delete(key);
    }
    loadHabits();
  }

  Future<void> toggleHabitForToday(String habitId) async {
    final today = DateTime.now();
    final existing = entries.firstWhereOrNull((e) =>
        e.habitId == habitId && AppDateUtils.isSameDay(e.date, today));

    if (existing != null) {
      existing.completed = !existing.completed;
      await DatabaseService.habitEntryBox.put(existing.id, existing);
    } else {
      final entry = HabitEntry(
        id: _generateId(),
        habitId: habitId,
        date: today,
        completed: true,
      );
      await DatabaseService.habitEntryBox.put(entry.id, entry);
    }
    loadHabits();
    updateStreaks();
  }

  List<HabitEntry> getEntriesForHabit(String habitId) {
    return entries.where((e) => e.habitId == habitId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  double getCompletionRate(String habitId, {int days = 7}) {
    int completed = 0;
    final now = DateTime.now();
    for (int i = 0; i < days; i++) {
      final day = now.subtract(Duration(days: i));
      final e = entries.firstWhereOrNull((e) =>
          e.habitId == habitId && AppDateUtils.isSameDay(e.date, day));
      if (e != null && e.completed) completed++;
    }
    return completed / days;
  }

  Future<void> updateStreaks() async {
    for (final habit in habits) {
      final habitEntries = getEntriesForHabit(habit.id)
          .where((e) => e.completed)
          .toList();
      habitEntries.sort((a, b) => b.date.compareTo(a.date));

      int current = 0;
      int longest = 0;
      DateTime? prev;

      for (final e in habitEntries) {
        final day = AppDateUtils.startOfDay(e.date);
        if (prev == null) {
          current = 1;
        } else if (prev.difference(day).inDays == 1) {
          current++;
        } else {
          break;
        }
        prev = day;
        if (current > longest) longest = current;
      }
      if (longest < current) longest = current;

      habit.currentStreak = current;
      habit.longestStreak = longest;
      await DatabaseService.habitBox.put(habit.id, habit);
    }
    _loadEntries();
    _loadTodayCompletions();
  }
}
