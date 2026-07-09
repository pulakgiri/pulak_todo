import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pulak_todo/app/core/constants/app_colors.dart';
import 'package:pulak_todo/app/core/theme/theme_controller.dart';
import 'package:pulak_todo/app/core/utils/date_utils.dart';
import 'package:pulak_todo/shared/models/task_model.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback? onTap;
  final VoidCallback? onToggle;
  final bool showDate;

  const TaskCard({
    super.key,
    required this.task,
    this.onTap,
    this.onToggle,
    this.showDate = true,
  });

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
    final priColor = _priorityColor();
    final isOverdue = !task.isCompleted && AppDateUtils.isOverdue(task.dueDate);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: tc.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border(left: BorderSide(color: priColor, width: 4)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              GestureDetector(
                onTap: onToggle,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: priColor, width: 2),
                    color: task.isCompleted ? priColor : Colors.transparent,
                  ),
                  child: task.isCompleted
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AutoSizeText(
                      task.title,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: task.isCompleted ? tc.subtextColor : tc.textColor,
                        decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                      ),
                      maxLines: 1,
                      minFontSize: 11,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (showDate && task.dueDate != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 11,
                            color: isOverdue ? AppColors.error : tc.subtextColor,
                          ),
                          const SizedBox(width: 4),
                          AutoSizeText(
                            AppDateUtils.formatDate(task.dueDate!),
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: isOverdue ? AppColors.error : tc.subtextColor,
                              fontWeight: isOverdue ? FontWeight.w600 : FontWeight.normal,
                            ),
                            maxLines: 1,
                            minFontSize: 9,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (isOverdue) ...[
                            const SizedBox(width: 4),
                            const Icon(Icons.warning_amber, size: 11, color: AppColors.error),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.05);
  }
}
