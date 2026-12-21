import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// AZ 苹果式极简设计系统（Apple Human Interface Style）
/// 浅色规范：
/// - 底色 #F5F5F7 / 卡片纯白 #FFFFFF（圆角 22、轻阴影 黑 5% 透明 模糊 12 偏移 y=2）
/// - 主文字 #1D1D1F / 次文字 #6E6E73 / 弱文字 #86868B / 分隔线 #F0F0F3
/// - 主色苹果蓝 #0071E3 / 完成状态绿 #34C759 / 进度条底 #E8E8ED
/// 深色规范：
/// - 底色 #000000 / 卡片 #2C2C2E / 次底 #1C1C1E / 分隔线与进度条底 #38383A
/// - 主文字 #F5F5F7 / 次文字 #AEAEB2 / 弱文字 #8E8E93 / 主色 #0A84FF / 完成绿 #30D158
/// 字体：系统无衬线，绝不使用衬线体。
class AzTheme {
  // 苹果蓝主色与完成绿
  static const Color primarySeed = Color(0xFF0071E3);
  static const Color appleBlueLight = Color(0xFF0071E3);
  static const Color appleBlueSoftLight = Color(0xFFEAF3FD);
  static const Color appleBlueDark = Color(0xFF0A84FF);
  static const Color appleBlueSoftDark = Color(0xFF192C44);

  static const Color successGreenLight = Color(0xFF34C759);
  static const Color successGreenDark = Color(0xFF30D158);
  static const Color dangerRed = Color(0xFFFF3B30);

  // 兼容别名（全部指向苹果蓝体系，彻底清零旧墨蓝与金色）
  static const Color brandTeal = appleBlueLight;
  static const Color brandTealSoft = appleBlueSoftLight;
  static const Color brandTealDark = appleBlueDark;
  static const Color brandTealDarkSoft = appleBlueSoftDark;
  static const Color slowModeAccent = appleBlueLight;

  // Light Mode: Apple Light Gray (#F5F5F7) + Pure White Cards (#FFFFFF)
  static const Color lightFrame = Color(0xFFF5F5F7);
  static const Color lightCanvas = Color(0xFFF5F5F7);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightWell = Color(0xFFF2F2F7);
  static const Color lightProgressTrack = Color(0xFFE8E8ED);
  static const Color lightHairline = Color(0xFFF0F0F3);
  static const Color lightStrongBorder = Color(0xFFD2D2D7);
  static const Color lightInk = Color(0xFF1D1D1F);
  static const Color lightSecondaryInk = Color(0xFF6E6E73);
  static const Color lightMuted = Color(0xFF86868B);

  // Dark Mode: Apple Pure Black (#000000) + Elevated Cards (#2C2C2E)
  static const Color darkFrame = Color(0xFF000000);
  static const Color darkCanvas = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF2C2C2E);
  static const Color darkWell = Color(0xFF1C1C1E);
  static const Color darkProgressTrack = Color(0xFF38383A);
  static const Color darkHairline = Color(0xFF38383A);
  static const Color darkStrongBorder = Color(0xFF48484A);
  static const Color darkInk = Color(0xFFF5F5F7);
  static const Color darkSecondaryInk = Color(0xFFAEAEB2);
  static const Color darkMuted = Color(0xFF8E8E93);

  static const double cardRadius = 22;

  static const String uiFontFamily = 'Microsoft YaHei UI';

  static const List<String> uiFontFallback = [
    'SF Pro Display',
    'SF Pro Text',
    'PingFang SC',
    'Segoe UI',
    'Roboto',
    'Noto Sans CJK SC',
    'Noto Sans',
    'sans-serif',
  ];

  static const List<String> ipaFontFallback = [
    'Segoe UI',
    'Lucida Sans Unicode',
    'Arial Unicode MS',
    'Noto Sans',
    'PingFang SC',
    'Microsoft YaHei UI',
  ];

  static const List<String> monoFontFallback = [
    'SF Mono',
    'Cascadia Mono',
    'Consolas',
    'Segoe UI',
    'Microsoft YaHei UI',
  ];

  static const MethodChannel _windowChromeChannel = MethodChannel(
    'az/window_chrome',
  );

  /// 同步 Windows 11 原生标题栏与苹果浅灰/纯黑底色（#F5F5F7 / #000000）
  static Future<void> syncNativeWindowChrome({required bool isDark}) async {
    if (!Platform.isWindows) return;
    try {
      await _windowChromeChannel.invokeMethod<void>('setTheme', {
        'dark': isDark,
      });
    } catch (_) {}
  }

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color frameColor(BuildContext context) =>
      isDark(context) ? darkFrame : lightFrame;

  static Color canvasColor(BuildContext context) =>
      isDark(context) ? darkCanvas : lightCanvas;

  static Color sidebarColor(BuildContext context) => frameColor(context);

  static Color cardSurfaceColor(BuildContext context) =>
      isDark(context) ? darkSurface : lightSurface;

  static Color elevatedSurfaceColor(BuildContext context) =>
      isDark(context) ? darkWell : lightWell;

  static Color progressTrackColor(BuildContext context) =>
      isDark(context) ? darkProgressTrack : lightProgressTrack;

  static Color subtleBorderColor(BuildContext context) =>
      isDark(context) ? darkHairline : lightHairline;

  static Color strongBorderColor(BuildContext context) =>
      isDark(context) ? darkStrongBorder : lightStrongBorder;

  static Color secondaryTextColor(BuildContext context) =>
      isDark(context) ? darkSecondaryInk : lightSecondaryInk;

  static Color mutedTextColor(BuildContext context) =>
      isDark(context) ? darkMuted : lightMuted;

  static Color brandAccent(BuildContext context) =>
      isDark(context) ? appleBlueDark : appleBlueLight;

  static Color brandSoft(BuildContext context) =>
      isDark(context) ? appleBlueSoftDark : appleBlueSoftLight;

  static Color successColor(BuildContext context) =>
      isDark(context) ? successGreenDark : successGreenLight;

  static Color slowAccent(BuildContext context) => brandAccent(context);

  /// 苹果白卡统一装饰：纯白 #FFFFFF（深色 #2C2C2E），圆角 22，轻阴影（黑 5% 透明、模糊 12、偏移 y=2）
  static BoxDecoration appleCardDecoration(
    BuildContext context, {
    double radius = cardRadius,
    Color? color,
    bool hovered = false,
    bool selected = false,
  }) {
    final dark = isDark(context);
    final accent = brandAccent(context);

    return BoxDecoration(
      color: color ?? (dark ? darkSurface : lightSurface),
      borderRadius: BorderRadius.circular(radius),
      border: selected
          ? Border.all(color: accent, width: 1.5)
          : (hovered && !dark
                ? Border.all(
                    color: Colors.black.withValues(alpha: 0.06),
                    width: 1,
                  )
                : null),
      boxShadow: dark
          ? [
              BoxShadow(
                color: Colors.black.withValues(alpha: hovered ? 0.36 : 0.24),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ]
          : [
              BoxShadow(
                color: Colors.black.withValues(alpha: hovered ? 0.08 : 0.05),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
    );
  }

  static BoxDecoration surfaceDecoration(
    BuildContext context, {
    double radius = cardRadius,
    Color? color,
    bool hovered = false,
    bool selected = false,
  }) {
    return appleCardDecoration(
      context,
      radius: radius,
      color: color,
      hovered: hovered,
      selected: selected,
    );
  }

  static BoxDecoration floatingCardDecoration(
    BuildContext context, {
    double radius = cardRadius,
    Color? color,
    bool hovered = false,
  }) {
    return appleCardDecoration(
      context,
      radius: radius,
      color: color,
      hovered: hovered,
    );
  }

  static TextStyle pageTitleStyle(
    BuildContext context, {
    double fontSize = 33,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.8,
      height: 1.15,
      color: Theme.of(context).colorScheme.onSurface,
    );
  }

  static TextStyle pageKickerStyle(BuildContext context) {
    return TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: mutedTextColor(context),
      letterSpacing: 0.1,
    );
  }

  static TextStyle displayWordStyle(
    BuildContext context, {
    double fontSize = 52,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      letterSpacing: -1.1,
      height: 1.08,
      color: Theme.of(context).colorScheme.onSurface,
    );
  }

  static TextStyle ipaTextStyle(
    BuildContext context, {
    double fontSize = 15,
    Color? color,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w500,
      fontFamilyFallback: ipaFontFallback,
      color: color ?? mutedTextColor(context),
    );
  }

  static TextStyle monoMetricStyle(
    BuildContext context, {
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w600,
    Color? color,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: 0.1,
      fontFamilyFallback: monoFontFallback,
      fontFeatures: const [FontFeature.tabularFigures()],
      color: color ?? mutedTextColor(context),
    );
  }

  static ThemeData light() {
    final base = ColorScheme.fromSeed(
      seedColor: primarySeed,
      brightness: Brightness.light,
    );
    final scheme = base.copyWith(
      primary: appleBlueLight,
      onPrimary: Colors.white,
      primaryContainer: appleBlueSoftLight,
      onPrimaryContainer: const Color(0xFF004994),
      secondary: lightInk,
      onSecondary: Colors.white,
      secondaryContainer: lightWell,
      onSecondaryContainer: lightInk,
      surface: lightSurface,
      surfaceContainerLowest: lightSurface,
      surfaceContainerLow: lightCanvas,
      surfaceContainer: lightWell,
      surfaceContainerHigh: lightProgressTrack,
      surfaceContainerHighest: const Color(0xFFDCDCE2),
      onSurface: lightInk,
      onSurfaceVariant: lightMuted,
      outline: lightStrongBorder,
      outlineVariant: lightHairline,
    );
    return _buildTheme(scheme, isDark: false);
  }

  static ThemeData dark() {
    final base = ColorScheme.fromSeed(
      seedColor: primarySeed,
      brightness: Brightness.dark,
    );
    final scheme = base.copyWith(
      primary: appleBlueDark,
      onPrimary: Colors.white,
      primaryContainer: appleBlueSoftDark,
      onPrimaryContainer: const Color(0xFFD0E7FF),
      secondary: darkInk,
      onSecondary: darkFrame,
      secondaryContainer: darkWell,
      onSecondaryContainer: darkInk,
      surface: darkSurface,
      surfaceContainerLowest: darkFrame,
      surfaceContainerLow: darkWell,
      surfaceContainer: darkSurface,
      surfaceContainerHigh: const Color(0xFF3A3A3C),
      surfaceContainerHighest: const Color(0xFF48484A),
      onSurface: darkInk,
      onSurfaceVariant: darkMuted,
      outline: darkStrongBorder,
      outlineVariant: darkHairline,
    );
    return _buildTheme(scheme, isDark: true);
  }

  static ThemeData _buildTheme(ColorScheme scheme, {required bool isDark}) {
    final hairline = isDark ? darkHairline : lightHairline;
    final well = isDark ? darkWell : lightWell;
    final surface = isDark ? darkSurface : lightSurface;
    final accent = isDark ? appleBlueDark : appleBlueLight;

    return ThemeData(
      useMaterial3: true,
      fontFamily: uiFontFamily,
      fontFamilyFallback: uiFontFallback,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark ? darkFrame : lightFrame,
      dividerTheme: DividerThemeData(
        color: hairline,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: hairline),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
          minimumSize: const Size(0, 38),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontFamily: uiFontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: accent,
          backgroundColor: surface,
          side: BorderSide(color: hairline),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          minimumSize: const Size(0, 38),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontFamily: uiFontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 13.5,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accent,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          minimumSize: const Size(0, 34),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontFamily: uiFontFamily,
            fontWeight: FontWeight.w500,
            fontSize: 13.5,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: well,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: accent, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: well,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: BorderSide(color: hairline),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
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
