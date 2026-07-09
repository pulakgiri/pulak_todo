import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pulak_todo/app/core/constants/app_colors.dart';
import 'package:pulak_todo/app/core/constants/app_constants.dart';
import 'package:pulak_todo/app/core/theme/theme_controller.dart';

class ThemeSettingsView extends StatelessWidget {
  const ThemeSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final tc = Get.find<ThemeController>();

    return Scaffold(
      backgroundColor: tc.bgColor,
      appBar: AppBar(
        backgroundColor: tc.bgColor,
        title: Text('Theme', style: GoogleFonts.inter(color: tc.textColor, fontWeight: FontWeight.bold)),
      ),
      body: Obx(() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Theme Mode
          Text('MODE', style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
          const SizedBox(height: 12),
          Row(
            children: [
              _ModeButton(tc: tc, label: 'Light', icon: Icons.wb_sunny_outlined, mode: ThemeMode.light),
              const SizedBox(width: 8),
              _ModeButton(tc: tc, label: 'Dark', icon: Icons.nightlight_round, mode: ThemeMode.dark),
              const SizedBox(width: 8),
              _ModeButton(tc: tc, label: 'System', icon: Icons.settings_brightness, mode: ThemeMode.system),
            ],
          ),
          const SizedBox(height: 24),
          // Presets
          Text('PRESETS', style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 2.2,
            children: AppConstants.themePresetKeys.asMap().entries.map((entry) {
              final key = entry.value;
              final name = AppConstants.themePresetNames[entry.key];
              final preset = AppColors.presets[key];
              if (preset == null) return const SizedBox.shrink();
              final isSelected = tc.currentPreset == key;
              return GestureDetector(
                onTap: () => tc.setPreset(key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [preset.primaryColor, preset.secondaryColor],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? Colors.white : Colors.transparent,
                      width: 2.5,
                    ),
                    boxShadow: isSelected
                        ? [BoxShadow(color: preset.primaryColor.withAlpha(120), blurRadius: 12)]
                        : [],
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        bottom: 8, left: 10,
                        child: Text(name,
                            style: GoogleFonts.inter(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold,
                                shadows: [const Shadow(color: Colors.black45, blurRadius: 4)])),
                      ),
                      if (isSelected)
                        const Positioned(
                          top: 6, right: 6,
                          child: Icon(Icons.check_circle, color: Colors.white, size: 18),
                        ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ).animate().fadeIn(duration: 400.ms),

          const SizedBox(height: 24),

          // Preview
          Text('PREVIEW', style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: tc.bgColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: tc.surfaceColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(width: 40, height: 40, decoration: BoxDecoration(color: tc.primaryColor, borderRadius: BorderRadius.circular(10))),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Task Title', style: GoogleFonts.inter(color: tc.textColor, fontWeight: FontWeight.bold, fontSize: 14)),
                        Text('Subtask info here', style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  height: 6,
                  decoration: BoxDecoration(color: tc.primaryColor, borderRadius: BorderRadius.circular(3)),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: tc.primaryColor.withAlpha(30), borderRadius: BorderRadius.circular(20)), child: Text('High', style: GoogleFonts.inter(color: tc.primaryColor, fontSize: 11))),
                    const SizedBox(width: 8),
                    Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: tc.secondaryColor.withAlpha(30), borderRadius: BorderRadius.circular(20)), child: Text('Work', style: GoogleFonts.inter(color: tc.secondaryColor, fontSize: 11))),
                  ],
                ),
              ],
            ),
          ).animate().fadeIn(duration: 500.ms),
          const SizedBox(height: 40),
        ],
      )),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final ThemeController tc;
  final String label;
  final IconData icon;
  final ThemeMode mode;
  const _ModeButton({required this.tc, required this.label, required this.icon, required this.mode});

  @override
  Widget build(BuildContext context) {
    final selected = tc.themeMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => tc.setThemeMode(mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? tc.primaryColor : tc.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? tc.primaryColor : tc.subtextColor.withAlpha(60)),
          ),
          child: Column(
            children: [
              Icon(icon, color: selected ? Colors.white : tc.subtextColor, size: 20),
              const SizedBox(height: 4),
              Text(label, style: GoogleFonts.inter(color: selected ? Colors.white : tc.subtextColor, fontSize: 12, fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
            ],
          ),
        ),
      ),
    );
  }
}
