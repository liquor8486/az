import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/az_theme.dart';
import '../audio/az_audio_controller.dart';

/// 0.5x - 2.0x 精细倍速调节 & 缓慢听力模式设置面板
class SpeedControlSheet extends ConsumerWidget {
  const SpeedControlSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const SpeedControlSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audio = ref.watch(azAudioProvider);
    final controller = ref.read(azAudioProvider.notifier);
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.speed_rounded, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  '播放倍速与缓慢听力',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: audio.isSlowMode
                        ? AzTheme.slowModeAccent.withValues(alpha: 0.14)
                        : theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${audio.playbackRate.toStringAsFixed(2)}x',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: audio.isSlowMode
                          ? AzTheme.slowModeAccent
                          : theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 缓慢听力模式一键开关卡片
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: audio.isSlowMode
                    ? AzTheme.slowModeAccent.withValues(alpha: 0.10)
                    : theme.colorScheme.surfaceContainerHighest.withValues(
                        alpha: 0.45,
                      ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: audio.isSlowMode
                      ? AzTheme.slowModeAccent
                      : theme.colorScheme.outlineVariant,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.hearing_rounded,
                        color: audio.isSlowMode
                            ? AzTheme.slowModeAccent
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '缓慢听力模式（变速不变调）',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '放慢语速至 ${audio.slowModeRate.toStringAsFixed(2)}x，清晰听清连读、弱读与尾音',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: audio.isSlowMode,
                        activeThumbColor: AzTheme.slowModeAccent,
                        onChanged: (_) => controller.toggleSlowMode(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [0.55, 0.65, 0.70, 0.75, 0.80].map((r) {
                      final selected = (audio.slowModeRate - r).abs() < 0.01;
                      return ChoiceChip(
                        label: Text('慢速 ${r.toStringAsFixed(2)}x'),
                        selected: selected,
                        onSelected: (_) => controller.setSlowModeRate(r),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),
            Text(
              '精细调节（0.5x – 2.0x）',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Slider(
              value: audio.playbackRate.clamp(
                AzAudioState.minRate,
                AzAudioState.maxRate,
              ),
              min: AzAudioState.minRate,
              max: AzAudioState.maxRate,
              divisions: 30,
              label: '${audio.playbackRate.toStringAsFixed(2)}x',
              onChanged: controller.setPlaybackRate,
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AzAudioState.presetRates.map((rate) {
                final selected = (audio.playbackRate - rate).abs() < 0.02;
                return ChoiceChip(
                  label: Text('${rate}x'),
                  selected: selected,
                  onSelected: (_) => controller.setPlaybackRate(rate),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
