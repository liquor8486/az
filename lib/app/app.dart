import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router.dart';
import 'theme/az_theme.dart';

class AzApp extends ConsumerWidget {
  const AzApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(azRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'AZ English Learning',
      debugShowCheckedModeBanner: false,
      theme: AzTheme.light(),
      darkTheme: AzTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
