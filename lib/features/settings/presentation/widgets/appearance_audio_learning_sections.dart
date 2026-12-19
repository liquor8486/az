import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/az_theme.dart';
import '../../../../core/audio/az_audio_controller.dart';
import '../../../../core/design/az_kit.dart';
import '../../../../core/tts/az_tts_service.dart';
import '../../../../core/tts/edge_tts_client.dart';
import '../../../../data/db/database_providers.dart';
import '../../../../data/db/user_db.dart';

/// 设置分组 1：外观（主题模式）
class SettingsAppearanceSection extends ConsumerWidget {
  const SettingsAppearanceSection({super.key, required this.profile});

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

    return AzSurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              AzEyebrow(text: '01 · 外观 (APPEARANCE)', accentDot: true),
              Spacer(),
              AzBadge(label: '随备份跨端互通'),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '界面外观主题',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '切换浅色宣纸、深色曜石或跟随系统，Windows 11 原生标题栏将同步联动。',
            style: TextStyle(
              fontSize: 12,
              color: AzTheme.mutedTextColor(context),
            ),
          ),
          const SizedBox(height: 12),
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
        ],
      ),
    );
  }
}

/// 设置分组 2：音频（音色 / 常规倍速 / 缓慢听力倍速）
class SettingsAudioSection extends ConsumerWidget {
  const SettingsAudioSection({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final validVoice =
        EdgeTtsClient.recommendedVoices.containsKey(profile.defaultTtsVoice)
        ? profile.defaultTtsVoice
        : EdgeTtsClient.recommendedVoices.keys.first;
    final voiceOptions = EdgeTtsClient.recommendedVoices.entries
        .map((e) => (e.key, e.value))
        .toList();
    final accent = AzTheme.brandAccent(context);
    final scheme = Theme.of(context).colorScheme;

    return AzSurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              AzEyebrow(text: '02 · 音频 (AUDIO & VOICE)', accentDot: true),
              Spacer(),
              AzBadge(label: '变速不变调 · 随备份互通'),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '默认 Edge Neural TTS 真人音色',
                      style: TextStyle(
                        fontSize: 13.2,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '免配置微软神经语音，首次合成自动缓存为本地离线音频。',
                      style: TextStyle(
                        fontSize: 11.8,
                        color: AzTheme.mutedTextColor(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              AzKeycapButton(
                compact: true,
                variant: AzButtonVariant.secondary,
                icon: Icons.volume_up_rounded,
                label: '试听音色',
                onPressed: () {
                  ref
                      .read(azTtsServiceProvider)
                      .speak(
                        text:
                            'Clear pronunciation and slow listening make English natural.',
                        voice: validVoice,
                        title: '默认音色试听 · $validVoice',
                        moduleType: 'settings_voice',
                      );
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          AzPopupSelect<String>(
            expand: true,
            value: validVoice,
            leadingIcon: Icons.graphic_eq_rounded,
            options: voiceOptions,
            onChanged: (v) async {
              await ref.read(userDbProvider).updateProfile(defaultTtsVoice: v);
            },
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1),
          ),
          Row(
            children: [
              Text(
                '常规播放倍速（0.50x – 2.00x）',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              const Spacer(),
              if ((profile.defaultPlaybackRate - 1.0).abs() >= 0.02) ...[
                AzKeycapButton(
                  compact: true,
                  variant: AzButtonVariant.ghost,
                  label: '重置 1.00x',
                  onPressed: () async {
                    await ref
                        .read(userDbProvider)
                        .updateProfile(defaultPlaybackRate: 1.0);
                    await ref
                        .read(azAudioProvider.notifier)
                        .setPlaybackRate(1.0);
                  },
                ),
                const SizedBox(width: 6),
              ],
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
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                '缓慢听力默认倍速（0.50x – 0.85x）',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              const Spacer(),
              AzBadge(
                label: '慢听 ${profile.slowModeRate.toStringAsFixed(2)}x',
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

/// 设置分组 3：学习（每日学习目标）
class SettingsLearningSection extends ConsumerWidget {
  const SettingsLearningSection({
    super.key,
    required this.profile,
    required this.todayStudySeconds,
  });

  final UserProfile profile;
  final int todayStudySeconds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = profile.dailyGoalMinutes.clamp(5, 180);
    final sliderGoal = goal.clamp(5, 120);
    final newWordGoal = profile.dailyNewWordGoal.clamp(5, 100);
    final todayMin = (todayStudySeconds / 60).floor();
    final accent = AzTheme.brandAccent(context);
    final scheme = Theme.of(context).colorScheme;

    return AzSurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AzEyebrow(text: '03 · 学习 (STUDY GOAL)', accentDot: true),
              const Spacer(),
              AzBadge(
                label: '今日已完成 $todayMin / $goal 分钟',
                tone: AzBadgeTone.accent,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '每日英语学习目标时长',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '与左侧导航进度条、个人中心统计看板实时同步，并随备份跨端互通。',
                      style: TextStyle(
                        fontSize: 12,
                        color: AzTheme.mutedTextColor(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              AzBadge(label: '$goal 分钟 / 天', tone: AzBadgeTone.ink),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: accent,
              thumbColor: accent,
              trackHeight: 3,
            ),
            child: Slider(
              value: sliderGoal.toDouble(),
              min: 5,
              max: 120,
              divisions: 23,
              onChanged: (v) async {
                await ref
                    .read(userDbProvider)
                    .updateProfile(dailyGoalMinutes: v.round());
              },
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [10, 20, 30, 45, 60, 90].map((mins) {
              final selected = goal == mins;
              return AzKeycapButton(
                compact: true,
                variant: selected
                    ? AzButtonVariant.primary
                    : AzButtonVariant.secondary,
                label: '$mins 分钟',
                onPressed: () async {
                  await ref
                      .read(userDbProvider)
                      .updateProfile(dailyGoalMinutes: mins);
                },
              );
            }).toList(),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1),
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '每日新词目标量',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '控制「今日」与「单词」页每天安排的新词数量（默认 20 词），随备份跨端互通。',
                      style: TextStyle(
                        fontSize: 12,
                        color: AzTheme.mutedTextColor(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              AzBadge(label: '$newWordGoal 词 / 天', tone: AzBadgeTone.ink),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: accent,
              thumbColor: accent,
              trackHeight: 3,
            ),
            child: Slider(
              value: newWordGoal.toDouble(),
              min: 5,
              max: 100,
              divisions: 19,
              onChanged: (v) async {
                await ref
                    .read(userDbProvider)
                    .updateProfile(dailyNewWordGoal: v.round());
              },
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [10, 20, 30, 50, 80].map((count) {
              final selected = newWordGoal == count;
              return AzKeycapButton(
                compact: true,
                variant: selected
                    ? AzButtonVariant.primary
                    : AzButtonVariant.secondary,
                label: '$count 词',
                onPressed: () async {
                  await ref
                      .read(userDbProvider)
                      .updateProfile(dailyNewWordGoal: count);
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
