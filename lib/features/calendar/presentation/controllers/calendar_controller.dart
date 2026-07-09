import 'package:get/get.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:pulak_todo/app/core/services/database_service.dart';
import 'package:pulak_todo/app/core/utils/date_utils.dart';
import 'package:pulak_todo/shared/models/task_model.dart';

class CalendarController extends GetxController {
  late final Rx<DateTime> selectedDay;
  late final Rx<DateTime> focusedDay;
  final calendarFormat = CalendarFormat.month.obs;
  final tasksForSelectedDay = <TaskModel>[].obs;
  final eventMap = <DateTime, List<TaskModel>>{}.obs;

  @override
  void onInit() {
    super.onInit();
    final now = DateTime.now();
    selectedDay = now.obs;
    focusedDay = now.obs;
    loadEvents();
    tasksForSelectedDay.assignAll(getEventsForDay(now));
  }

  void loadEvents() {
    final map = <DateTime, List<TaskModel>>{};
    for (final task in DatabaseService.taskBox.values) {
      if (task.dueDate != null) {
        final key = _normalizeDate(task.dueDate!);
        map.putIfAbsent(key, () => []).add(task);
      }
    }
    eventMap.assignAll(map);
  }

  List<TaskModel> getEventsForDay(DateTime day) {
    return eventMap[_normalizeDate(day)] ?? [];
  }

  void onDaySelected(DateTime selected, DateTime focused) {
    selectedDay.value = selected;
    focusedDay.value = focused;
    loadEvents();
    tasksForSelectedDay.assignAll(getEventsForDay(selected));
  }

  void onFormatChanged(CalendarFormat format) {
    calendarFormat.value = format;
  }

  DateTime _normalizeDate(DateTime d) => DateTime(d.year, d.month, d.day);

  bool isSameDay(DateTime a, DateTime b) => AppDateUtils.isSameDay(a, b);
}
