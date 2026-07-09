import 'dart:async';
import 'package:get/get.dart';
import 'package:pulak_todo/app/core/utils/date_utils.dart';
import 'package:pulak_todo/shared/models/task_model.dart';

class FocusController extends GetxController {
  final isRunning = false.obs;
  final isPaused = false.obs;
  final selectedMinutes = 25.obs;
  final remainingSeconds = (25 * 60).obs;
  final totalSeconds = (25 * 60).obs;
  final currentTask = Rx<TaskModel?>(null);

  Timer? _timer;

  double get progress {
    final total = totalSeconds.value;
    if (total == 0) return 0;
    return 1.0 - (remainingSeconds.value / total);
  }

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
    remainingSeconds.value = selectedMinutes.value * 60;
  }

  void setDuration(int minutes) {
    stop();
    selectedMinutes.value = minutes;
    totalSeconds.value = minutes * 60;
    remainingSeconds.value = minutes * 60;
  }

  void setTask(TaskModel? t) {
    currentTask.value = t;
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (remainingSeconds.value <= 0) {
        _onComplete();
      } else {
        remainingSeconds.value--;
      }
    });
  }

  void _onComplete() {
    stop();
    Get.snackbar(
      '🎉 Focus Complete!',
      'Great work! You focused for ${selectedMinutes.value} minutes.',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 4),
    );
  }

  String get timeDisplay => AppDateUtils.formatDuration(remainingSeconds.value);
}
