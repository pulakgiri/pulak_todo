import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pulak_todo/app/core/constants/app_colors.dart';
import 'package:pulak_todo/app/core/theme/theme_controller.dart';
import 'package:pulak_todo/app/core/utils/date_utils.dart';
import 'package:pulak_todo/app/routes/app_routes.dart';
import 'package:pulak_todo/features/categories/presentation/controllers/category_controller.dart';
import 'package:pulak_todo/features/tasks/presentation/controllers/task_controller.dart';
import 'package:pulak_todo/shared/models/task_model.dart';

class TaskDetailView extends StatelessWidget {
  final TaskModel task;
  const TaskDetailView({super.key, required this.task});

  Color _priorityColor() {
    switch (task.priority) {
      case TaskPriority.low: return AppColors.priorityLow;
      case TaskPriority.high: return AppColors.priorityHigh;
      case TaskPriority.critical: return AppColors.priorityCritical;
      default: return AppColors.priorityMedium;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tc = Get.find<ThemeController>();
    final ctrl = Get.find<TaskController>();
    final catCtrl = Get.find<CategoryController>();
    final priColor = _priorityColor();

    return Scaffold(
      backgroundColor: tc.bgColor,
      appBar: AppBar(
        backgroundColor: tc.bgColor,
        title: Text('Task Detail', style: GoogleFonts.inter(color: tc.textColor, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Icon(Icons.edit_outlined, color: tc.textColor),
            onPressed: () => Get.toNamed(AppRoutes.taskEdit, arguments: task),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.priorityCritical),
            onPressed: () => showDialog(
              context: context,
              builder: (_) => AlertDialog(
                backgroundColor: tc.cardColor,
                title: Text('Delete Task?', style: GoogleFonts.inter(color: tc.textColor)),
                content: Text('This action cannot be undone.', style: GoogleFonts.inter(color: tc.subtextColor)),
                actions: [
                  TextButton(onPressed: Get.back, child: Text('Cancel', style: GoogleFonts.inter(color: tc.subtextColor))),
                  TextButton(
                    onPressed: () { ctrl.deleteTask(task.id); Get.until((r) => r.isFirst); },
                    child: Text('Delete', style: GoogleFonts.inter(color: AppColors.priorityCritical)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: tc.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: priColor.withAlpha(100)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: priColor.withAlpha(30),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: priColor),
                        ),
                        child: Text(
                          task.priority.name.toUpperCase(),
                          style: GoogleFonts.inter(color: priColor, fontSize: 11, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const Spacer(),
                      Icon(task.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                          color: task.isCompleted ? AppColors.priorityLow : tc.subtextColor),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(task.title,
                      style: GoogleFonts.inter(
                        color: tc.textColor,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                      )),
                  if (task.description != null && task.description!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(task.description!, style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 14)),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () { ctrl.toggleComplete(task.id); Get.back(); },
                      icon: Icon(task.isCompleted ? Icons.undo : Icons.check),
                      label: Text(task.isCompleted ? 'Mark Incomplete' : 'Mark Complete',
                          style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: task.isCompleted ? tc.subtextColor : AppColors.priorityLow,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms),

            const SizedBox(height: 16),

            // Info cards
            _InfoCard(tc: tc, children: [
              if (task.dueDate != null) _InfoRow(tc: tc, icon: Icons.calendar_today, label: 'Due Date', value: AppDateUtils.formatDate(task.dueDate!)),
              if (task.dueTime != null) _InfoRow(tc: tc, icon: Icons.access_time, label: 'Due Time', value: AppDateUtils.formatTime(task.dueTime!)),
              _InfoRow(tc: tc, icon: Icons.label, label: 'Category', value: catCtrl.getCategoryName(task.categoryId)),
              if (task.reminderTime != null) _InfoRow(tc: tc, icon: Icons.notifications, label: 'Reminder', value: AppDateUtils.formatDateTime(task.reminderTime!)),
              _InfoRow(tc: tc, icon: Icons.repeat, label: 'Repeat', value: task.repeatType.name[0].toUpperCase() + task.repeatType.name.substring(1)),
            ]).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1),

            if (task.notes != null && task.notes!.isNotEmpty) ...[
              const SizedBox(height: 12),
              _InfoCard(tc: tc, children: [
                Text('Notes', style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 12, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text(task.notes!, style: GoogleFonts.inter(color: tc.textColor, fontSize: 14)),
              ]).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1),
            ],

            const SizedBox(height: 12),
            _InfoCard(tc: tc, children: [
              _InfoRow(tc: tc, icon: Icons.add_circle, label: 'Created', value: AppDateUtils.formatDateTime(task.createdAt)),
              _InfoRow(tc: tc, icon: Icons.update, label: 'Updated', value: AppDateUtils.timeAgo(task.updatedAt)),
              if (task.completedAt != null) _InfoRow(tc: tc, icon: Icons.check_circle, label: 'Completed', value: AppDateUtils.formatDateTime(task.completedAt!)),
            ]).animate().fadeIn(duration: 700.ms).slideY(begin: 0.1),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final ThemeController tc;
  final List<Widget> children;
  const _InfoCard({required this.tc, required this.children});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: tc.cardColor, borderRadius: BorderRadius.circular(16)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
  );
}

class _InfoRow extends StatelessWidget {
  final ThemeController tc;
  final IconData icon;
  final String label, value;
  const _InfoRow({required this.tc, required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Icon(icon, size: 16, color: tc.primaryColor),
        const SizedBox(width: 10),
        Text('$label  ', style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 13)),
        Expanded(child: Text(value, style: GoogleFonts.inter(color: tc.textColor, fontSize: 13, fontWeight: FontWeight.w600))),
      ],
    ),
  );
}
