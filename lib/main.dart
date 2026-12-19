import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';

import 'app/app.dart';
import 'app/router.dart';
import 'app/theme/az_theme.dart';

void main(List<String> args) {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();

  String initialRoute = '/today';
  ThemeMode? themeOverride;
  for (final arg in args) {
    if (arg.startsWith('--route=')) {
      final candidate = arg.substring('--route='.length).trim();
      if (candidate.startsWith('/')) {
        initialRoute = candidate;
      }
    } else if (arg == '--theme=light') {
      themeOverride = ThemeMode.light;
    } else if (arg == '--theme=dark') {
      themeOverride = ThemeMode.dark;
    }
  }

  runApp(
    ProviderScope(
      overrides: [
        initialRouteProvider.overrideWithValue(initialRoute),
        initialThemeOverrideProvider.overrideWithValue(themeOverride),
      ],
      child: const AzApp(),
    ),
  );
}
