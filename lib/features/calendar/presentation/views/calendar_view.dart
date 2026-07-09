import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:pulak_todo/app/core/theme/theme_controller.dart';
import 'package:pulak_todo/app/routes/app_routes.dart';
import 'package:pulak_todo/features/calendar/presentation/controllers/calendar_controller.dart';
import 'package:pulak_todo/features/tasks/presentation/controllers/task_controller.dart';
import 'package:pulak_todo/shared/widgets/task_card.dart';

class CalendarView extends StatelessWidget {
  const CalendarView({super.key});

  @override
  Widget build(BuildContext context) {
    final tc = Get.find<ThemeController>();
    final ctrl = Get.find<CalendarController>();

    return Obx(() => Scaffold(
      backgroundColor: tc.bgColor,
      appBar: AppBar(
        backgroundColor: tc.bgColor,
        title: Text('Calendar', style: GoogleFonts.inter(color: tc.textColor, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime(2020),
            lastDay: DateTime(2100),
            focusedDay: ctrl.focusedDay.value,
            calendarFormat: ctrl.calendarFormat.value,
            selectedDayPredicate: (day) => ctrl.isSameDay(day, ctrl.selectedDay.value),
            onDaySelected: ctrl.onDaySelected,
            onFormatChanged: ctrl.onFormatChanged,
            eventLoader: ctrl.getEventsForDay,
            calendarStyle: CalendarStyle(
              defaultTextStyle: GoogleFonts.inter(color: tc.textColor, fontSize: 13),
              weekendTextStyle: GoogleFonts.inter(color: tc.subtextColor, fontSize: 13),
              outsideTextStyle: GoogleFonts.inter(color: tc.subtextColor.withAlpha(80), fontSize: 13),
              todayDecoration: BoxDecoration(color: tc.primaryColor.withAlpha(80), shape: BoxShape.circle),
              todayTextStyle: GoogleFonts.inter(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
              selectedDecoration: BoxDecoration(color: tc.primaryColor, shape: BoxShape.circle),
              selectedTextStyle: GoogleFonts.inter(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
              markerDecoration: BoxDecoration(color: tc.secondaryColor, shape: BoxShape.circle),
              cellMargin: const EdgeInsets.all(4),
            ),
            headerStyle: HeaderStyle(
              formatButtonVisible: true,
              titleCentered: true,
              titleTextStyle: GoogleFonts.inter(color: tc.textColor, fontSize: 15, fontWeight: FontWeight.bold),
              leftChevronIcon: Icon(Icons.chevron_left, color: tc.textColor),
              rightChevronIcon: Icon(Icons.chevron_right, color: tc.textColor),
              formatButtonDecoration: BoxDecoration(
                color: tc.primaryColor.withAlpha(30),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: tc.primaryColor.withAlpha(80)),
              ),
              formatButtonTextStyle: GoogleFonts.inter(color: tc.primaryColor, fontSize: 12),
            ),
            daysOfWeekStyle: DaysOfWeekStyle(
              weekdayStyle: GoogleFonts.inter(color: tc.subtextColor, fontSize: 12, fontWeight: FontWeight.w600),
              weekendStyle: GoogleFonts.inter(color: tc.subtextColor, fontSize: 12),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(Icons.calendar_today, size: 14, color: tc.subtextColor),
                const SizedBox(width: 8),
                Text(
                  '${ctrl.tasksForSelectedDay.length} task(s)',
                  style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: ctrl.tasksForSelectedDay.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.event_available, size: 48, color: tc.subtextColor.withAlpha(80)),
                        const SizedBox(height: 12),
                        Text('No tasks on this day', style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 14)),
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: () => Get.toNamed(AppRoutes.taskCreate),
                          icon: Icon(Icons.add, color: tc.primaryColor, size: 18),
                          label: Text('Add Task', style: GoogleFonts.inter(color: tc.primaryColor)),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: ctrl.tasksForSelectedDay.length,
                    itemBuilder: (_, i) {
                      final task = ctrl.tasksForSelectedDay[i];
                      return TaskCard(
                        task: task,
                        onTap: () => Get.toNamed(AppRoutes.taskDetail, arguments: task),
                        onToggle: () => Get.find<TaskController>().toggleComplete(task.id),
                      ).animate(delay: Duration(milliseconds: i * 50)).fadeIn().slideY(begin: 0.1);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.toNamed(AppRoutes.taskCreate),
        backgroundColor: tc.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    ));
  }
}
