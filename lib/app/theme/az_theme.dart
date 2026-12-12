import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// AZ 统一设计系统（深邃松石青 Emerald-Teal × 精致石板灰 Slate 视觉语言）
class AzTheme {
  // 品牌核心色（与 assets/icon.svg #0D9488 保持 100% 一致）
  static const Color primarySeed = Color(0xFF0D9488);
  static const Color brandTeal = Color(0xFF0D9488);
  static const Color brandTealBright = Color(0xFF2DD4BF);
  static const Color slowModeAccent = Color(0xFF14B8A6);
  static const Color warmAmber = Color(0xFFF59E0B);

  // Dark Studio Slate 表面层级
  static const Color darkCanvas = Color(0xFF0B1118);
  static const Color darkSidebar = Color(0xFF0F1722);
  static const Color darkSurface = Color(0xFF131D2B);
  static const Color darkSurfaceElevated = Color(0xFF182436);
  static const Color darkInputFill = Color(0xFF0D1520);
  static const Color darkBorder = Color(0xFF223044);

  // Light Editorial Paper 表面层级
  static const Color lightCanvas = Color(0xFFF3F6F8);
  static const Color lightSidebar = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightInputFill = Color(0xFFF8FAFC);
  static const Color lightBorder = Color(0xFFE2E8F0);

  static const List<String> ipaFontFallback = [
    'Segoe UI',
    'Arial Unicode MS',
    'Lucida Sans Unicode',
    'Noto Sans',
    'PingFang SC',
    'Microsoft YaHei UI',
    'Microsoft YaHei',
  ];

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color sidebarColor(BuildContext context) =>
      isDark(context) ? darkSidebar : lightSidebar;

  static Color cardSurfaceColor(BuildContext context) =>
      isDark(context) ? darkSurface : lightSurface;

  static Color elevatedSurfaceColor(BuildContext context) =>
      isDark(context) ? darkSurfaceElevated : const Color(0xFFF1F5F9);

  static Color subtleBorderColor(BuildContext context) =>
      isDark(context) ? darkBorder : lightBorder;

  static ThemeData light() {
    final base = ColorScheme.fromSeed(
      seedColor: primarySeed,
      brightness: Brightness.light,
    );
    final scheme = base.copyWith(
      primary: brandTeal,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFCCFBF1),
      onPrimaryContainer: const Color(0xFF0F4C46),
      secondary: const Color(0xFF0F766E),
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFE6F4F1),
      onSecondaryContainer: const Color(0xFF134E4A),
      surface: lightSurface,
      onSurface: const Color(0xFF0F172A),
      onSurfaceVariant: const Color(0xFF475569),
      outlineVariant: lightBorder,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: lightCanvas,
      dividerTheme: const DividerThemeData(
        color: lightBorder,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: lightSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: lightBorder, width: 1),
        ),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: lightCanvas,
        surfaceTintColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: brandTeal,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          side: const BorderSide(color: lightBorder),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightInputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: brandTeal, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: const BorderSide(color: lightBorder),
      ),
    );
  }

  static ThemeData dark() {
    final base = ColorScheme.fromSeed(
      seedColor: primarySeed,
      brightness: Brightness.dark,
    );
    final scheme = base.copyWith(
      primary: brandTealBright,
      onPrimary: const Color(0xFF042F2E),
      primaryContainer: const Color(0xFF113C3B),
      onPrimaryContainer: const Color(0xFF99F6E4),
      secondary: const Color(0xFF5EEAD4),
      onSecondary: const Color(0xFF042F2E),
      secondaryContainer: const Color(0xFF172638),
      onSecondaryContainer: const Color(0xFFCBD5E1),
      surface: darkSurface,
      surfaceContainerLowest: darkCanvas,
      surfaceContainerLow: darkSidebar,
      surfaceContainer: darkSurface,
      surfaceContainerHigh: darkSurfaceElevated,
      surfaceContainerHighest: const Color(0xFF1F2D42),
      onSurface: const Color(0xFFF1F5F9),
      onSurfaceVariant: const Color(0xFF94A3B8),
      outlineVariant: darkBorder,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: darkCanvas,
      dividerTheme: const DividerThemeData(
        color: darkBorder,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: darkSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: darkBorder, width: 1),
        ),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: darkCanvas,
        surfaceTintColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: brandTeal,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          side: const BorderSide(color: darkBorder),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkInputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: brandTealBright, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: const BorderSide(color: darkBorder),
      ),
    );
  }

  static TextStyle ipaTextStyle(BuildContext context, {double fontSize = 16}) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w500,
      fontFamilyFallback: ipaFontFallback,
      color: Theme.of(context).colorScheme.primary,
    );
  }
}

class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const _prefKey = 'az_theme_mode';

  @override
  ThemeMode build() {
    _load();
    return ThemeMode.system;
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_prefKey);
      if (saved == 'light') state = ThemeMode.light;
      if (saved == 'dark') state = ThemeMode.dark;
      if (saved == 'system') state = ThemeMode.system;
    } catch (_) {}
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, mode.name);
    } catch (_) {}
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
