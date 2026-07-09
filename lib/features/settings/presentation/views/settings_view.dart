import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pulak_todo/app/core/constants/app_colors.dart';
import 'package:pulak_todo/app/core/constants/app_constants.dart';
import 'package:pulak_todo/app/core/theme/theme_controller.dart';
import 'package:pulak_todo/app/routes/app_routes.dart';
import 'package:pulak_todo/features/settings/presentation/controllers/settings_controller.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final tc = Get.find<ThemeController>();
    final sc = Get.find<SettingsController>();

    return Scaffold(
      backgroundColor: tc.bgColor,
      appBar: AppBar(
        backgroundColor: tc.bgColor,
        elevation: 0,
        title: Text(
          'Settings',
          style: GoogleFonts.inter(
            color: tc.textColor,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
      ),
      body: Obx(() => ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          // ─── APPEARANCE ──────────────────────────────────────────
          _SectionHeader(label: 'Appearance', tc: tc),

          // Theme Mode Switcher (inline, no need to navigate)
          _SettingCard(tc: tc, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Text(
                'Theme Mode',
                style: GoogleFonts.inter(
                    color: tc.textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: Row(
                children: [
                  _ModeChip(
                    tc: tc,
                    label: 'Light',
                    icon: Icons.wb_sunny_outlined,
                    isSelected: tc.themeMode == ThemeMode.light,
                    onTap: () => sc.updateThemeMode('light'),
                  ),
                  const SizedBox(width: 8),
                  _ModeChip(
                    tc: tc,
                    label: 'Dark',
                    icon: Icons.nightlight_round,
                    isSelected: tc.themeMode == ThemeMode.dark,
                    onTap: () => sc.updateThemeMode('dark'),
                  ),
                  const SizedBox(width: 8),
                  _ModeChip(
                    tc: tc,
                    label: 'System',
                    icon: Icons.settings_brightness,
                    isSelected: tc.themeMode == ThemeMode.system,
                    onTap: () => sc.updateThemeMode('system'),
                  ),
                ],
              ),
            ),
            _Divider(tc: tc),

            // Theme Preset Chooser (inline grid)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Color Theme',
                      style: GoogleFonts.inter(
                          color: tc.textColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text(
                    tc.currentPreset.capitalize ?? tc.currentPreset,
                    style: GoogleFonts.inter(
                        color: tc.primaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.circle, color: tc.primaryColor, size: 10),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 14),
              child: GridView.count(
                shrinkWrap: true,
                crossAxisCount: 4,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1.6,
                children: AppConstants.themePresetKeys.asMap().entries.map((entry) {
                  final key = entry.value;
                  final name = AppConstants.themePresetNames[entry.key];
                  final preset = AppColors.presets[key];
                  if (preset == null) return const SizedBox.shrink();
                  final isSelected = tc.currentPreset == key;
                  return GestureDetector(
                    onTap: () {
                      tc.setPreset(key);
                      sc.updateThemePreset(key);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [preset.primaryColor, preset.secondaryColor],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected ? Colors.white : Colors.transparent,
                          width: 2.5,
                        ),
                        boxShadow: isSelected
                            ? [BoxShadow(color: preset.primaryColor.withAlpha(120), blurRadius: 10)]
                            : [],
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: Text(
                              name,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                shadows: const [Shadow(color: Colors.black54, blurRadius: 4)],
                              ),
                            ),
                          ),
                          if (isSelected)
                            const Positioned(
                              top: 3, right: 3,
                              child: Icon(Icons.check_circle, color: Colors.white, size: 14),
                            ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            _Divider(tc: tc),

            // Full theme settings page link
            ListTile(
              leading: Icon(Icons.tune_outlined, color: tc.primaryColor),
              title: Text('Advanced Theme Settings',
                  style: GoogleFonts.inter(color: tc.textColor, fontSize: 14)),
              subtitle: Text('More preview & controls',
                  style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 12)),
              trailing: Icon(Icons.chevron_right, color: tc.subtextColor),
              onTap: () => Get.toNamed(AppRoutes.themeSettings),
            ),
            _Divider(tc: tc),

            // Font size slider
            ListTile(
              leading: Icon(Icons.format_size, color: tc.primaryColor),
              title: Text('Font Size',
                  style: GoogleFonts.inter(color: tc.textColor, fontSize: 14)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Slider(
                    value: sc.settings.value.fontSize.clamp(0.8, 1.4),
                    min: 0.8,
                    max: 1.4,
                    divisions: 6,
                    activeColor: tc.primaryColor,
                    label: _fontSizeLabel(sc.settings.value.fontSize),
                    onChanged: (v) {
                      sc.settings.value.fontSize = v;
                      sc.settings.refresh();
                      sc.saveSettings();
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 4),
                    child: Text(
                      _fontSizeLabel(sc.settings.value.fontSize),
                      style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          ]),

          const SizedBox(height: 20),

          // ─── NOTIFICATIONS ───────────────────────────────────────
          _SectionHeader(label: 'Notifications', tc: tc),
          _SettingCard(tc: tc, children: [
            SwitchListTile(
              secondary: Icon(Icons.notifications_outlined, color: tc.primaryColor),
              title: Text('Enable Notifications',
                  style: GoogleFonts.inter(color: tc.textColor, fontSize: 14)),
              subtitle: Text('Task reminders & alerts',
                  style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 12)),
              value: sc.settings.value.notificationsEnabled,
              activeThumbColor: tc.primaryColor,
              activeTrackColor: tc.primaryColor.withAlpha(100),
              onChanged: sc.toggleNotifications,
            ),
            _Divider(tc: tc),
            SwitchListTile(
              secondary: Icon(Icons.volume_up_outlined, color: tc.primaryColor),
              title: Text('Sound',
                  style: GoogleFonts.inter(color: tc.textColor, fontSize: 14)),
              value: sc.settings.value.soundEnabled,
              activeThumbColor: tc.primaryColor,
              activeTrackColor: tc.primaryColor.withAlpha(100),
              onChanged: sc.toggleSound,
            ),
            _Divider(tc: tc),
            SwitchListTile(
              secondary: Icon(Icons.vibration, color: tc.primaryColor),
              title: Text('Vibration',
                  style: GoogleFonts.inter(color: tc.textColor, fontSize: 14)),
              value: sc.settings.value.vibrationEnabled,
              activeThumbColor: tc.primaryColor,
              activeTrackColor: tc.primaryColor.withAlpha(100),
              onChanged: sc.toggleVibration,
            ),
            _Divider(tc: tc),

            // Notification Tune Picker
            ListTile(
              leading: Icon(Icons.music_note_outlined, color: tc.primaryColor),
              title: Text('Notification Tune',
                  style: GoogleFonts.inter(color: tc.textColor, fontSize: 14)),
              subtitle: Text(sc.settings.value.notificationTune,
                  style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 12)),
              trailing: Icon(Icons.chevron_right, color: tc.subtextColor),
              onTap: () => _showTunePicker(Get.context!, sc, tc),
            ),
            _Divider(tc: tc),

            // Default Reminder Time
            ListTile(
              leading: Icon(Icons.alarm_outlined, color: tc.primaryColor),
              title: Text('Default Reminder',
                  style: GoogleFonts.inter(color: tc.textColor, fontSize: 14)),
              subtitle: Text('${sc.settings.value.defaultReminderMinutes} minutes before',
                  style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 12)),
              trailing: Icon(Icons.chevron_right, color: tc.subtextColor),
              onTap: () => _showReminderPicker(Get.context!, sc, tc),
            ),
            _Divider(tc: tc),

            // Snooze Duration
            ListTile(
              leading: Icon(Icons.snooze, color: tc.primaryColor),
              title: Text('Snooze Duration',
                  style: GoogleFonts.inter(color: tc.textColor, fontSize: 14)),
              subtitle: Text('${sc.settings.value.snoozeMinutes} minutes',
                  style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 12)),
              trailing: Icon(Icons.chevron_right, color: tc.subtextColor),
              onTap: () => _showSnoozePicker(Get.context!, sc, tc),
            ),
          ]),

          const SizedBox(height: 20),

          // ─── SECURITY ────────────────────────────────────────────
          _SectionHeader(label: 'Security', tc: tc),
          _SettingCard(tc: tc, children: [
            SwitchListTile(
              secondary: Icon(Icons.lock_outlined, color: tc.primaryColor),
              title: Text('PIN Lock',
                  style: GoogleFonts.inter(color: tc.textColor, fontSize: 14)),
              subtitle: Text(
                sc.settings.value.pinEnabled ? '🔒 App is locked with PIN' : 'Tap to enable PIN lock',
                style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 12),
              ),
              value: sc.settings.value.pinEnabled,
              activeThumbColor: tc.primaryColor,
              activeTrackColor: tc.primaryColor.withAlpha(100),
              onChanged: (v) {
                if (v) {
                  _showPinSetup(Get.context!, sc, tc);
                } else {
                  sc.disablePin();
                }
              },
            ),
          ]),

          const SizedBox(height: 20),

          // ─── TASKS ───────────────────────────────────────────────
          _SectionHeader(label: 'Tasks', tc: tc),
          _SettingCard(tc: tc, children: [
            SwitchListTile(
              secondary: Icon(Icons.visibility_outlined, color: tc.primaryColor),
              title: Text('Show Completed Tasks',
                  style: GoogleFonts.inter(color: tc.textColor, fontSize: 14)),
              value: sc.settings.value.showCompletedTasks,
              activeThumbColor: tc.primaryColor,
              activeTrackColor: tc.primaryColor.withAlpha(100),
              onChanged: (v) {
                sc.settings.value.showCompletedTasks = v;
                sc.settings.refresh();
                sc.saveSettings();
              },
            ),
          ]),

          const SizedBox(height: 20),

          // ─── DATA MANAGEMENT ─────────────────────────────────────
          _SectionHeader(label: 'Data Management', tc: tc),
          _SettingCard(tc: tc, children: [
            ListTile(
              leading: Icon(Icons.backup_outlined, color: tc.primaryColor),
              title: Text('Backup & Restore',
                  style: GoogleFonts.inter(color: tc.textColor, fontSize: 14)),
              subtitle: Text('Export or import your data',
                  style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 12)),
              trailing: Icon(Icons.chevron_right, color: tc.subtextColor),
              onTap: () => Get.toNamed(AppRoutes.backup),
            ),
            _Divider(tc: tc),
            ListTile(
              leading: Icon(Icons.category_outlined, color: tc.primaryColor),
              title: Text('Manage Categories',
                  style: GoogleFonts.inter(color: tc.textColor, fontSize: 14)),
              trailing: Icon(Icons.chevron_right, color: tc.subtextColor),
              onTap: () => Get.toNamed(AppRoutes.categories),
            ),
            _Divider(tc: tc),
            ListTile(
              leading: const Icon(Icons.check_circle_outline, color: Color(0xFF4CAF50)),
              title: Text('Clear Completed Tasks',
                  style: GoogleFonts.inter(color: tc.textColor, fontSize: 14)),
              onTap: () => _confirmAction(
                Get.context!, tc,
                'Clear all completed tasks?',
                'This action cannot be undone.',
                sc.clearCompletedTasks,
              ),
            ),
            _Divider(tc: tc),
            ListTile(
              leading: const Icon(Icons.delete_forever_outlined, color: Colors.red),
              title: Text('Reset All Data',
                  style: GoogleFonts.inter(color: Colors.red, fontSize: 14)),
              subtitle: Text('Permanently delete everything',
                  style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 12)),
              onTap: () => _confirmAction(
                Get.context!, tc,
                'Reset All Data?',
                'This will permanently delete ALL tasks, habits, categories and settings. This cannot be undone!',
                sc.resetAll,
                isDanger: true,
              ),
            ),
          ]),

          const SizedBox(height: 20),

          // ─── FOCUS TOOLS ─────────────────────────────────────────
          _SectionHeader(label: 'Focus Tools', tc: tc),
          _SettingCard(tc: tc, children: [
            ListTile(
              leading: Icon(Icons.timer_outlined, color: tc.primaryColor),
              title: Text('Focus Mode',
                  style: GoogleFonts.inter(color: tc.textColor, fontSize: 14)),
              subtitle: Text('Deep work countdown timer',
                  style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 12)),
              trailing: Icon(Icons.chevron_right, color: tc.subtextColor),
              onTap: () => Get.toNamed(AppRoutes.focus),
            ),
            _Divider(tc: tc),
            ListTile(
              leading: Icon(Icons.av_timer, color: tc.primaryColor),
              title: Text('Pomodoro Timer',
                  style: GoogleFonts.inter(color: tc.textColor, fontSize: 14)),
              subtitle: Text('Work / break interval timer',
                  style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 12)),
              trailing: Icon(Icons.chevron_right, color: tc.subtextColor),
              onTap: () => Get.toNamed(AppRoutes.pomodoro),
            ),
          ]),

          const SizedBox(height: 32),

          // ─── ABOUT ───────────────────────────────────────────────
          Center(
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [tc.primaryColor, tc.secondaryColor],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(color: tc.primaryColor.withAlpha(80), blurRadius: 20),
                    ],
                  ),
                  child: const Icon(Icons.check_circle_outline_rounded,
                      color: Colors.white, size: 36),
                ),
                const SizedBox(height: 12),
                Text('Pulak To Do',
                    style: GoogleFonts.inter(
                        color: tc.textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('v1.0.0',
                    style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 12)),
                const SizedBox(height: 4),
                Text('100% Offline · Privacy First · No Account',
                    style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 11)),
                const SizedBox(height: 4),
                Text('Made with ❤️ for Pulak',
                    style: GoogleFonts.inter(
                        color: tc.primaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ).animate().fadeIn(duration: 500.ms),
          const SizedBox(height: 24),
        ],
      )),
    );
  }

  String _fontSizeLabel(double v) {
    if (v <= 0.85) return 'Small';
    if (v <= 0.95) return 'Medium-Small';
    if (v <= 1.05) return 'Normal';
    if (v <= 1.15) return 'Medium-Large';
    if (v <= 1.25) return 'Large';
    return 'Extra Large';
  }

  // ─── DIALOGS ────────────────────────────────────────────────────

  void _showTunePicker(BuildContext context, SettingsController sc, ThemeController tc) {
    const tunes = [
      ('Default', Icons.notifications_outlined),
      ('Chime', Icons.music_note),
      ('Bell', Icons.notifications_active),
      ('Ping', Icons.radio_button_checked),
      ('Soft Tone', Icons.waves),
      ('Digital', Icons.computer),
      ('Nature', Icons.eco_outlined),
      ('Melody', Icons.piano_outlined),
      ('Classic', Icons.library_music_outlined),
      ('None (Silent)', Icons.volume_off_outlined),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: tc.cardColor,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Obx(() => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
                color: tc.subtextColor.withAlpha(80),
                borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text('Notification Tune',
                style: GoogleFonts.inter(
                    color: tc.textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 8),
          ...tunes.map((t) {
            final isSelected = sc.settings.value.notificationTune == t.$1;
            return ListTile(
              leading: Icon(t.$2,
                  color: isSelected ? tc.primaryColor : tc.subtextColor),
              title: Text(t.$1,
                  style: GoogleFonts.inter(
                      color: isSelected ? tc.primaryColor : tc.textColor,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal)),
              trailing: isSelected
                  ? Icon(Icons.check_circle, color: tc.primaryColor)
                  : null,
              onTap: () {
                sc.setNotificationTune(t.$1);
                Get.back();
                Get.snackbar(
                  '🎵 Tune Selected',
                  '${t.$1} will play for notifications',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: tc.cardColor,
                  colorText: tc.textColor,
                  duration: const Duration(seconds: 2),
                );
              },
            );
          }),
          const SizedBox(height: 16),
        ],
      )),
    );
  }

  void _showReminderPicker(BuildContext context, SettingsController sc, ThemeController tc) {
    const options = [5, 10, 15, 30, 60, 120];
    showModalBottomSheet(
      context: context,
      backgroundColor: tc.cardColor,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Obx(() => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
                color: tc.subtextColor.withAlpha(80),
                borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text('Default Reminder Time',
                style: GoogleFonts.inter(
                    color: tc.textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 8),
          ...options.map((mins) {
            final isSelected = sc.settings.value.defaultReminderMinutes == mins;
            final label = mins < 60
                ? '$mins minutes before'
                : '${mins ~/ 60} hour${mins > 60 ? 's' : ''} before';
            return ListTile(
              leading: Icon(Icons.alarm,
                  color: isSelected ? tc.primaryColor : tc.subtextColor),
              title: Text(label,
                  style: GoogleFonts.inter(
                      color: isSelected ? tc.primaryColor : tc.textColor,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal)),
              trailing: isSelected
                  ? Icon(Icons.check_circle, color: tc.primaryColor)
                  : null,
              onTap: () {
                sc.setDefaultReminder(mins);
                Get.back();
              },
            );
          }),
          const SizedBox(height: 16),
        ],
      )),
    );
  }

  void _showSnoozePicker(BuildContext context, SettingsController sc, ThemeController tc) {
    const options = [5, 10, 15, 20, 30];
    showModalBottomSheet(
      context: context,
      backgroundColor: tc.cardColor,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Obx(() => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
                color: tc.subtextColor.withAlpha(80),
                borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text('Snooze Duration',
                style: GoogleFonts.inter(
                    color: tc.textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 8),
          ...options.map((mins) {
            final isSelected = sc.settings.value.snoozeMinutes == mins;
            return ListTile(
              leading: Icon(Icons.snooze,
                  color: isSelected ? tc.primaryColor : tc.subtextColor),
              title: Text('$mins minutes',
                  style: GoogleFonts.inter(
                      color: isSelected ? tc.primaryColor : tc.textColor,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal)),
              trailing: isSelected
                  ? Icon(Icons.check_circle, color: tc.primaryColor)
                  : null,
              onTap: () {
                sc.settings.value.snoozeMinutes = mins;
                sc.settings.refresh();
                sc.saveSettings();
                Get.back();
              },
            );
          }),
          const SizedBox(height: 16),
        ],
      )),
    );
  }

  void _showPinSetup(BuildContext context, SettingsController sc, ThemeController tc) {
    final ctrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: tc.cardColor,
        title: Text('Set PIN',
            style: GoogleFonts.inter(
                color: tc.textColor, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Enter a 4-6 digit PIN to protect the app.',
                style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 13)),
            const SizedBox(height: 16),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              maxLength: 6,
              obscureText: true,
              style: GoogleFonts.inter(color: tc.textColor),
              decoration: const InputDecoration(
                  labelText: 'PIN (4-6 digits)',
                  prefixIcon: Icon(Icons.lock_outline)),
              autofocus: true,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: confirmCtrl,
              keyboardType: TextInputType.number,
              maxLength: 6,
              obscureText: true,
              style: GoogleFonts.inter(color: tc.textColor),
              decoration: const InputDecoration(
                  labelText: 'Confirm PIN',
                  prefixIcon: Icon(Icons.lock_outline)),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: Get.back,
              child: Text('Cancel',
                  style: GoogleFonts.inter(color: tc.subtextColor))),
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.length >= 4 && ctrl.text == confirmCtrl.text) {
                sc.enablePin(ctrl.text);
                Get.back();
                Get.snackbar(
                  '🔒 PIN Set',
                  'App is now protected with a PIN',
                  snackPosition: SnackPosition.BOTTOM,
                );
              } else if (ctrl.text != confirmCtrl.text) {
                Get.snackbar('Error', 'PINs do not match',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.red.shade800,
                    colorText: Colors.white);
              } else {
                Get.snackbar('Error', 'PIN must be at least 4 digits',
                    snackPosition: SnackPosition.BOTTOM);
              }
            },
            child: Text('Set PIN',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _confirmAction(
    BuildContext context,
    ThemeController tc,
    String title,
    String msg,
    VoidCallback onConfirm, {
    bool isDanger = false,
  }) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: tc.cardColor,
        title: Text(title,
            style: GoogleFonts.inter(
                color: isDanger ? Colors.red : tc.textColor,
                fontWeight: FontWeight.bold)),
        content: Text(msg,
            style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 13)),
        actions: [
          TextButton(
              onPressed: Get.back,
              child:
                  Text('Cancel', style: GoogleFonts.inter(color: tc.subtextColor))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: isDanger ? Colors.red : tc.primaryColor),
            onPressed: () {
              Get.back();
              onConfirm();
            },
            child: Text('Confirm',
                style: GoogleFonts.inter(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

// ─── HELPERS ────────────────────────────────────────────────────────────────

class _ModeChip extends StatelessWidget {
  final ThemeController tc;
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  const _ModeChip({
    required this.tc,
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? tc.primaryColor : tc.surfaceColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: isSelected ? tc.primaryColor : tc.subtextColor.withAlpha(60)),
            ),
            child: Column(
              children: [
                Icon(icon,
                    color: isSelected ? Colors.white : tc.subtextColor, size: 18),
                const SizedBox(height: 3),
                Text(label,
                    style: GoogleFonts.inter(
                        color: isSelected ? Colors.white : tc.subtextColor,
                        fontSize: 11,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal)),
              ],
            ),
          ),
        ),
      );
}

class _SectionHeader extends StatelessWidget {
  final String label;
  final ThemeController tc;
  const _SectionHeader({required this.label, required this.tc});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 0, 10),
        child: Text(
          label.toUpperCase(),
          style: GoogleFonts.inter(
              color: tc.subtextColor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2),
        ),
      );
}

class _SettingCard extends StatelessWidget {
  final ThemeController tc;
  final List<Widget> children;
  const _SettingCard({required this.tc, required this.children});

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: tc.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: tc.subtextColor.withAlpha(20)),
        ),
        child: Column(children: children),
      ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.05, curve: Curves.easeOut);
}

class _Divider extends StatelessWidget {
  final ThemeController tc;
  const _Divider({required this.tc});

  @override
  Widget build(BuildContext context) => Divider(
        height: 1,
        indent: 56,
        endIndent: 16,
        color: tc.subtextColor.withAlpha(30),
      );
}
