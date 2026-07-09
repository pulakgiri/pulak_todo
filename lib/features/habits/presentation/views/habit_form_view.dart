import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pulak_todo/app/core/constants/app_constants.dart';
import 'package:pulak_todo/app/core/theme/theme_controller.dart';
import 'package:pulak_todo/app/core/utils/date_utils.dart';
import 'package:pulak_todo/features/habits/presentation/controllers/habit_controller.dart';
import 'package:pulak_todo/shared/models/habit_model.dart';

class HabitFormView extends StatefulWidget {
  final HabitModel? habit;
  const HabitFormView({super.key, this.habit});

  @override
  State<HabitFormView> createState() => _HabitFormViewState();
}

class _HabitFormViewState extends State<HabitFormView> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _descCtrl;
  int _colorValue = 0xFF6C63FF;
  String _frequency = 'daily';
  List<int> _customDays = [];
  DateTime? _reminderTime;

  static const _frequencyOptions = ['daily', 'weekly', 'custom'];
  static const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    final h = widget.habit;
    _nameCtrl = TextEditingController(text: h?.name ?? '');
    _descCtrl = TextEditingController(text: h?.description ?? '');
    _colorValue = h?.colorValue ?? 0xFF6C63FF;
    _frequency = h?.frequency ?? 'daily';
    _customDays = List<int>.from(h?.customDays ?? []);
    _reminderTime = h?.reminderTime;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final ctrl = Get.find<HabitController>();
    final h = HabitModel(
      id: widget.habit?.id ?? '',
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      colorValue: _colorValue,
      icon: 'loop',
      frequency: _frequency,
      customDays: _customDays,
      reminderTime: _reminderTime,
      createdAt: widget.habit?.createdAt,
      updatedAt: DateTime.now(),
    );
    if (widget.habit == null) {
      await ctrl.addHabit(h);
    } else {
      await ctrl.updateHabit(h);
    }
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final tc = Get.find<ThemeController>();

    return Scaffold(
      backgroundColor: tc.bgColor,
      appBar: AppBar(
        backgroundColor: tc.bgColor,
        title: Text(widget.habit == null ? 'New Habit' : 'Edit Habit',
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
            // Name
            TextFormField(
              controller: _nameCtrl,
              style: GoogleFonts.inter(color: tc.textColor),
              decoration: const InputDecoration(labelText: 'Habit Name *', prefixIcon: Icon(Icons.loop)),
              validator: (v) => v == null || v.isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 12),
            // Description
            TextFormField(
              controller: _descCtrl,
              maxLines: 2,
              style: GoogleFonts.inter(color: tc.textColor),
              decoration: const InputDecoration(labelText: 'Description (optional)', prefixIcon: Icon(Icons.notes)),
            ),
            const SizedBox(height: 16),
            // Color
            Text('Color', style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 12)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              children: AppConstants.paletteColors.take(10).map((cv) {
                final selected = _colorValue == cv;
                return GestureDetector(
                  onTap: () => setState(() => _colorValue = cv),
                  child: Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      color: Color(cv),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: selected ? Colors.white : Colors.transparent, width: 2.5),
                      boxShadow: selected
                          ? [BoxShadow(color: Color(cv).withAlpha(120), blurRadius: 8)]
                          : null,
                    ),
                    child: selected ? const Icon(Icons.check, color: Colors.white, size: 16) : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            // Frequency
            Text('Frequency', style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 12)),
            const SizedBox(height: 8),
            Row(
              children: _frequencyOptions.map((f) {
                final selected = _frequency == f;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _frequency = f),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected ? tc.primaryColor : tc.cardColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected ? tc.primaryColor : tc.subtextColor.withAlpha(80),
                        ),
                      ),
                      child: Text(
                        f[0].toUpperCase() + f.substring(1),
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          color: selected ? Colors.white : tc.subtextColor,
                          fontSize: 13,
                          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            // Custom days
            if (_frequency == 'custom') ...[
              const SizedBox(height: 16),
              Text('Select Days', style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 12)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: List.generate(7, (i) {
                  final day = i + 1;
                  final selected = _customDays.contains(day);
                  return GestureDetector(
                    onTap: () => setState(() {
                      if (selected) { _customDays.remove(day); } else { _customDays.add(day); }
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: selected ? tc.primaryColor : tc.cardColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: selected ? tc.primaryColor : tc.subtextColor.withAlpha(80)),
                      ),
                      child: Center(
                        child: Text(_dayNames[i],
                            style: GoogleFonts.inter(
                              color: selected ? Colors.white : tc.subtextColor,
                              fontSize: 11, fontWeight: FontWeight.w600,
                            )),
                      ),
                    ),
                  );
                }),
              ),
            ],
            const SizedBox(height: 16),
            // Reminder
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.alarm, color: tc.primaryColor),
              title: Text(
                _reminderTime == null ? 'Set Reminder Time' : 'Reminder: ${AppDateUtils.formatTime(_reminderTime!)}',
                style: GoogleFonts.inter(color: tc.textColor, fontSize: 14),
              ),
              trailing: _reminderTime != null
                  ? IconButton(
                      icon: Icon(Icons.clear, color: tc.subtextColor),
                      onPressed: () => setState(() => _reminderTime = null),
                    )
                  : null,
              onTap: () async {
                final t = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.fromDateTime(_reminderTime ?? DateTime.now()),
                );
                if (t != null) {
                  setState(() => _reminderTime = DateTime(2000, 1, 1, t.hour, t.minute));
                }
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
