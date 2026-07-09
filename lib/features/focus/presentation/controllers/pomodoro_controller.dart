import 'dart:async';
import 'package:get/get.dart';
import 'package:pulak_todo/app/core/utils/date_utils.dart';

class PomodoroController extends GetxController {
  final isRunning = false.obs;
  final isPaused = false.obs;
  final currentPhase = 'work'.obs; // 'work', 'short_break', 'long_break'
  final remainingSeconds = (25 * 60).obs;
  final sessionCount = 0.obs;
  final workMinutes = 25.obs;
  final shortBreakMinutes = 5.obs;
  final longBreakMinutes = 15.obs;

  Timer? _timer;

  double get progress {
    final total = _totalForPhase;
    if (total == 0) return 0;
    return 1.0 - (remainingSeconds.value / total);
  }

  String get phaseLabel {
    switch (currentPhase.value) {
      case 'short_break': return 'Short Break';
      case 'long_break': return 'Long Break';
      default: return 'Work';
    }
  }

  int get _totalForPhase {
    switch (currentPhase.value) {
      case 'short_break': return shortBreakMinutes.value * 60;
      case 'long_break': return longBreakMinutes.value * 60;
      default: return workMinutes.value * 60;
    }
  }

  String get timeDisplay => AppDateUtils.formatDuration(remainingSeconds.value);

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  void start() {
    if (isRunning.value) return;
    isRunning.value = true;
    isPaused.value = false;
    _startTimer();
  }

  void pause() {
    _timer?.cancel();
    isPaused.value = true;
  }

  void resume() {
    if (!isRunning.value) return;
    isPaused.value = false;
    _startTimer();
  }

  void stop() {
    _timer?.cancel();
    isRunning.value = false;
    isPaused.value = false;
    _resetForPhase();
  }

  void skipPhase() {
    stop();
    _advancePhase();
    _resetForPhase();
  }

  void setWorkMinutes(int m) {
    stop();
    workMinutes.value = m;
    if (currentPhase.value == 'work') _resetForPhase();
  }

  void setShortBreakMinutes(int m) {
    stop();
    shortBreakMinutes.value = m;
    if (currentPhase.value == 'short_break') _resetForPhase();
  }

  void setLongBreakMinutes(int m) {
    stop();
    longBreakMinutes.value = m;
    if (currentPhase.value == 'long_break') _resetForPhase();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (remainingSeconds.value <= 0) {
        _onPhaseComplete();
      } else {
        remainingSeconds.value--;
      }
    });
  }

  void _onPhaseComplete() {
    _timer?.cancel();
    isRunning.value = false;
    if (currentPhase.value == 'work') sessionCount.value++;
    Get.snackbar('⏱ $phaseLabel Complete!', 'Time to switch.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3));
    _advancePhase();
    _resetForPhase();
  }

  void _advancePhase() {
    if (currentPhase.value == 'work') {
      currentPhase.value = sessionCount.value % 4 == 0 ? 'long_break' : 'short_break';
    } else {
      currentPhase.value = 'work';
    }
  }

  void _resetForPhase() {
    remainingSeconds.value = _totalForPhase;
  }
}
