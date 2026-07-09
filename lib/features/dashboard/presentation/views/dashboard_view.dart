import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pulak_todo/app/core/constants/app_colors.dart';
import 'package:pulak_todo/app/core/constants/app_constants.dart';
import 'package:pulak_todo/app/core/theme/theme_controller.dart';
import 'package:pulak_todo/app/core/utils/date_utils.dart';
import 'package:pulak_todo/app/routes/app_routes.dart';
import 'package:pulak_todo/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:pulak_todo/shared/widgets/stat_card.dart';
import 'package:pulak_todo/shared/widgets/task_card.dart';
import 'package:pulak_todo/features/tasks/presentation/controllers/task_controller.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final tc = Get.find<ThemeController>();
    final dc = Get.find<DashboardController>();

    return Obx(() => Scaffold(
          backgroundColor: tc.bgColor,
          appBar: AppBar(
            backgroundColor: tc.bgColor,
            title: AutoSizeText(
              '${dc.greetingMessage}, Pulak 👋',
              style: GoogleFonts.inter(
                color: tc.textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              minFontSize: 13,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              IconButton(
                icon: Icon(Icons.settings_outlined, color: tc.textColor),
                onPressed: () => Get.toNamed(AppRoutes.settings),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () async => dc.refresh(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stat cards grid
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.6,
                    children: [
                      StatCard(
                          title: 'Total',
                          value: '${dc.totalTasks.value}',
                          icon: Icons.task_alt,
                          color: const Color(0xFF2196F3)),
                      StatCard(
                          title: 'Today',
                          value: '${dc.todayCount.value}',
                          icon: Icons.today,
                          color: const Color(0xFFFF9800)),
                      StatCard(
                          title: 'Pending',
                          value: '${dc.pendingCount.value}',
                          icon: Icons.hourglass_empty,
                          color: const Color(0xFF9C27B0)),
                      StatCard(
                          title: 'Done',
                          value: '${dc.completedCount.value}',
                          icon: Icons.check_circle,
                          color: AppColors.priorityLow),
                      StatCard(
                          title: 'Overdue',
                          value: '${dc.overdueCount.value}',
                          icon: Icons.warning_amber,
                          color: AppColors.priorityCritical),
                      StatCard(
                          title: 'Score',
                          value:
                              '${dc.productivityScore.value.toStringAsFixed(0)}%',
                          icon: Icons.star,
                          color: const Color(0xFFFFC107)),
                    ],
                  ).animate().fadeIn(duration: 500.ms),

                  const SizedBox(height: 20),

                  // Quick actions
                  AutoSizeText('Quick Actions',
                      style: GoogleFonts.inter(
                          color: tc.textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                      maxLines: 1,
                      minFontSize: 12),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _QuickAction(
                          label: 'Add Task',
                          icon: Icons.add_task,
                          color: tc.primaryColor,
                          onTap: () => Get.toNamed(AppRoutes.taskCreate)),
                      const SizedBox(width: 10),
                      _QuickAction(
                          label: 'Add Habit',
                          icon: Icons.loop,
                          color: tc.secondaryColor,
                          onTap: () => Get.toNamed(AppRoutes.habitCreate)),
                      const SizedBox(width: 10),
                      _QuickAction(
                          label: 'Calendar',
                          icon: Icons.calendar_today,
                          color: const Color(0xFF00BCD4),
                          onTap: () => Get.toNamed(AppRoutes.calendar)),
                      const SizedBox(width: 10),
                      _QuickAction(
                          label: 'Stats',
                          icon: Icons.bar_chart,
                          color: const Color(0xFF9C27B0),
                          onTap: () => Get.toNamed(AppRoutes.statistics)),
                    ],
                  ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2),

                  const SizedBox(height: 20),

                  // Daily progress
                  AutoSizeText('Today\'s Progress',
                      style: GoogleFonts.inter(
                          color: tc.textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                      maxLines: 1,
                      minFontSize: 12),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: tc.cardColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(AppDateUtils.formatMonthYear(DateTime.now()),
                                style: GoogleFonts.inter(
                                    color: tc.subtextColor, fontSize: 12)),
                            Text(
                                '${(dc.dailyProgress.value * 100).toStringAsFixed(0)}%',
                                style: GoogleFonts.inter(
                                    color: tc.primaryColor,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: dc.dailyProgress.value,
                            backgroundColor: tc.surfaceColor,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(tc.primaryColor),
                            minHeight: 8,
                          ),
                        ),
                        const SizedBox(height: 8),
                        AutoSizeText(
                          '${dc.todayCount.value} tasks today · ${dc.habitStreak.value} day habit streak 🔥',
                          style: GoogleFonts.inter(
                              color: tc.subtextColor, fontSize: 12),
                          maxLines: 1,
                          minFontSize: 9,
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 700.ms),

                  const SizedBox(height: 20),

                  // Recent tasks
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AutoSizeText('Recent Tasks',
                          style: GoogleFonts.inter(
                              color: tc.textColor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold),
                          maxLines: 1,
                          minFontSize: 12),
                      TextButton(
                        onPressed: () => Get.toNamed(AppRoutes.taskList),
                        child: Text('See All',
                            style: GoogleFonts.inter(
                                color: tc.primaryColor, fontSize: 13)),
                      ),
                    ],
                  ),
                  if (dc.recentTasks.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: AutoSizeText(
                          AppConstants.motivationalQuotes[
                              DateTime.now().second %
                                  AppConstants.motivationalQuotes.length],
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                              color: tc.subtextColor,
                              fontSize: 13,
                              fontStyle: FontStyle.italic),
                          maxLines: 3,
                          minFontSize: 10,
                        ),
                      ),
                    )
                  else
                    ...dc.recentTasks.map((t) => TaskCard(
                          task: t,
                          onTap: () =>
                              Get.toNamed(AppRoutes.taskDetail, arguments: t),
                          onToggle: () =>
                              Get.find<TaskController>().toggleComplete(t.id),
                        )),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ));
  }
}

class _QuickAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction(
      {required this.label,
      required this.icon,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: color.withAlpha(30),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withAlpha(80)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 4),
              AutoSizeText(label,
                  style: GoogleFonts.inter(
                      color: color, fontSize: 10, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  minFontSize: 8),
            ],
          ),
        ),
      ),
    );
  }
}
