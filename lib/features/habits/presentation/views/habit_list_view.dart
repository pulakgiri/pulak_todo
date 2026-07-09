import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pulak_todo/app/core/theme/theme_controller.dart';
import 'package:pulak_todo/app/routes/app_routes.dart';
import 'package:pulak_todo/features/habits/presentation/controllers/habit_controller.dart';

class HabitListView extends StatelessWidget {
  const HabitListView({super.key});

  @override
  Widget build(BuildContext context) {
    final tc = Get.find<ThemeController>();
    final ctrl = Get.find<HabitController>();

    return Obx(() => Scaffold(
          backgroundColor: tc.bgColor,
          appBar: AppBar(
            backgroundColor: tc.bgColor,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Habits',
                  style: GoogleFonts.inter(
                      color: tc.textColor,
                      fontSize: 20,
                      fontWeight: FontWeight.bold),
                ),
                Text(
                  '${ctrl.todayCompletions.values.where((v) => v).length}/${ctrl.habits.length} done today',
                  style: GoogleFonts.inter(
                      color: tc.subtextColor, fontSize: 11),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: Icon(Icons.add, color: tc.primaryColor),
                onPressed: () => Get.toNamed(AppRoutes.habitCreate),
              ),
            ],
          ),
          body: ctrl.isLoading.value
              ? Center(
                  child: CircularProgressIndicator(color: tc.primaryColor))
              : ctrl.habits.isEmpty
                  ? _EmptyState(tc: tc)
                  : Column(
                      children: [
                        if (ctrl.habits.isNotEmpty) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                            child: Row(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: ctrl.habits.isEmpty
                                          ? 0
                                          : ctrl.todayCompletions.values
                                                  .where((v) => v)
                                                  .length /
                                              ctrl.habits.length,
                                      backgroundColor: tc.surfaceColor,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          tc.primaryColor),
                                      minHeight: 6,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  '${(ctrl.habits.isEmpty ? 0 : ctrl.todayCompletions.values.where((v) => v).length * 100 ~/ ctrl.habits.length)}%',
                                  style: GoogleFonts.inter(
                                      color: tc.primaryColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: ctrl.habits.length,
                            itemBuilder: (_, i) => _HabitCard(
                              habit: ctrl.habits[i],
                              ctrl: ctrl,
                              tc: tc,
                              index: i,
                            ),
                          ),
                        ),
                      ],
                    ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => Get.toNamed(AppRoutes.habitCreate),
            backgroundColor: tc.primaryColor,
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ));
  }
}

class _HabitCard extends StatelessWidget {
  final dynamic habit;
  final HabitController ctrl;
  final ThemeController tc;
  final int index;

  const _HabitCard({
    required this.habit,
    required this.ctrl,
    required this.tc,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final isCompleted = ctrl.todayCompletions[habit.id] ?? false;
    final completionRate = ctrl.getCompletionRate(habit.id);
    final habitColor = Color(habit.colorValue);

    return GestureDetector(
      onLongPress: () => _showActions(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: tc.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCompleted ? habitColor.withAlpha(120) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: habitColor.withAlpha(40),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.loop, color: habitColor, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: GoogleFonts.inter(
                        color: tc.textColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        decoration: isCompleted ? TextDecoration.lineThrough : null,
                        decorationColor: tc.subtextColor,
                      ),
                    ),
                    if (habit.description != null &&
                        habit.description!.isNotEmpty)
                      Text(
                        habit.description!,
                        style: GoogleFonts.inter(
                            color: tc.subtextColor, fontSize: 11),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.local_fire_department,
                          size: 13,
                          color: habit.currentStreak > 0
                              ? Colors.orange
                              : tc.subtextColor,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${habit.currentStreak}d',
                          style: GoogleFonts.inter(
                              color: tc.subtextColor, fontSize: 11),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          Icons.emoji_events,
                          size: 13,
                          color: habit.longestStreak > 0
                              ? const Color(0xFFFFC107)
                              : tc.subtextColor,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          'Best ${habit.longestStreak}d',
                          style: GoogleFonts.inter(
                              color: tc.subtextColor, fontSize: 11),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: completionRate,
                              backgroundColor: tc.surfaceColor,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  habitColor),
                              minHeight: 4,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${(completionRate * 100).toStringAsFixed(0)}%',
                          style: GoogleFonts.inter(
                              color: tc.subtextColor, fontSize: 10),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () => ctrl.toggleHabitForToday(habit.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: isCompleted ? habitColor : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(color: habitColor, width: 2),
                  ),
                  child: Icon(
                    isCompleted ? Icons.check_rounded : Icons.add,
                    color: isCompleted ? Colors.white : habitColor,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate(delay: Duration(milliseconds: index * 60)).fadeIn().slideY(begin: 0.05);
  }

  void _showActions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: tc.cardColor,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Wrap(
        children: [
          ListTile(
            leading: Icon(Icons.edit, color: tc.primaryColor),
            title: Text('Edit', style: GoogleFonts.inter(color: tc.textColor)),
            onTap: () {
              Get.back();
              Get.toNamed(AppRoutes.habitEdit, arguments: habit);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: Colors.red),
            title: Text('Delete',
                style: GoogleFonts.inter(color: Colors.red)),
            onTap: () {
              Get.back();
              ctrl.deleteHabit(habit.id);
            },
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final ThemeController tc;
  const _EmptyState({required this.tc});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.loop, size: 72, color: tc.subtextColor.withAlpha(80)),
            const SizedBox(height: 20),
            Text(
              'No habits yet',
              style: GoogleFonts.inter(
                  color: tc.textColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Build great habits one day at a time',
              style:
                  GoogleFonts.inter(color: tc.subtextColor, fontSize: 13),
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: () => Get.toNamed(AppRoutes.habitCreate),
              icon: const Icon(Icons.add),
              label: Text(
                'Create First Habit',
                style: GoogleFonts.inter(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ).animate().fadeIn(duration: 400.ms);
}
