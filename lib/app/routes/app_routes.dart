import 'package:get/get.dart';
import 'package:pulak_todo/app/bindings/app_binding.dart';
import 'package:pulak_todo/features/backup/presentation/views/backup_view.dart';
import 'package:pulak_todo/features/calendar/presentation/views/calendar_view.dart';
import 'package:pulak_todo/features/categories/presentation/views/categories_view.dart';
import 'package:pulak_todo/features/dashboard/presentation/views/dashboard_view.dart';
import 'package:pulak_todo/features/focus/presentation/views/focus_view.dart';
import 'package:pulak_todo/features/focus/presentation/views/pomodoro_view.dart';
import 'package:pulak_todo/features/habits/presentation/views/habit_form_view.dart';
import 'package:pulak_todo/features/habits/presentation/views/habit_list_view.dart';
import 'package:pulak_todo/features/main_shell.dart';
import 'package:pulak_todo/features/settings/presentation/views/settings_view.dart';
import 'package:pulak_todo/features/settings/presentation/views/theme_settings_view.dart';
import 'package:pulak_todo/features/splash/presentation/splash_screen.dart';
import 'package:pulak_todo/features/statistics/presentation/views/statistics_view.dart';
import 'package:pulak_todo/features/tasks/presentation/views/task_detail_view.dart';
import 'package:pulak_todo/features/tasks/presentation/views/task_form_view.dart';
import 'package:pulak_todo/features/tasks/presentation/views/task_list_view.dart';
import 'package:pulak_todo/shared/models/habit_model.dart';
import 'package:pulak_todo/shared/models/task_model.dart';

class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const shell = '/shell';
  static const dashboard = '/dashboard';
  static const taskList = '/tasks';
  static const taskCreate = '/tasks/create';
  static const taskEdit = '/tasks/edit';
  static const taskDetail = '/tasks/detail';
  static const calendar = '/calendar';
  static const habits = '/habits';
  static const habitCreate = '/habits/create';
  static const habitEdit = '/habits/edit';
  static const statistics = '/statistics';
  static const focus = '/focus';
  static const pomodoro = '/pomodoro';
  static const settings = '/settings';
  static const themeSettings = '/settings/theme';
  static const backup = '/backup';
  static const categories = '/categories';

  static final pages = [
    GetPage(name: splash, page: () => const SplashScreen()),
    GetPage(
      name: shell,
      page: () => const MainShell(),
      binding: AppBinding(),
    ),
    GetPage(name: dashboard, page: () => const DashboardView()),
    GetPage(name: taskList, page: () => const TaskListView()),
    GetPage(name: taskCreate, page: () => const TaskFormView()),
    GetPage(
      name: taskEdit,
      page: () => TaskFormView(task: Get.arguments as TaskModel?),
    ),
    GetPage(
      name: taskDetail,
      page: () => TaskDetailView(task: Get.arguments as TaskModel),
    ),
    GetPage(name: calendar, page: () => const CalendarView()),
    GetPage(name: habits, page: () => const HabitListView()),
    GetPage(name: habitCreate, page: () => const HabitFormView()),
    GetPage(
      name: habitEdit,
      page: () => HabitFormView(habit: Get.arguments as HabitModel?),
    ),
    GetPage(name: statistics, page: () => const StatisticsView()),
    GetPage(name: focus, page: () => const FocusView()),
    GetPage(name: pomodoro, page: () => const PomodoroView()),
    GetPage(name: settings, page: () => const SettingsView()),
    GetPage(name: themeSettings, page: () => const ThemeSettingsView()),
    GetPage(name: backup, page: () => const BackupView()),
    GetPage(name: categories, page: () => const CategoriesView()),
  ];
}
