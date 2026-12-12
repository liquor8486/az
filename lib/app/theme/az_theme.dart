import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// AZ 苹果极简通透风设计系统（云白浅灰层次 × 细腻圆角微阴影 × 轻量克制点缀）
class AzTheme {
  // 品牌与系统点缀色（Apple HIG 风格：清澈蓝 + 慢听翠绿 + 暖琥珀）
  static const Color primarySeed = Color(0xFF007AFF);
  static const Color appleBlue = Color(0xFF007AFF);
  static const Color appleBlueDark = Color(0xFF0A84FF);
  static const Color brandTeal = Color(0xFF0FA968);
  static const Color slowModeAccent = Color(0xFF0FA968);
  static const Color slowModeAccentDark = Color(0xFF30D158);
  static const Color warmAmber = Color(0xFFFF9500);

  // Light Mode: Apple Cloud Alabaster（云白/浅灰通透层次）
  static const Color lightCanvas = Color(0xFFF5F5F7);
  static const Color lightSidebar = Color(0xFFFBFBFD);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightWell = Color(0xFFF0F0F5);
  static const Color lightHairline = Color(0xFFE5E5EA);
  static const Color lightInk = Color(0xFF1D1D1F);
  static const Color lightMuted = Color(0xFF6E6E73);

  // Dark Mode: macOS Sequoia Neutral Charcoal（中性暖炭，去蓝黑科技感）
  static const Color darkCanvas = Color(0xFF161618);
  static const Color darkSidebar = Color(0xFF1C1C1E);
  static const Color darkSurface = Color(0xFF242426);
  static const Color darkWell = Color(0xFF2C2C2E);
  static const Color darkHairline = Color(0xFF38383A);
  static const Color darkInk = Color(0xFFF5F5F7);
  static const Color darkMuted = Color(0xFF98989D);

  static const List<String> ipaFontFallback = [
    'Segoe UI',
    'SF Pro Text',
    'Arial Unicode MS',
    'Lucida Sans Unicode',
    'Noto Sans',
    'PingFang SC',
    'Microsoft YaHei UI',
    'Microsoft YaHei',
  ];

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color canvasColor(BuildContext context) =>
      isDark(context) ? darkCanvas : lightCanvas;

  static Color sidebarColor(BuildContext context) =>
      isDark(context) ? darkSidebar : lightSidebar;

  static Color cardSurfaceColor(BuildContext context) =>
      isDark(context) ? darkSurface : lightSurface;

  static Color elevatedSurfaceColor(BuildContext context) =>
      isDark(context) ? darkWell : lightWell;

  static Color subtleBorderColor(BuildContext context) =>
      isDark(context) ? darkHairline : lightHairline;

  static Color slowAccent(BuildContext context) =>
      isDark(context) ? slowModeAccentDark : slowModeAccent;

  /// Apple 风格悬浮云白卡片装饰：弱化硬边框，用极柔和多层微阴影托起层次
  static BoxDecoration floatingCardDecoration(
    BuildContext context, {
    double radius = 22,
    Color? color,
    bool hovered = false,
  }) {
    final dark = isDark(context);
    return BoxDecoration(
      color: color ?? cardSurfaceColor(context),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: dark
            ? Colors.white.withValues(alpha: hovered ? 0.14 : 0.07)
            : Colors.black.withValues(alpha: hovered ? 0.07 : 0.035),
        width: 1,
      ),
      boxShadow: dark
          ? [
              BoxShadow(
                color: Colors.black.withValues(alpha: hovered ? 0.36 : 0.24),
                blurRadius: hovered ? 26 : 18,
                offset: Offset(0, hovered ? 10 : 6),
              ),
            ]
          : [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(
                  alpha: hovered ? 0.075 : 0.042,
                ),
                blurRadius: hovered ? 28 : 20,
                offset: Offset(0, hovered ? 10 : 6),
              ),
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.025),
                blurRadius: 3,
                offset: const Offset(0, 1),
              ),
            ],
    );
  }

  static ThemeData light() {
    final base = ColorScheme.fromSeed(
      seedColor: primarySeed,
      brightness: Brightness.light,
    );
    final scheme = base.copyWith(
      primary: appleBlue,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFE5F1FF),
      onPrimaryContainer: const Color(0xFF004999),
      secondary: slowModeAccent,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFE7F7EF),
      onSecondaryContainer: const Color(0xFF0A5C38),
      surface: lightSurface,
      surfaceContainerLowest: lightSurface,
      surfaceContainerLow: lightSidebar,
      surfaceContainer: lightWell,
      surfaceContainerHigh: const Color(0xFFE9E9EF),
      surfaceContainerHighest: const Color(0xFFE2E2EA),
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
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: Colors.black.withValues(alpha: 0.045)),
        ),
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: lightCanvas,
        surfaceTintColor: Colors.transparent,
        foregroundColor: lightInk,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: appleBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: lightInk,
          backgroundColor: lightSurface,
          side: BorderSide(color: Colors.black.withValues(alpha: 0.08)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: appleBlue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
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
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: appleBlue, width: 1.5),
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
      primary: appleBlueDark,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFF173052),
      onPrimaryContainer: const Color(0xFF9AC8FF),
      secondary: slowModeAccentDark,
      onSecondary: const Color(0xFF062E14),
      secondaryContainer: const Color(0xFF193524),
      onSecondaryContainer: const Color(0xFF8CE6A7),
      surface: darkSurface,
      surfaceContainerLowest: darkCanvas,
      surfaceContainerLow: darkSidebar,
      surfaceContainer: darkSurface,
      surfaceContainerHigh: darkWell,
      surfaceContainerHighest: const Color(0xFF3A3A3C),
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
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.07)),
        ),
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: darkCanvas,
        surfaceTintColor: Colors.transparent,
        foregroundColor: darkInk,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: appleBlueDark,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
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
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: appleBlueDark, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: darkWell,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        side: BorderSide.none,
      ),
    );
  }

  static TextStyle ipaTextStyle(BuildContext context, {double fontSize = 15}) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w500,
      fontFamilyFallback: ipaFontFallback,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
  }
}

/// 可选命令行主题覆盖（用于自动化截图或演示；正常使用为 null）
final initialThemeOverrideProvider = Provider<ThemeMode?>((ref) => null);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const _prefKey = 'az_theme_mode';

  @override
  ThemeMode build() {
    final override = ref.watch(initialThemeOverrideProvider);
    if (override != null) return override;
    _load();
    // 默认使用苹果极简云白浅色模式，随时可在侧栏或个人中心切换深色/跟随系统
    return ThemeMode.light;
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
