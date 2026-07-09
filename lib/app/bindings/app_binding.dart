import 'package:get/get.dart';
import '../core/theme/theme_controller.dart';
import '../../features/tasks/presentation/controllers/task_controller.dart';
import '../../features/categories/presentation/controllers/category_controller.dart';
import '../../features/habits/presentation/controllers/habit_controller.dart';
import '../../features/dashboard/presentation/controllers/dashboard_controller.dart';
import '../../features/calendar/presentation/controllers/calendar_controller.dart';
import '../../features/statistics/presentation/controllers/statistics_controller.dart';
import '../../features/focus/presentation/controllers/focus_controller.dart';
import '../../features/focus/presentation/controllers/pomodoro_controller.dart';
import '../../features/settings/presentation/controllers/settings_controller.dart';
import '../../features/backup/presentation/controllers/backup_controller.dart';

/// AppBinding is called twice: once via initialBinding in main (before DB init)
/// and again when navigating to /shell. DatabaseService and ThemeController are
/// already registered as permanent in main.dart, so we use putIfNotRegistered pattern.
class AppBinding extends Bindings {
  @override
  void dependencies() {
    // DatabaseService & ThemeController are already registered permanently in main.dart
    // Only register feature controllers here
    if (!Get.isRegistered<ThemeController>()) {
      Get.put<ThemeController>(ThemeController(), permanent: true);
    }
    Get.lazyPut<SettingsController>(() => SettingsController(), fenix: true);
    Get.lazyPut<CategoryController>(() => CategoryController(), fenix: true);
    Get.lazyPut<TaskController>(() => TaskController(), fenix: true);
    Get.lazyPut<HabitController>(() => HabitController(), fenix: true);
    Get.lazyPut<DashboardController>(() => DashboardController(), fenix: true);
    Get.lazyPut<CalendarController>(() => CalendarController(), fenix: true);
    Get.lazyPut<StatisticsController>(() => StatisticsController(), fenix: true);
    Get.lazyPut<FocusController>(() => FocusController(), fenix: true);
    Get.lazyPut<PomodoroController>(() => PomodoroController(), fenix: true);
    Get.lazyPut<BackupController>(() => BackupController(), fenix: true);
  }
}
