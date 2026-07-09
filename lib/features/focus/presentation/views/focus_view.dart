import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pulak_todo/app/core/theme/theme_controller.dart';
import 'package:pulak_todo/features/focus/presentation/controllers/focus_controller.dart';
import 'package:pulak_todo/features/tasks/presentation/controllers/task_controller.dart';

class FocusView extends StatelessWidget {
  const FocusView({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<FocusController>();
    const bg = Color(0xFF0F0D2E);
    const primary = Color(0xFF6C63FF);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        title: Text(
          'Focus Mode',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          Obx(() => ctrl.currentTask.value != null
              ? const SizedBox.shrink()
              : TextButton.icon(
                  onPressed: () => _selectTask(context, ctrl),
                  icon: const Icon(Icons.add_task, color: primary, size: 18),
                  label: Text(
                    'Pick Task',
                    style: GoogleFonts.inter(color: primary, fontSize: 13),
                  ),
                )),
        ],
      ),
      body: Obx(() => Column(
            children: [
              if (ctrl.currentTask.value != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: primary.withAlpha(30),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: primary.withAlpha(80)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.task_alt, color: primary, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          ctrl.currentTask.value!.title,
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => ctrl.setTask(null),
                        child: const Icon(Icons.close, color: Colors.white54, size: 18),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 300.ms),

              const Spacer(),

              SizedBox(
                width: 240,
                height: 240,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 240,
                      height: 240,
                      child: CircularProgressIndicator(
                        value: ctrl.progress,
                        strokeWidth: 10,
                        backgroundColor: Colors.white.withAlpha(20),
                        valueColor: const AlwaysStoppedAnimation<Color>(primary),
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AutoSizeText(
                          ctrl.timeDisplay,
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 56,
                            fontWeight: FontWeight.w100,
                            letterSpacing: 2,
                          ),
                          maxLines: 1,
                          minFontSize: 32,
                        ),
                        const SizedBox(height: 4),
                        AutoSizeText(
                          ctrl.isRunning.value
                              ? (ctrl.isPaused.value ? 'Paused' : 'Focusing...')
                              : 'Ready to focus',
                          style: GoogleFonts.inter(color: Colors.white54, fontSize: 13),
                          maxLines: 1,
                          minFontSize: 10,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              if (!ctrl.isRunning.value) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [15, 25, 45, 60, 90].map((m) {
                    final selected = ctrl.selectedMinutes.value == m;
                    return GestureDetector(
                      onTap: () => ctrl.setDuration(m),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected ? primary : Colors.white.withAlpha(15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: selected ? primary : Colors.white24),
                        ),
                        child: Text(
                          '${m}m',
                          style: GoogleFonts.inter(
                            color: selected ? Colors.white : Colors.white54,
                            fontSize: 13,
                            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                TextButton.icon(
                  onPressed: () => _selectTask(context, ctrl),
                  icon: const Icon(Icons.task_alt, color: primary, size: 16),
                  label: Text(
                    ctrl.currentTask.value == null
                        ? 'Link to a task (optional)'
                        : 'Change task',
                    style: GoogleFonts.inter(color: primary, fontSize: 12),
                  ),
                ),
              ],

              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (ctrl.isRunning.value) ...[
                    _ControlButton(
                      icon: Icons.stop_rounded,
                      onTap: ctrl.stop,
                      color: Colors.white.withAlpha(30),
                      iconColor: Colors.white,
                      size: 56,
                    ),
                    const SizedBox(width: 20),
                  ],
                  _ControlButton(
                    icon: ctrl.isRunning.value
                        ? (ctrl.isPaused.value ? Icons.play_arrow_rounded : Icons.pause_rounded)
                        : Icons.play_arrow_rounded,
                    onTap: ctrl.isRunning.value
                        ? (ctrl.isPaused.value ? ctrl.resume : ctrl.pause)
                        : ctrl.start,
                    color: primary,
                    iconColor: Colors.white,
                    size: 72,
                  ),
                ],
              ),

              const Spacer(),

              Padding(
                padding: const EdgeInsets.only(bottom: 32),
                child: Text(
                  ctrl.isRunning.value && !ctrl.isPaused.value
                      ? 'Stay focused. You got this!'
                      : '"The secret of getting ahead is getting started."',
                  style: GoogleFonts.inter(
                    color: Colors.white30,
                    fontSize: 11,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          )),
    );
  }

  void _selectTask(BuildContext context, FocusController ctrl) {
    final tc = Get.find<ThemeController>();
    final taskCtrl = Get.find<TaskController>();
    showModalBottomSheet(
      context: context,
      backgroundColor: tc.cardColor,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      isScrollControlled: true,
      builder: (_) {
        final pendingTasks = taskCtrl.tasks.where((t) => !t.isCompleted).toList();
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.5,
          maxChildSize: 0.85,
          builder: (_, scroll) => Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: tc.subtextColor.withAlpha(80),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  'Select Task to Focus On',
                  style: GoogleFonts.inter(
                    color: tc.textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(
                child: pendingTasks.isEmpty
                    ? Center(
                        child: Text('No pending tasks',
                            style: GoogleFonts.inter(color: tc.subtextColor)),
                      )
                    : ListView.builder(
                        controller: scroll,
                        itemCount: pendingTasks.length,
                        itemBuilder: (_, i) {
                          final t = pendingTasks[i];
                          return ListTile(
                            leading: Icon(Icons.radio_button_unchecked,
                                color: tc.primaryColor, size: 20),
                            title: Text(t.title,
                                style: GoogleFonts.inter(color: tc.textColor, fontSize: 14)),
                            subtitle: t.dueDate != null
                                ? Text(
                                    'Due ${t.dueDate!.day}/${t.dueDate!.month}',
                                    style: GoogleFonts.inter(
                                        color: tc.subtextColor, fontSize: 11))
                                : null,
                            onTap: () {
                              ctrl.setTask(t);
                              Get.back();
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  final Color iconColor;
  final double size;

  const _ControlButton({
    required this.icon,
    required this.onTap,
    required this.color,
    required this.iconColor,
    required this.size,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Icon(icon, color: iconColor, size: size * 0.5),
        ),
      );
}
