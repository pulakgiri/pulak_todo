import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pulak_todo/app/core/constants/app_colors.dart';
import 'package:pulak_todo/app/core/theme/theme_controller.dart';
import 'package:pulak_todo/features/focus/presentation/controllers/pomodoro_controller.dart';

class PomodoroView extends StatelessWidget {
  const PomodoroView({super.key});

  @override
  Widget build(BuildContext context) {
    final tc = Get.find<ThemeController>();
    final ctrl = Get.find<PomodoroController>();

    return Scaffold(
      backgroundColor: tc.bgColor,
      appBar: AppBar(
        backgroundColor: tc.bgColor,
        title: Text('Pomodoro', style: GoogleFonts.inter(color: tc.textColor, fontWeight: FontWeight.bold)),
      ),
      body: Obx(() {
        final phaseColor = ctrl.currentPhase.value == 'work'
            ? tc.primaryColor
            : ctrl.currentPhase.value == 'short_break'
                ? AppColors.priorityLow
                : AppColors.priorityMedium;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Phase tabs
              Row(
                children: [
                  _PhaseTab(label: 'Work', phase: 'work', ctrl: ctrl, tc: tc),
                  _PhaseTab(label: 'Short Break', phase: 'short_break', ctrl: ctrl, tc: tc),
                  _PhaseTab(label: 'Long Break', phase: 'long_break', ctrl: ctrl, tc: tc),
                ],
              ),
              const SizedBox(height: 24),
              // Sessions
              AutoSizeText('${ctrl.sessionCount.value} sessions completed',
                  style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 13),
                  maxLines: 1, minFontSize: 10),
              const SizedBox(height: 32),
              // Timer circle
              SizedBox(
                width: 220,
                height: 220,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 220,
                      height: 220,
                      child: CircularProgressIndicator(
                        value: ctrl.progress,
                        strokeWidth: 10,
                        backgroundColor: tc.surfaceColor,
                        valueColor: AlwaysStoppedAnimation<Color>(phaseColor),
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AutoSizeText(ctrl.timeDisplay,
                            style: GoogleFonts.inter(
                              color: tc.textColor,
                              fontSize: 48,
                              fontWeight: FontWeight.w200,
                            ),
                            maxLines: 1,
                            minFontSize: 28),
                        AutoSizeText(ctrl.phaseLabel,
                            style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 12),
                            maxLines: 1, minFontSize: 9),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              // Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (ctrl.isRunning.value) ...[
                    IconButton(
                      onPressed: ctrl.stop,
                      icon: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: tc.surfaceColor, shape: BoxShape.circle),
                        child: Icon(Icons.stop, color: tc.textColor, size: 24),
                      ),
                      iconSize: 44,
                    ),
                    const SizedBox(width: 16),
                  ],
                  GestureDetector(
                    onTap: ctrl.isRunning.value
                        ? (ctrl.isPaused.value ? ctrl.resume : ctrl.pause)
                        : ctrl.start,
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(color: phaseColor, shape: BoxShape.circle),
                      child: Icon(
                        ctrl.isRunning.value
                            ? (ctrl.isPaused.value ? Icons.play_arrow : Icons.pause)
                            : Icons.play_arrow,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),
                  if (ctrl.isRunning.value) ...[
                    const SizedBox(width: 16),
                    IconButton(
                      onPressed: ctrl.skipPhase,
                      icon: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: tc.surfaceColor, shape: BoxShape.circle),
                        child: Icon(Icons.skip_next, color: tc.textColor, size: 24),
                      ),
                      iconSize: 44,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 32),
              // Duration settings
              if (!ctrl.isRunning.value) ...[
                _DurationSetting(tc: tc, label: 'Work Duration', value: ctrl.workMinutes.value, min: 5, max: 90, onChanged: ctrl.setWorkMinutes),
                _DurationSetting(tc: tc, label: 'Short Break', value: ctrl.shortBreakMinutes.value, min: 1, max: 30, onChanged: ctrl.setShortBreakMinutes),
                _DurationSetting(tc: tc, label: 'Long Break', value: ctrl.longBreakMinutes.value, min: 5, max: 60, onChanged: ctrl.setLongBreakMinutes),
              ],
            ],
          ),
        );
      }),
    );
  }
}

class _PhaseTab extends StatelessWidget {
  final String label, phase;
  final PomodoroController ctrl;
  final ThemeController tc;
  const _PhaseTab({required this.label, required this.phase, required this.ctrl, required this.tc});

  @override
  Widget build(BuildContext context) {
    final selected = ctrl.currentPhase.value == phase;
    return Expanded(
      child: GestureDetector(
        onTap: () { if (!ctrl.isRunning.value) { ctrl.currentPhase.value = phase; ctrl.stop(); } },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? tc.primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(label,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: selected ? Colors.white : tc.subtextColor,
                fontSize: 12,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              )),
        ),
      ),
    );
  }
}

class _DurationSetting extends StatelessWidget {
  final ThemeController tc;
  final String label;
  final int value, min, max;
  final void Function(int) onChanged;
  const _DurationSetting({required this.tc, required this.label, required this.value, required this.min, required this.max, required this.onChanged});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Expanded(child: Text(label, style: GoogleFonts.inter(color: tc.textColor, fontSize: 14))),
        Text('${value}m', style: GoogleFonts.inter(color: tc.primaryColor, fontWeight: FontWeight.bold, fontSize: 14)),
        Expanded(
          flex: 2,
          child: Slider(
            value: value.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: max - min,
            activeColor: tc.primaryColor,
            onChanged: (v) => onChanged(v.toInt()),
          ),
        ),
      ],
    ),
  );
}
