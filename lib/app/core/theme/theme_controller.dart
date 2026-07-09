import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_colors.dart';

class ThemeController extends GetxController {
  static const _kPreset = 'theme_preset';
  static const _kMode = 'theme_mode';

  final _preset = 'midnight'.obs;
  final _mode = ThemeMode.dark.obs;

  String get currentPreset => _preset.value;
  ThemeMode get themeMode => _mode.value;

  ThemePresetData get preset =>
      AppColors.presets[_preset.value] ?? AppColors.presets['midnight']!;

  Color get primaryColor => preset.primaryColor;
  Color get bgColor => preset.bgColor;
  Color get cardColor => preset.cardColor;
  Color get textColor => preset.textColor;
  Color get secondaryColor => preset.secondaryColor;
  Color get accentColor => preset.accentColor;
  Color get subtextColor => preset.subtextColor;
  Color get surfaceColor => preset.surfaceColor;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    _preset.value = p.getString(_kPreset) ?? 'midnight';
    final m = p.getString(_kMode) ?? 'dark';
    _mode.value =
        m == 'light' ? ThemeMode.light : m == 'system' ? ThemeMode.system : ThemeMode.dark;
  }

  Future<void> setPreset(String name) async {
    if (!AppColors.presets.containsKey(name)) return;
    _preset.value = name;
    final p = await SharedPreferences.getInstance();
    await p.setString(_kPreset, name);
    update();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _mode.value = mode;
    final s = mode == ThemeMode.light ? 'light' : mode == ThemeMode.system ? 'system' : 'dark';
    final p = await SharedPreferences.getInstance();
    await p.setString(_kMode, s);
    update();
  }

  ThemeData get darkTheme => _build(forceDark: true);
  ThemeData get lightTheme => _build(forceDark: false);

  ThemeData _build({required bool forceDark}) {
    final p = preset;
    final bg = p.bgColor;
    final card = p.cardColor;
    final text = p.textColor;
    final primary = p.primaryColor;
    final secondary = p.secondaryColor;

    final base = ThemeData(
      useMaterial3: true,
      brightness: p.isDark ? Brightness.dark : Brightness.light,
    );

    return base.copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme(
        brightness: p.isDark ? Brightness.dark : Brightness.light,
        primary: primary,
        onPrimary: Colors.white,
        secondary: secondary,
        onSecondary: Colors.white,
        error: const Color(0xFFF44336),
        onError: Colors.white,
        surface: card,
        onSurface: text,
        surfaceContainerHighest: p.surfaceColor,
        onSurfaceVariant: text.withValues(alpha: 0.7),
      ),
      textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
        bodyColor: text,
        displayColor: text,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: text,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.inter(
          color: text,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(color: text),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: card,
        selectedItemColor: primary,
        unselectedItemColor: text.withValues(alpha: 0.4),
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.inter(fontSize: 11),
        elevation: 8,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surfaceColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primary.withValues(alpha: 0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: text.withValues(alpha: 0.15)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        labelStyle: GoogleFonts.inter(color: text.withValues(alpha: 0.7), fontSize: 14),
        hintStyle: GoogleFonts.inter(color: text.withValues(alpha: 0.35), fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600),
          elevation: 0,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? primary : Colors.grey.shade400,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? primary.withValues(alpha: 0.4)
              : Colors.grey.withValues(alpha: 0.2),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.surfaceColor,
        labelStyle: GoogleFonts.inter(color: text, fontSize: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      ),
      dividerTheme: DividerThemeData(color: text.withValues(alpha: 0.08), thickness: 1),
      listTileTheme: ListTileThemeData(
        textColor: text,
        iconColor: text.withValues(alpha: 0.7),
        tileColor: Colors.transparent,
      ),
    );
  }
}
