import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// AZ 极简通透编辑风设计系统
/// 克制单色墨黑主交互 + 唯一品牌翡翠青点缀 (#0D9488) + 柔和雾白通透层次
class AzTheme {
  // 品牌单点强调色（与图标 #0D9488 完全统一，全界面极度克制使用）
  static const Color primarySeed = Color(0xFF0D9488);
  static const Color brandTeal = Color(0xFF0D9488);
  static const Color brandTealDark = Color(0xFF2DD4BF);
  static const Color slowModeAccent = Color(0xFF0D9488);
  static const Color warmAmber = Color(0xFFD97706);

  // Light Mode: Mist Glass & Obsidian Ink（雾白通透 + 炭墨字 + 零花哨色块）
  static const Color lightCanvas = Color(0xFFF6F7F9);
  static const Color lightMistTint = Color(0xFFEAF3F2);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightWell = Color(0xFFF1F3F6);
  static const Color lightHairline = Color(0xFFE6E8EC);
  static const Color lightInk = Color(0xFF111827);
  static const Color lightMuted = Color(0xFF6B7280);

  // Dark Mode: Smoked Glass & Ivory Ink（烟熏中性炭 + 象牙白字）
  static const Color darkCanvas = Color(0xFF121316);
  static const Color darkMistTint = Color(0xFF132224);
  static const Color darkSurface = Color(0xFF1A1C20);
  static const Color darkWell = Color(0xFF23262C);
  static const Color darkHairline = Color(0xFF2A2E36);
  static const Color darkInk = Color(0xFFF4F4F5);
  static const Color darkMuted = Color(0xFF9CA3AF);

  static const MethodChannel _windowChromeChannel = MethodChannel(
    'az/window_chrome',
  );

  /// 同步 Windows 11 原生标题栏颜色，彻底消除白底黑框割裂感
  static Future<void> syncNativeWindowChrome({required bool isDark}) async {
    if (!Platform.isWindows) return;
    try {
      await _windowChromeChannel.invokeMethod<void>('setTheme', {
        'dark': isDark,
      });
    } catch (_) {}
  }

  static const List<String> editorialSerifFallback = [
    'Georgia',
    'Cambria',
    'Times New Roman',
    'Noto Serif',
    'Microsoft YaHei UI',
  ];

  static const List<String> ipaFontFallback = [
    'Segoe UI',
    'Arial Unicode MS',
    'Lucida Sans Unicode',
    'Noto Sans',
    'PingFang SC',
    'Microsoft YaHei UI',
  ];

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color canvasColor(BuildContext context) =>
      isDark(context) ? darkCanvas : lightCanvas;

  static Color sidebarColor(BuildContext context) =>
      isDark(context) ? darkSurface : lightSurface;

  static Color cardSurfaceColor(BuildContext context) =>
      isDark(context) ? darkSurface : lightSurface;

  static Color elevatedSurfaceColor(BuildContext context) =>
      isDark(context) ? darkWell : lightWell;

  static Color subtleBorderColor(BuildContext context) =>
      isDark(context) ? darkHairline : lightHairline;

  static Color brandAccent(BuildContext context) =>
      isDark(context) ? brandTealDark : brandTeal;

  static Color slowAccent(BuildContext context) => brandAccent(context);

  /// 柔和通透的悬浮玻璃卡片装饰（细腻微阴影 + 极淡高光边缘）
  static BoxDecoration floatingCardDecoration(
    BuildContext context, {
    double radius = 24,
    Color? color,
    bool hovered = false,
  }) {
    final dark = isDark(context);
    return BoxDecoration(
      color: color ??
          (dark
              ? darkSurface.withValues(alpha: 0.94)
              : Colors.white.withValues(alpha: 0.92)),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: dark
            ? Colors.white.withValues(alpha: hovered ? 0.14 : 0.07)
            : Colors.white.withValues(alpha: 0.95),
        width: 1,
      ),
      boxShadow: dark
          ? [
              BoxShadow(
                color: Colors.black.withValues(alpha: hovered ? 0.42 : 0.28),
                blurRadius: hovered ? 32 : 22,
                offset: Offset(0, hovered ? 12 : 6),
              ),
            ]
          : [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(
                  alpha: hovered ? 0.075 : 0.045,
                ),
                blurRadius: hovered ? 32 : 24,
                offset: Offset(0, hovered ? 12 : 6),
              ),
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.025),
                blurRadius: 2,
                offset: const Offset(0, 1),
              ),
            ],
    );
  }

  /// 柔和顶部雾色渐变背景（营造通透空气感，而非死板的纯平灰块）
  static BoxDecoration atmosphericBackground(BuildContext context) {
    final dark = isDark(context);
    return BoxDecoration(
      gradient: LinearGradient(
        colors: dark
            ? const [darkMistTint, darkCanvas, darkCanvas]
            : const [lightMistTint, lightCanvas, lightCanvas],
        stops: const [0.0, 0.34, 1.0],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
    );
  }

  static ThemeData light() {
    final base = ColorScheme.fromSeed(
      seedColor: primarySeed,
      brightness: Brightness.light,
    );
    final scheme = base.copyWith(
      primary: brandTeal,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFE6F6F4),
      onPrimaryContainer: const Color(0xFF0B4F4A),
      secondary: lightInk,
      onSecondary: Colors.white,
      secondaryContainer: lightWell,
      onSecondaryContainer: lightInk,
      surface: lightSurface,
      surfaceContainerLowest: lightSurface,
      surfaceContainerLow: lightSurface,
      surfaceContainer: lightWell,
      surfaceContainerHigh: const Color(0xFFE9ECF0),
      surfaceContainerHighest: const Color(0xFFE2E6EC),
      onSurface: lightInk,
      onSurfaceVariant: lightMuted,
      outlineVariant: lightHairline,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: lightCanvas,
      dividerTheme: const DividerThemeData(
        color: lightHairline,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: lightSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: Colors.black.withValues(alpha: 0.04)),
        ),
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: lightInk,
      ),
      // 极简墨黑主按钮（类似 Apple Store / Notion / Craft 高级质感）
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: lightInk,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: lightInk,
          backgroundColor: Colors.white.withValues(alpha: 0.75),
          side: BorderSide(color: Colors.black.withValues(alpha: 0.09)),
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: lightInk,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightWell,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: brandTeal, width: 1.4),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: lightWell,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        side: BorderSide.none,
      ),
    );
  }

  static ThemeData dark() {
    final base = ColorScheme.fromSeed(
      seedColor: primarySeed,
      brightness: Brightness.dark,
    );
    final scheme = base.copyWith(
      primary: brandTealDark,
      onPrimary: const Color(0xFF042F2E),
      primaryContainer: const Color(0xFF153433),
      onPrimaryContainer: const Color(0xFF99F6E4),
      secondary: darkInk,
      onSecondary: darkCanvas,
      secondaryContainer: darkWell,
      onSecondaryContainer: darkInk,
      surface: darkSurface,
      surfaceContainerLowest: darkCanvas,
      surfaceContainerLow: darkSurface,
      surfaceContainer: darkWell,
      surfaceContainerHigh: const Color(0xFF2B2F36),
      surfaceContainerHighest: const Color(0xFF343942),
      onSurface: darkInk,
      onSurfaceVariant: darkMuted,
      outlineVariant: darkHairline,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: darkCanvas,
      dividerTheme: const DividerThemeData(
        color: darkHairline,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: darkSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.07)),
        ),
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: darkInk,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: darkInk,
          foregroundColor: darkCanvas,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: darkInk,
          backgroundColor: darkWell,
          side: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: darkInk,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkWell,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: brandTealDark, width: 1.4),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: darkWell,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        side: BorderSide.none,
      ),
    );
  }

  static TextStyle editorialWordStyle(
    BuildContext context, {
    double fontSize = 44,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.6,
      height: 1.08,
      fontFamily: 'Georgia',
      fontFamilyFallback: editorialSerifFallback,
      color: Theme.of(context).colorScheme.onSurface,
    );
  }

  static TextStyle ipaTextStyle(BuildContext context, {double fontSize = 15}) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w500,
      fontFamilyFallback: ipaFontFallback,
      color: brandAccent(context),
    );
  }
}

final initialThemeOverrideProvider = Provider<ThemeMode?>((ref) => null);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const _prefKey = 'az_theme_mode';

  @override
  ThemeMode build() {
    final override = ref.watch(initialThemeOverrideProvider);
    if (override != null) {
      AzTheme.syncNativeWindowChrome(isDark: override == ThemeMode.dark);
      return override;
    }
    _load();
    AzTheme.syncNativeWindowChrome(isDark: false);
    return ThemeMode.light;
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_prefKey);
      if (saved == 'light') {
        state = ThemeMode.light;
        AzTheme.syncNativeWindowChrome(isDark: false);
      } else if (saved == 'dark') {
        state = ThemeMode.dark;
        AzTheme.syncNativeWindowChrome(isDark: true);
      } else if (saved == 'system') {
        state = ThemeMode.system;
      }
    } catch (_) {}
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    if (mode == ThemeMode.light || mode == ThemeMode.dark) {
      AzTheme.syncNativeWindowChrome(isDark: mode == ThemeMode.dark);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, mode.name);
    } catch (_) {}
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
