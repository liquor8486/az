import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/az_theme.dart';
import '../audio/az_audio_controller.dart';
import '../design/az_kit.dart';

/// 0.50x–2.00x 无级精细倍速与缓慢听力调节台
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
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);

    return SafeArea(
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.graphic_eq_rounded, color: accent, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '声学变速与缓慢听力控制',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                    const Spacer(),
                    AzBadge(
                      label: '${audio.playbackRate.toStringAsFixed(2)}x · 原调保持',
                      tone: audio.isSlowMode
                          ? AzBadgeTone.accent
                          : AzBadgeTone.ink,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AzSurfaceCard(
                  padding: const EdgeInsets.all(15),
                  selected: audio.isSlowMode,
                  color: audio.isSlowMode
                      ? AzTheme.brandSoft(context).withValues(alpha: 0.55)
                      : AzTheme.elevatedSurfaceColor(context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.hearing_rounded,
                            size: 18,
                            color: audio.isSlowMode
                                ? accent
                                : AzTheme.mutedTextColor(context),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '缓慢听力模式（Pitch-Preserved Slow Mode）',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: scheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '保持母语者自然共振声调不变形，精准拆解连读、弱读与吞音细节',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AzTheme.mutedTextColor(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: audio.isSlowMode,
                            activeThumbColor: accent,
                            onChanged: (_) => controller.toggleSlowMode(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [0.55, 0.65, 0.70, 0.75, 0.80].map((r) {
                          final sel =
                              audio.isSlowMode &&
                              (audio.slowModeRate - r).abs() < 0.015;
                          return AzKeycapButton(
                            compact: true,
                            variant: sel
                                ? AzButtonVariant.accent
                                : AzButtonVariant.secondary,
                            label: '慢听 ${r.toStringAsFixed(2)}x',
                            onPressed: () => controller.setSlowModeRate(r),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Text(
                      '全量无级倍速（0.50x – 2.00x）',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                    const Spacer(),
                    AzKeycapButton(
                      compact: true,
                      variant: AzButtonVariant.ghost,
                      label: '重置 1.00x',
                      onPressed: () => controller.setPlaybackRate(1.0),
                    ),
                  ],
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: accent,
                    thumbColor: accent,
                    trackHeight: 3.5,
                  ),
                  child: Slider(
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
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AzAudioState.presetRates.map((rate) {
                    final selected = (audio.playbackRate - rate).abs() < 0.02;
                    return AzKeycapButton(
                      compact: true,
                      variant: selected
                          ? AzButtonVariant.primary
                          : AzButtonVariant.secondary,
                      label: '${rate.toStringAsFixed(2)}x',
                      onPressed: () => controller.setPlaybackRate(rate),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
