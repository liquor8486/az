import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/audio/az_audio_controller.dart';
import '../features/profile/providers/profile_providers.dart';
import 'router.dart';
import 'theme/az_theme.dart';

class AzApp extends ConsumerStatefulWidget {
  const AzApp({super.key});

  @override
  ConsumerState<AzApp> createState() => _AzAppState();
}

class _AzAppState extends ConsumerState<AzApp> {
  bool _appliedInitialProfile = false;

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(azRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    // 首次启动加载已同步的个人资料偏好（主题、默认倍速、缓慢听力倍速）
    ref.listen(userProfileProvider, (_, next) {
      final profile = next.asData?.value;
      if (profile == null || _appliedInitialProfile) return;
      _appliedInitialProfile = true;

      final mappedTheme = switch (profile.themeMode) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
      ref.read(themeModeProvider.notifier).setThemeMode(mappedTheme);
      ref
          .read(azAudioProvider.notifier)
          .applyProfileRates(
            defaultRate: profile.defaultPlaybackRate,
            slowRate: profile.slowModeRate,
          );
    });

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
