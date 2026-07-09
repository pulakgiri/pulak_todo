import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:pulak_todo/app/core/theme/theme_controller.dart';
import 'package:pulak_todo/features/backup/presentation/controllers/backup_controller.dart';

class BackupView extends StatelessWidget {
  const BackupView({super.key});

  @override
  Widget build(BuildContext context) {
    final tc = Get.find<ThemeController>();
    final backupCtrl = Get.find<BackupController>();

    return Obx(() {
      final bg = tc.bgColor;
      final card = tc.cardColor;
      final primary = tc.primaryColor;
      final textColor = tc.themeMode == ThemeMode.light
          ? Colors.black87
          : Colors.white;

      return Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: bg,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: textColor),
            onPressed: () => Get.back(),
          ),
          title: Text(
            'Backup & Restore',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          elevation: 0,
        ),
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          children: [
            // ── Header Card ──────────────────────────
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primary, primary.withValues(alpha: 0.7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: primary.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.cloud_upload_rounded, color: Colors.white, size: 40),
                  const SizedBox(height: 16),
                  Text(
                    'Keep your data safe',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Export backups locally or share them. You can import backups at any time to restore your progress.',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.85),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: Colors.white24, height: 1),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Last Backup:',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white70,
                        ),
                      ),
                      Text(
                        backupCtrl.lastBackupDate.value != null
                            ? DateFormat('MMM dd, yyyy - hh:mm a')
                                .format(backupCtrl.lastBackupDate.value!)
                            : 'Never backed up',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.95, 0.95)),

            const SizedBox(height: 32),

            // ── Backup Section ───────────────────────
            _BackupOptionCard(
              title: 'Export Backup',
              description: 'Save task lists, categories, and habit logs to a JSON file on your device.',
              buttonText: 'Export JSON',
              icon: Icons.download_rounded,
              color: primary,
              card: card,
              textColor: textColor,
              isLoading: backupCtrl.isExporting.value,
              onTap: () => backupCtrl.exportData(),
            ).animate(delay: 100.ms).fadeIn(duration: 400.ms).slideY(begin: 0.05),

            const SizedBox(height: 16),

            // ── Restore Section ──────────────────────
            _BackupOptionCard(
              title: 'Restore Backup',
              description: 'Choose a previously exported backup file to restore your tasks and habits. Warning: This will overwrite current data!',
              buttonText: 'Import JSON',
              icon: Icons.upload_file_rounded,
              color: const Color(0xFFFF8F00),
              card: card,
              textColor: textColor,
              isLoading: backupCtrl.isImporting.value,
              onTap: () => _confirmRestore(context, backupCtrl, card, textColor, primary),
            ).animate(delay: 200.ms).fadeIn(duration: 400.ms).slideY(begin: 0.05),
          ],
        ),
      );
    });
  }

  void _confirmRestore(
    BuildContext context,
    BackupController ctrl,
    Color card,
    Color textColor,
    Color primary,
  ) {
    Get.dialog(
      AlertDialog(
        backgroundColor: card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          '⚠️ Confirm Import',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
        content: Text(
          'Importing a backup will replace all current tasks, categories, and habits. This action cannot be undone. Are you sure you want to proceed?',
          style: GoogleFonts.inter(
            fontSize: 13,
            color: textColor.withValues(alpha: 0.7),
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: GoogleFonts.inter(fontWeight: FontWeight.w600),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              ctrl.importData();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE53935),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(
              'Import',
              style: GoogleFonts.inter(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _BackupOptionCard extends StatelessWidget {
  final String title;
  final String description;
  final String buttonText;
  final IconData icon;
  final Color color;
  final Color card;
  final Color textColor;
  final bool isLoading;
  final VoidCallback onTap;

  const _BackupOptionCard({
    required this.title,
    required this.description,
    required this.buttonText,
    required this.icon,
    required this.color,
    required this.card,
    required this.textColor,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: GoogleFonts.inter(
              fontSize: 12.5,
              color: textColor.withValues(alpha: 0.45),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isLoading ? null : onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                disabledBackgroundColor: color.withValues(alpha: 0.5),
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      buttonText,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
