import 'package:get/get.dart';
import 'package:pulak_todo/app/core/services/database_service.dart';
import 'package:pulak_todo/app/core/utils/date_utils.dart';

class StatisticsController extends GetxController {
  final selectedPeriod = 'weekly'.obs;
  final chartData = <double>[].obs;
  final chartLabels = <String>[].obs;
  final categoryData = <String, int>{}.obs;
  final currentStreak = 0.obs;
  final longestStreak = 0.obs;
  final productivityScore = 0.0.obs;
  final totalCreated = 0.obs;
  final totalCompleted = 0.obs;
  final completionRate = 0.0.obs;
  final habitChartData = <double>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadStatistics();
  }

  void setPeriod(String p) {
    selectedPeriod.value = p;
    loadStatistics();
  }

  void loadStatistics() {
    final tasks = DatabaseService.taskBox.values.where((t) => !t.isArchived).toList();
    final cats = DatabaseService.categoryBox.values.toList();
    final completed = tasks.where((t) => t.isCompleted).toList();

    totalCreated.value = tasks.length;
    totalCompleted.value = completed.length;
    completionRate.value = tasks.isEmpty ? 0 : (completed.length / tasks.length) * 100;
    productivityScore.value = completionRate.value;

    // Chart data
    final now = DateTime.now();
    int days;
    String Function(DateTime) labelFn;

    switch (selectedPeriod.value) {
      case 'monthly':
        days = 30;
        labelFn = (d) => d.day % 5 == 0 ? '${d.day}' : '';
        break;
      case 'yearly':
        days = 12;
        // Handle yearly specially below
        labelFn = (d) => '';
        break;
      default: // weekly
        days = 7;
        labelFn = (d) => AppDateUtils.weekdayShort(d.weekday);
    }

    if (selectedPeriod.value == 'yearly') {
      // Group by month
      final monthData = List<double>.filled(12, 0);
      final monthLabels = ['J','F','M','A','M','J','J','A','S','O','N','D'];
      for (final t in completed) {
        if (t.completedAt != null && t.completedAt!.year == now.year) {
          monthData[t.completedAt!.month - 1]++;
        }
      }
      chartData.assignAll(monthData);
      chartLabels.assignAll(monthLabels);
    } else {
      final dayData = <double>[];
      final dayLabels = <String>[];
      for (int i = days - 1; i >= 0; i--) {
        final day = now.subtract(Duration(days: i));
        final count = completed.where((t) =>
            t.completedAt != null && AppDateUtils.isSameDay(t.completedAt!, day)).length;
        dayData.add(count.toDouble());
        dayLabels.add(labelFn(day));
      }
      chartData.assignAll(dayData);
      chartLabels.assignAll(dayLabels);
    }

    // Category breakdown
    final catMap = <String, int>{};
    for (final t in completed) {
      final cat = cats.firstWhereOrNull((c) => c.id == t.categoryId);
      final name = cat?.name ?? 'Uncategorized';
      catMap[name] = (catMap[name] ?? 0) + 1;
    }
    // Sort by count descending, take top 6
    final sorted = catMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    categoryData.value = Map.fromEntries(sorted.take(6));

    // Streaks: consecutive days with at least 1 completed task
    int cur = 0, best = 0, streak = 0;
    for (int i = 0; i < 365; i++) {
      final day = now.subtract(Duration(days: i));
      final hasCompleted = completed.any((t) =>
          t.completedAt != null && AppDateUtils.isSameDay(t.completedAt!, day));
      if (hasCompleted) {
        streak++;
        if (i == cur) cur = streak; // still consecutive from today
        if (streak > best) best = streak;
      } else {
        if (i == 0) cur = 0; // broke today
        streak = 0;
      }
    }
    currentStreak.value = cur;
    longestStreak.value = best;

    // Habit chart - 7-day completion rates
    final habits = DatabaseService.habitBox.values.toList();
    final entries = DatabaseService.habitEntryBox.values.toList();
    final habitDays = <double>[];
    for (int i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      final completedHabits = entries.where((e) =>
          e.completed && AppDateUtils.isSameDay(e.date, day)).length;
      habitDays.add(habits.isEmpty ? 0 : (completedHabits / habits.length) * 100);
    }
    habitChartData.assignAll(habitDays);
  }
}
