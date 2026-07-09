import 'package:get/get.dart';
import 'package:pulak_todo/app/core/services/database_service.dart';
import 'package:pulak_todo/app/core/utils/date_utils.dart';
import 'package:pulak_todo/shared/models/task_model.dart';

class DashboardController extends GetxController {
  final totalTasks = 0.obs;
  final todayCount = 0.obs;
  final pendingCount = 0.obs;
  final completedCount = 0.obs;
  final overdueCount = 0.obs;
  final productivityScore = 0.0.obs;
  final recentTasks = <TaskModel>[].obs;
  final dailyProgress = 0.0.obs;
  final habitStreak = 0.obs;

  String get greetingMessage => AppDateUtils.getGreeting();

  @override
  void onInit() {
    super.onInit();
    refresh();
  }

  @override
  void refresh() {
    final allTasks = DatabaseService.taskBox.values.where((t) => !t.isArchived).toList();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final todayTasks = allTasks.where((t) =>
        t.dueDate != null && AppDateUtils.isSameDay(t.dueDate!, today)).toList();
    final completedToday = todayTasks.where((t) => t.isCompleted).length;

    totalTasks.value = allTasks.length;
    todayCount.value = todayTasks.length;
    pendingCount.value = allTasks.where((t) => !t.isCompleted).length;
    completedCount.value = allTasks.where((t) => t.isCompleted).length;
    overdueCount.value = allTasks.where((t) =>
        !t.isCompleted && AppDateUtils.isOverdue(t.dueDate)).length;
    productivityScore.value = allTasks.isEmpty
        ? 0.0
        : (completedCount.value / allTasks.length) * 100;
    dailyProgress.value = todayTasks.isEmpty
        ? 0.0
        : completedToday / todayTasks.length;

    // Recent tasks: last 5 non-completed sorted by updatedAt desc
    final active = allTasks.where((t) => !t.isCompleted).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    recentTasks.assignAll(active.take(5));

    // Habit streak: max currentStreak
    final habits = DatabaseService.habitBox.values.toList();
    habitStreak.value = habits.isEmpty
        ? 0
        : habits.map((h) => h.currentStreak).reduce((a, b) => a > b ? a : b);

    super.refresh();
  }
}
