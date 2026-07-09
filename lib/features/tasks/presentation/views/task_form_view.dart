import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pulak_todo/app/core/constants/app_colors.dart';
import 'package:pulak_todo/app/core/constants/app_constants.dart';
import 'package:pulak_todo/app/core/theme/theme_controller.dart';
import 'package:pulak_todo/app/core/utils/date_utils.dart';
import 'package:pulak_todo/features/categories/presentation/controllers/category_controller.dart';
import 'package:pulak_todo/features/tasks/presentation/controllers/task_controller.dart';
import 'package:pulak_todo/shared/models/task_model.dart';

class TaskFormView extends StatefulWidget {
  final TaskModel? task;
  const TaskFormView({super.key, this.task});

  @override
  State<TaskFormView> createState() => _TaskFormViewState();
}

class _TaskFormViewState extends State<TaskFormView> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl, _descCtrl, _notesCtrl;
  late TaskPriority _priority;
  late RepeatType _repeatType;
  String _categoryId = '';
  DateTime? _dueDate, _dueTime, _reminderTime;
  String? _colorTag;
  bool _notifEnabled = true, _soundEnabled = true, _vibEnabled = true;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _titleCtrl = TextEditingController(text: t?.title ?? '');
    _descCtrl = TextEditingController(text: t?.description ?? '');
    _notesCtrl = TextEditingController(text: t?.notes ?? '');
    _priority = t?.priority ?? TaskPriority.medium;
    _repeatType = t?.repeatType ?? RepeatType.none;
    _categoryId = t?.categoryId ?? '';
    _dueDate = t?.dueDate;
    _dueTime = t?.dueTime;
    _reminderTime = t?.reminderTime;
    _colorTag = t?.colorTag;
    _notifEnabled = t?.notificationEnabled ?? true;
    _soundEnabled = t?.soundEnabled ?? true;
    _vibEnabled = t?.vibrationEnabled ?? true;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Color _priorityColor(TaskPriority p) {
    switch (p) {
      case TaskPriority.low: return AppColors.priorityLow;
      case TaskPriority.high: return AppColors.priorityHigh;
      case TaskPriority.critical: return AppColors.priorityCritical;
      default: return AppColors.priorityMedium;
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final ctrl = Get.find<TaskController>();
    final id = '${DateTime.now().microsecondsSinceEpoch}_${math.Random().nextInt(9999)}';
    final t = TaskModel(
      id: widget.task?.id ?? id,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      categoryId: _categoryId,
      priority: _priority,
      dueDate: _dueDate,
      dueTime: _dueTime,
      reminderTime: _reminderTime,
      repeatType: _repeatType,
      colorTag: _colorTag,
      notificationEnabled: _notifEnabled,
      soundEnabled: _soundEnabled,
      vibrationEnabled: _vibEnabled,
      isCompleted: widget.task?.isCompleted ?? false,
      createdAt: widget.task?.createdAt,
    );
    if (widget.task == null) {
      await ctrl.createTask(t);
    } else {
      await ctrl.updateTask(t);
    }
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final tc = Get.find<ThemeController>();
    final categories = Get.find<CategoryController>().categories;

    return Scaffold(
      backgroundColor: tc.bgColor,
      appBar: AppBar(
        backgroundColor: tc.bgColor,
        title: Text(widget.task == null ? 'New Task' : 'Edit Task',
            style: GoogleFonts.inter(color: tc.textColor, fontWeight: FontWeight.bold)),
        leading: TextButton(
          onPressed: Get.back,
          child: Text('Cancel', style: GoogleFonts.inter(color: tc.subtextColor)),
        ),
        leadingWidth: 80,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ElevatedButton(
              onPressed: _save,
              child: Text('Save', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Title
            TextFormField(
              controller: _titleCtrl,
              style: GoogleFonts.inter(color: tc.textColor),
              decoration: const InputDecoration(labelText: 'Title *', prefixIcon: Icon(Icons.title)),
              validator: (v) => v == null || v.isEmpty ? 'Title is required' : null,
            ),
            const SizedBox(height: 12),
            // Description
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              style: GoogleFonts.inter(color: tc.textColor),
              decoration: const InputDecoration(labelText: 'Description', prefixIcon: Icon(Icons.notes)),
            ),
            const SizedBox(height: 16),
            // Category
            DropdownButtonFormField<String>(
              initialValue: _categoryId.isEmpty ? null : _categoryId,
              dropdownColor: tc.cardColor,
              style: GoogleFonts.inter(color: tc.textColor),
              decoration: const InputDecoration(labelText: 'Category', prefixIcon: Icon(Icons.label)),
              items: categories.map((c) => DropdownMenuItem(
                value: c.id,
                child: Text(c.name, style: GoogleFonts.inter(color: tc.textColor)),
              )).toList(),
              onChanged: (v) => setState(() => _categoryId = v ?? ''),
            ),
            const SizedBox(height: 16),
            // Priority
            Text('Priority', style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 12)),
            const SizedBox(height: 8),
            Row(
              children: TaskPriority.values.map((p) {
                final selected = _priority == p;
                final color = _priorityColor(p);
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _priority = p),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: selected ? color : color.withAlpha(30),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: color, width: selected ? 2 : 1),
                      ),
                      child: Text(
                        p.name.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          color: selected ? Colors.white : color,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            // Due Date
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.calendar_today, color: tc.primaryColor),
              title: Text(_dueDate == null ? 'Set Due Date' : AppDateUtils.formatDate(_dueDate!),
                  style: GoogleFonts.inter(color: tc.textColor, fontSize: 14)),
              trailing: _dueDate != null
                  ? IconButton(icon: Icon(Icons.clear, color: tc.subtextColor), onPressed: () => setState(() => _dueDate = null))
                  : null,
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _dueDate ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (d != null) setState(() => _dueDate = d);
              },
            ),
            // Due Time
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.access_time, color: tc.primaryColor),
              title: Text(_dueTime == null ? 'Set Due Time' : AppDateUtils.formatTime(_dueTime!),
                  style: GoogleFonts.inter(color: tc.textColor, fontSize: 14)),
              trailing: _dueTime != null
                  ? IconButton(icon: Icon(Icons.clear, color: tc.subtextColor), onPressed: () => setState(() => _dueTime = null))
                  : null,
              onTap: () async {
                final t = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.fromDateTime(_dueTime ?? DateTime.now()),
                );
                if (t != null) setState(() => _dueTime = DateTime(2000, 1, 1, t.hour, t.minute));
              },
            ),
            const SizedBox(height: 16),
            // Repeat
            DropdownButtonFormField<RepeatType>(
              initialValue: _repeatType,
              dropdownColor: tc.cardColor,
              style: GoogleFonts.inter(color: tc.textColor),
              decoration: const InputDecoration(labelText: 'Repeat', prefixIcon: Icon(Icons.repeat)),
              items: RepeatType.values.map((r) => DropdownMenuItem(
                value: r,
                child: Text(r.name[0].toUpperCase() + r.name.substring(1),
                    style: GoogleFonts.inter(color: tc.textColor)),
              )).toList(),
              onChanged: (v) => setState(() => _repeatType = v ?? RepeatType.none),
            ),
            const SizedBox(height: 16),
            // Color tag
            Text('Color Tag', style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 12)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: AppConstants.paletteColors.take(8).map((cv) {
                final hex = '#${cv.toRadixString(16).substring(2).toUpperCase()}';
                final selected = _colorTag == hex;
                return GestureDetector(
                  onTap: () => setState(() => _colorTag = selected ? null : hex),
                  child: Container(
                    width: 28, height: 28,
                    decoration: BoxDecoration(
                      color: Color(cv),
                      shape: BoxShape.circle,
                      border: Border.all(color: selected ? Colors.white : Colors.transparent, width: 2),
                      boxShadow: selected ? [BoxShadow(color: Color(cv).withAlpha(120), blurRadius: 8)] : null,
                    ),
                    child: selected ? const Icon(Icons.check, color: Colors.white, size: 14) : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            // Toggles
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Notifications', style: GoogleFonts.inter(color: tc.textColor, fontSize: 14)),
              value: _notifEnabled,
              onChanged: (v) => setState(() => _notifEnabled = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Sound', style: GoogleFonts.inter(color: tc.textColor, fontSize: 14)),
              value: _soundEnabled,
              onChanged: (v) => setState(() => _soundEnabled = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Vibration', style: GoogleFonts.inter(color: tc.textColor, fontSize: 14)),
              value: _vibEnabled,
              onChanged: (v) => setState(() => _vibEnabled = v),
            ),
            // Notes
            const SizedBox(height: 8),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              style: GoogleFonts.inter(color: tc.textColor),
              decoration: const InputDecoration(labelText: 'Notes', prefixIcon: Icon(Icons.sticky_note_2)),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
