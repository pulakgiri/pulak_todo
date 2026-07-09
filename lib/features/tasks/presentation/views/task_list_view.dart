import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pulak_todo/app/core/constants/app_colors.dart';
import 'package:pulak_todo/app/core/theme/theme_controller.dart';
import 'package:pulak_todo/app/routes/app_routes.dart';
import 'package:pulak_todo/features/tasks/presentation/controllers/task_controller.dart';
import 'package:pulak_todo/shared/models/task_model.dart';
import 'package:pulak_todo/shared/widgets/task_card.dart';

class TaskListView extends StatelessWidget {
  const TaskListView({super.key});

  @override
  Widget build(BuildContext context) {
    final tc = Get.find<ThemeController>();
    final ctrl = Get.find<TaskController>();

    return Obx(() => Scaffold(
      backgroundColor: tc.bgColor,
      appBar: AppBar(
        backgroundColor: tc.bgColor,
        title: Text('Tasks', style: GoogleFonts.inter(color: tc.textColor, fontSize: 20, fontWeight: FontWeight.bold)),
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.sort, color: tc.textColor),
            color: tc.cardColor,
            onSelected: ctrl.setSortBy,
            itemBuilder: (_) => [
              PopupMenuItem(value: 'dueDate', child: Text('By Due Date', style: GoogleFonts.inter(color: tc.textColor))),
              PopupMenuItem(value: 'priority', child: Text('By Priority', style: GoogleFonts.inter(color: tc.textColor))),
              PopupMenuItem(value: 'created', child: Text('By Created', style: GoogleFonts.inter(color: tc.textColor))),
              PopupMenuItem(value: 'alphabetical', child: Text('Alphabetical', style: GoogleFonts.inter(color: tc.textColor))),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Search
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              onChanged: ctrl.search,
              style: GoogleFonts.inter(color: tc.textColor, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search tasks...',
                prefixIcon: Icon(Icons.search, color: tc.subtextColor, size: 20),
                suffixIcon: ctrl.searchQuery.isNotEmpty
                    ? IconButton(icon: Icon(Icons.clear, color: tc.subtextColor, size: 18), onPressed: () => ctrl.search(''))
                    : null,
              ),
            ),
          ),
          // Filter chips
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _FilterChip(label: 'All', filter: 'all', ctrl: ctrl, tc: tc),
                _FilterChip(label: 'Today', filter: 'today', ctrl: ctrl, tc: tc),
                _FilterChip(label: 'This Week', filter: 'week', ctrl: ctrl, tc: tc),
                _FilterChip(label: 'Overdue', filter: 'overdue', ctrl: ctrl, tc: tc),
                _FilterChip(label: 'Completed', filter: 'completed', ctrl: ctrl, tc: tc),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Task list
          Expanded(
            child: ctrl.isLoading.value
                ? Center(child: CircularProgressIndicator(color: tc.primaryColor))
                : ctrl.filteredTasks.isEmpty
                    ? _EmptyState(tc: tc)
                    : _GroupedTaskList(ctrl: ctrl, tc: tc),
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

class _FilterChip extends StatelessWidget {
  final String label, filter;
  final TaskController ctrl;
  final ThemeController tc;
  const _FilterChip({required this.label, required this.filter, required this.ctrl, required this.tc});

  @override
  Widget build(BuildContext context) {
    final selected = ctrl.selectedFilter.value == filter;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => ctrl.setFilter(filter),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? tc.primaryColor : tc.cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? tc.primaryColor : tc.subtextColor.withAlpha(80)),
          ),
          child: Text(label,
              style: GoogleFonts.inter(
                color: selected ? Colors.white : tc.subtextColor,
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              )),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final ThemeController tc;
  const _EmptyState({required this.tc});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.task_alt, size: 64, color: tc.subtextColor.withAlpha(100)),
          const SizedBox(height: 16),
          Text('No tasks here', style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text('Tap + to create your first task', style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 13)),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }
}

class _GroupedTaskList extends StatelessWidget {
  final TaskController ctrl;
  final ThemeController tc;
  const _GroupedTaskList({required this.ctrl, required this.tc});

  @override
  Widget build(BuildContext context) {
    final grouped = ctrl.getGroupedTasks();
    final order = ['overdue', 'today', 'tomorrow', 'thisWeek', 'later', 'noDate', 'completed'];
    final labels = {
      'overdue': '⚠️ Overdue',
      'today': '📅 Today',
      'tomorrow': '🔜 Tomorrow',
      'thisWeek': '📆 This Week',
      'later': '⏳ Later',
      'noDate': '📋 No Date',
      'completed': '✅ Completed',
    };

    return ListView.builder(
      itemCount: order.length,
      itemBuilder: (_, i) {
        final key = order[i];
        final tasks = grouped[key] ?? [];
        if (tasks.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(labels[key] ?? key,
                  style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
            ),
            ...tasks.map((t) => Dismissible(
              key: Key(t.id),
              background: Container(
                color: AppColors.priorityLow,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.only(left: 24),
                child: const Icon(Icons.check, color: Colors.white),
              ),
              secondaryBackground: Container(
                color: AppColors.priorityCritical,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 24),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              onDismissed: (dir) {
                if (dir == DismissDirection.startToEnd) {
                  ctrl.toggleComplete(t.id);
                } else {
                  ctrl.deleteTask(t.id);
                }
              },
              child: GestureDetector(
                onLongPress: () => _showActions(context, t, ctrl),
                child: TaskCard(
                  task: t,
                  onTap: () => Get.toNamed(AppRoutes.taskDetail, arguments: t),
                  onToggle: () => ctrl.toggleComplete(t.id),
                ),
              ),
            )),
          ],
        );
      },
    );
  }

  void _showActions(BuildContext context, TaskModel t, TaskController ctrl) {
    showModalBottomSheet(
      context: context,
      backgroundColor: tc.cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Wrap(
        children: [
          ListTile(
            leading: Icon(Icons.edit, color: tc.primaryColor),
            title: Text('Edit', style: GoogleFonts.inter(color: tc.textColor)),
            onTap: () { Get.back(); Get.toNamed(AppRoutes.taskEdit, arguments: t); },
          ),
          ListTile(
            leading: const Icon(Icons.delete, color: AppColors.priorityCritical),
            title: Text('Delete', style: GoogleFonts.inter(color: AppColors.priorityCritical)),
            onTap: () { Get.back(); ctrl.deleteTask(t.id); },
          ),
        ],
      ),
    );
  }
}
