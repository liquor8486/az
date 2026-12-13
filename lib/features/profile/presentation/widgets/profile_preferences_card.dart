import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/az_theme.dart';
import '../../../../core/audio/az_audio_controller.dart';
import '../../../../core/design/az_kit.dart';
import '../../../../core/tts/edge_tts_client.dart';
import '../../../../data/db/database_providers.dart';
import '../../../../data/db/user_db.dart';

/// 定制化学习偏好与声学参数卡片（全部采用定制控件，零原生丑陋 Dropdown）
class ProfilePreferencesCard extends ConsumerWidget {
  const ProfilePreferencesCard({super.key, required this.profile});

  final UserProfile profile;

  ThemeMode _parseThemeMode(String raw) {
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTheme = _parseThemeMode(profile.themeMode);
    final validVoice =
        EdgeTtsClient.recommendedVoices.containsKey(profile.defaultTtsVoice)
        ? profile.defaultTtsVoice
        : EdgeTtsClient.recommendedVoices.keys.first;
    final voiceOptions = EdgeTtsClient.recommendedVoices.entries
        .map((e) => (e.key, e.value))
        .toList();
    final accent = AzTheme.brandAccent(context);

    return AzSurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              AzEyebrow(text: 'STUDIO PREFERENCES · 偏好设置', accentDot: true),
              Spacer(),
              AzBadge(label: '随备份跨端互通'),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            '界面外观主题',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AzTheme.secondaryTextColor(context),
            ),
          ),
          const SizedBox(height: 7),
          AzSegmentedControl<ThemeMode>(
            expand: true,
            selected: selectedTheme,
            segments: const [
              (ThemeMode.system, '跟随系统', Icons.brightness_auto_rounded),
              (ThemeMode.light, '浅色宣纸', Icons.wb_sunny_outlined),
              (ThemeMode.dark, '深色曜石', Icons.dark_mode_outlined),
            ],
            onChanged: (next) async {
              await ref.read(themeModeProvider.notifier).setThemeMode(next);
              await ref
                  .read(userDbProvider)
                  .updateProfile(themeMode: next.name);
            },
          ),
          const SizedBox(height: 14),
          Text(
            '默认 Edge Neural TTS 真人音色',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AzTheme.secondaryTextColor(context),
            ),
          ),
          const SizedBox(height: 7),
          AzPopupSelect<String>(
            expand: true,
            value: validVoice,
            leadingIcon: Icons.graphic_eq_rounded,
            options: voiceOptions,
            onChanged: (v) async {
              await ref.read(userDbProvider).updateProfile(defaultTtsVoice: v);
            },
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                '常规播放倍速',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AzTheme.secondaryTextColor(context),
                ),
              ),
              const Spacer(),
              AzBadge(
                label: '${profile.defaultPlaybackRate.toStringAsFixed(2)}x',
                tone: AzBadgeTone.ink,
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: accent,
              thumbColor: accent,
              trackHeight: 3,
            ),
            child: Slider(
              value: profile.defaultPlaybackRate.clamp(0.5, 2.0),
              min: 0.5,
              max: 2.0,
              divisions: 30,
              onChanged: (v) async {
                final rounded = double.parse(v.toStringAsFixed(2));
                await ref
                    .read(userDbProvider)
                    .updateProfile(defaultPlaybackRate: rounded);
                await ref
                    .read(azAudioProvider.notifier)
                    .setPlaybackRate(rounded);
              },
            ),
          ),
          Row(
            children: [
              Text(
                '缓慢听力默认倍速',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AzTheme.secondaryTextColor(context),
                ),
              ),
              const Spacer(),
              AzBadge(
                label: '${profile.slowModeRate.toStringAsFixed(2)}x',
                tone: AzBadgeTone.accent,
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: accent,
              thumbColor: accent,
              trackHeight: 3,
            ),
            child: Slider(
              value: profile.slowModeRate.clamp(0.50, 0.85),
              min: 0.50,
              max: 0.85,
              divisions: 7,
              onChanged: (v) async {
                final rounded = double.parse(v.toStringAsFixed(2));
                await ref
                    .read(userDbProvider)
                    .updateProfile(slowModeRate: rounded);
                await ref
                    .read(azAudioProvider.notifier)
                    .setSlowModeRate(rounded);
              },
            ),
          ),
        ],
      ),
    );
  }
}
