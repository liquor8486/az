import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// AZ 墨蓝编辑风设计系统（Ink Blue & Editorial Paper）
/// 严格色板：浅色底 #FBFAF7 / 主字 #16181A / 次字 #6E6B63 / 弱字 #9A978F / 分隔线 #EDEAE2
/// 主色墨蓝 #1D4E89 / 点缀金 #C49A4A；深色模式严格反色（底 #14161A / 字 #F2F0EA / 主色 #6FA3DC）
class AzTheme {
  // 品牌主色：墨蓝（浅色 #1D4E89 / 深色 #6FA3DC）+ 点缀金（#C49A4A / #D6AF62）
  static const Color primarySeed = Color(0xFF1D4E89);
  static const Color inkBlueLight = Color(0xFF1D4E89);
  static const Color inkBlueSoftLight = Color(0xFFEAF0F8);
  static const Color inkBlueDark = Color(0xFF6FA3DC);
  static const Color inkBlueSoftDark = Color(0xFF1D2B3D);
  static const Color accentGoldLight = Color(0xFFC49A4A);
  static const Color accentGoldDark = Color(0xFFD6AF62);

  // 任务行圆点色（新词墨蓝 / 复习金 / 关卡紫 / 精听蓝）
  static const Color taskDotNewLight = Color(0xFF1D4E89);
  static const Color taskDotReviewLight = Color(0xFFC49A4A);
  static const Color taskDotLevelLight = Color(0xFF7A6FB0);
  static const Color taskDotListeningLight = Color(0xFF4A7FA5);
  static const Color taskDotNewDark = Color(0xFF6FA3DC);
  static const Color taskDotReviewDark = Color(0xFFD6AF62);
  static const Color taskDotLevelDark = Color(0xFFA095D4);
  static const Color taskDotListeningDark = Color(0xFF74A8CC);

  // 兼容别名（全部指向墨蓝规范，绝不回到旧青绿）
  static const Color brandTeal = inkBlueLight;
  static const Color brandTealSoft = inkBlueSoftLight;
  static const Color brandTealDark = inkBlueDark;
  static const Color brandTealDarkSoft = inkBlueSoftDark;
  static const Color slowModeAccent = inkBlueLight;
  static const Color warmAmber = accentGoldLight;
  static const Color dangerRed = Color(0xFFDC2626);

  // Light Mode: Editorial Cream Paper (#FBFAF7)
  static const Color lightFrame = Color(0xFFFBFAF7);
  static const Color lightCanvas = Color(0xFFFBFAF7);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightWell = Color(0xFFF4F1EA);
  static const Color lightHairline = Color(0xFFEDEAE2);
  static const Color lightStrongBorder = Color(0xFFD9D5CA);
  static const Color lightInk = Color(0xFF16181A);
  static const Color lightSecondaryInk = Color(0xFF6E6B63);
  static const Color lightMuted = Color(0xFF9A978F);

  // Dark Mode: Deep Ink Inverse (#14161A)
  static const Color darkFrame = Color(0xFF14161A);
  static const Color darkCanvas = Color(0xFF14161A);
  static const Color darkSurface = Color(0xFF1B1E24);
  static const Color darkWell = Color(0xFF21252D);
  static const Color darkHairline = Color(0xFF262930);
  static const Color darkStrongBorder = Color(0xFF363B45);
  static const Color darkInk = Color(0xFFF2F0EA);
  static const Color darkSecondaryInk = Color(0xFFA8A49B);
  static const Color darkMuted = Color(0xFF7B7870);

  static const String uiFontFamily = 'Microsoft YaHei UI';

  static const List<String> uiFontFallback = [
    'PingFang SC',
    'Segoe UI',
    'Noto Sans CJK SC',
    'Noto Sans',
    'sans-serif',
  ];

  static const List<String> editorialSerifFallback = [
    'Georgia',
    'Cambria',
    'Times New Roman',
    'Noto Serif',
    'Microsoft YaHei UI',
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
    'Cascadia Mono',
    'Consolas',
    'SF Mono',
    'Segoe UI',
    'Microsoft YaHei UI',
  ];

  static const MethodChannel _windowChromeChannel = MethodChannel(
    'az/window_chrome',
  );

  /// 同步 Windows 11 原生标题栏与外框底色 (#F0F2F5 / #0D0F12) 零接缝融合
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

  static Color subtleBorderColor(BuildContext context) =>
      isDark(context) ? darkHairline : lightHairline;

  static Color strongBorderColor(BuildContext context) =>
      isDark(context) ? darkStrongBorder : lightStrongBorder;

  static Color secondaryTextColor(BuildContext context) =>
      isDark(context) ? darkSecondaryInk : lightSecondaryInk;

  static Color mutedTextColor(BuildContext context) =>
      isDark(context) ? darkMuted : lightMuted;

  static Color brandAccent(BuildContext context) =>
      isDark(context) ? inkBlueDark : inkBlueLight;

  static Color brandSoft(BuildContext context) =>
      isDark(context) ? inkBlueSoftDark : inkBlueSoftLight;

  static Color accentGold(BuildContext context) =>
      isDark(context) ? accentGoldDark : accentGoldLight;

  static Color taskDotNew(BuildContext context) =>
      isDark(context) ? taskDotNewDark : taskDotNewLight;

  static Color taskDotReview(BuildContext context) =>
      isDark(context) ? taskDotReviewDark : taskDotReviewLight;

  static Color taskDotLevel(BuildContext context) =>
      isDark(context) ? taskDotLevelDark : taskDotLevelLight;

  static Color taskDotListening(BuildContext context) =>
      isDark(context) ? taskDotListeningDark : taskDotListeningLight;

  static Color slowAccent(BuildContext context) => brandAccent(context);

  /// 内嵌工作台画布装饰（外框与主舞台之间的精密 1px 分界）
  static BoxDecoration stageDecoration(BuildContext context) {
    final dark = isDark(context);
    return BoxDecoration(
      color: dark ? darkCanvas : lightCanvas,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: dark ? darkHairline : const Color(0xFFDCE1EB),
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: dark ? 0.32 : 0.03),
          blurRadius: 16,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }

  /// 旗舰桌面卡片表面：清晰 1px 建筑微边线 + 紧致接触阴影（彻底告别发虚白雾）
  static BoxDecoration surfaceDecoration(
    BuildContext context, {
    double radius = 14,
    Color? color,
    bool hovered = false,
    bool selected = false,
  }) {
    final dark = isDark(context);
    final accent = brandAccent(context);
    final borderColor = selected
        ? accent.withValues(alpha: dark ? 0.65 : 0.55)
        : (hovered ? strongBorderColor(context) : subtleBorderColor(context));

    return BoxDecoration(
      color: color ?? (dark ? darkSurface : lightSurface),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor, width: 1),
      boxShadow: dark
          ? [
              BoxShadow(
                color: Colors.black.withValues(alpha: hovered ? 0.34 : 0.20),
                blurRadius: hovered ? 18 : 10,
                offset: Offset(0, hovered ? 6 : 2),
              ),
            ]
          : [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(
                  alpha: hovered ? 0.055 : 0.028,
                ),
                blurRadius: hovered ? 18 : 10,
                offset: Offset(0, hovered ? 5 : 2),
              ),
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.02),
                blurRadius: 1,
                offset: const Offset(0, 1),
              ),
            ],
    );
  }

  static BoxDecoration floatingCardDecoration(
    BuildContext context, {
    double radius = 14,
    Color? color,
    bool hovered = false,
  }) {
    return surfaceDecoration(
      context,
      radius: radius > 20 ? 14 : radius,
      color: color,
      hovered: hovered,
    );
  }

  static ThemeData light() {
    final base = ColorScheme.fromSeed(
      seedColor: primarySeed,
      brightness: Brightness.light,
    );
    final scheme = base.copyWith(
      primary: inkBlueLight,
      onPrimary: Colors.white,
      primaryContainer: inkBlueSoftLight,
      onPrimaryContainer: const Color(0xFF12345C),
      secondary: lightInk,
      onSecondary: Colors.white,
      secondaryContainer: lightWell,
      onSecondaryContainer: lightInk,
      surface: lightSurface,
      surfaceContainerLowest: lightSurface,
      surfaceContainerLow: lightCanvas,
      surfaceContainer: lightWell,
      surfaceContainerHigh: const Color(0xFFECE8DF),
      surfaceContainerHighest: const Color(0xFFE3DED3),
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
      primary: inkBlueDark,
      onPrimary: const Color(0xFF14161A),
      primaryContainer: inkBlueSoftDark,
      onPrimaryContainer: const Color(0xFFC5DDF7),
      secondary: darkInk,
      onSecondary: darkFrame,
      secondaryContainer: darkWell,
      onSecondaryContainer: darkInk,
      surface: darkSurface,
      surfaceContainerLowest: darkFrame,
      surfaceContainerLow: darkCanvas,
      surfaceContainer: darkWell,
      surfaceContainerHigh: const Color(0xFF282C35),
      surfaceContainerHighest: const Color(0xFF323742),
      onSurface: darkInk,
      onSurfaceVariant: darkMuted,
      outline: darkStrongBorder,
      outlineVariant: darkHairline,
    );
    return _buildTheme(scheme, isDark: true);
  }

  static ThemeData _buildTheme(ColorScheme scheme, {required bool isDark}) {
    final ink = isDark ? darkInk : lightInk;
    final hairline = isDark ? darkHairline : lightHairline;
    final well = isDark ? darkWell : lightWell;
    final surface = isDark ? darkSurface : lightSurface;
    final accent = isDark ? brandTealDark : brandTeal;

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
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: hairline),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: hairline),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: hairline),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ink,
          foregroundColor: isDark ? darkFrame : Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          minimumSize: const Size(0, 36),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
          ),
          textStyle: const TextStyle(
            fontFamily: uiFontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          backgroundColor: surface,
          side: BorderSide(color: hairline),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          minimumSize: const Size(0, 36),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
          ),
          textStyle: const TextStyle(
            fontFamily: uiFontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: ink,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          minimumSize: const Size(0, 34),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontFamily: uiFontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 12.5,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: well,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 11,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: accent, width: 1.3),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: well,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
        side: BorderSide(color: hairline),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  static TextStyle editorialWordStyle(
    BuildContext context, {
    double fontSize = 38,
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

  static TextStyle ipaTextStyle(
    BuildContext context, {
    double fontSize = 14.5,
    Color? color,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      fontFamilyFallback: ipaFontFallback,
      color: color ?? brandAccent(context),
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
      letterSpacing: 0.2,
      fontFamilyFallback: monoFontFallback,
      fontFeatures: const [FontFeature.tabularFigures()],
      color: color ?? mutedTextColor(context),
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
