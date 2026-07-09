import 'package:get/get.dart';
import 'package:pulak_todo/app/core/utils/date_utils.dart';
import 'package:pulak_todo/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:pulak_todo/shared/models/task_model.dart';
import 'package:pulak_todo/shared/models/category_model.dart';

class TaskController extends GetxController {
  final TaskRepositoryImpl _taskRepository;

  TaskController({TaskRepositoryImpl? taskRepository})
      : _taskRepository = taskRepository ?? TaskRepositoryImpl();

  final tasks = <TaskModel>[].obs;
  final categories = <CategoryModel>[].obs;
  final filteredTasks = <TaskModel>[].obs;
  final searchQuery = ''.obs;
  final selectedFilter = 'all'.obs;
  final sortBy = 'dueDate'.obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadTasks();
  }

  void loadTasks() {
    isLoading.value = true;
    final allTasks = _taskRepository.getActiveTasks();
    tasks.assignAll(allTasks);
    categories.assignAll(_taskRepository.getCategories());
    _applyFilters();
    isLoading.value = false;
  }

  Future<void> createTask(TaskModel t) async {
    await _taskRepository.createTask(t);
    loadTasks();
  }

  Future<void> updateTask(TaskModel t) async {
    await _taskRepository.updateTask(t);
    loadTasks();
  }

  Future<void> deleteTask(String id) async {
    await _taskRepository.deleteTask(id);
    loadTasks();
  }

  Future<void> toggleComplete(String id) async {
    await _taskRepository.toggleComplete(id);
    loadTasks();
  }

  void search(String q) {
    searchQuery.value = q;
    _applyFilters();
  }

  void setFilter(String f) {
    selectedFilter.value = f;
    _applyFilters();
  }

  void setSortBy(String s) {
    sortBy.value = s;
    _applyFilters();
  }

  void _applyFilters() {
    List<TaskModel> result = tasks.toList();
    final q = searchQuery.value.toLowerCase();
    if (q.isNotEmpty) {
      result = result.where((t) => t.title.toLowerCase().contains(q)).toList();
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    switch (selectedFilter.value) {
      case 'today':
        result = result
            .where((t) => !t.isCompleted && t.dueDate != null && AppDateUtils.isSameDay(t.dueDate!, today))
            .toList();
        break;
      case 'week':
        result = result.where((t) => !t.isCompleted && AppDateUtils.isThisWeek(t.dueDate)).toList();
        break;
      case 'overdue':
        result = result.where((t) => !t.isCompleted && AppDateUtils.isOverdue(t.dueDate)).toList();
        break;
      case 'completed':
        result = result.where((t) => t.isCompleted).toList();
        break;
      default:
        break;
    }
    switch (sortBy.value) {
      case 'priority':
        result.sort((a, b) => b.priority.index.compareTo(a.priority.index));
        break;
      case 'created':
        result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'alphabetical':
        result.sort((a, b) => a.title.compareTo(b.title));
        break;
      default: // dueDate
        result.sort((a, b) {
          if (a.dueDate == null && b.dueDate == null) return 0;
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;
          return a.dueDate!.compareTo(b.dueDate!);
        });
    }
    filteredTasks.assignAll(result);
  }

  List<TaskModel> getTasksForDate(DateTime d) {
    return tasks.where((t) => t.dueDate != null && AppDateUtils.isSameDay(t.dueDate!, d)).toList();
  }

  Map<String, List<TaskModel>> getGroupedTasks() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final active = tasks.where((t) => !t.isCompleted).toList();
    return {
      'overdue': active.where((t) => AppDateUtils.isOverdue(t.dueDate)).toList(),
      'today': active.where((t) => t.dueDate != null && AppDateUtils.isSameDay(t.dueDate!, today)).toList(),
      'tomorrow': active.where((t) => t.dueDate != null && AppDateUtils.isSameDay(t.dueDate!, tomorrow)).toList(),
      'thisWeek': active.where((t) => t.dueDate != null && !AppDateUtils.isSameDay(t.dueDate!, today) && !AppDateUtils.isSameDay(t.dueDate!, tomorrow) && AppDateUtils.isThisWeek(t.dueDate)).toList(),
      'later': active.where((t) => t.dueDate != null && t.dueDate!.isAfter(today.add(const Duration(days: 7)))).toList(),
      'noDate': active.where((t) => t.dueDate == null).toList(),
      'completed': tasks.where((t) => t.isCompleted).toList(),
    };
  }
}
