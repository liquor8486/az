import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/az_theme.dart';
import '../audio/az_audio_controller.dart';
import 'speed_control_sheet.dart';

/// 苹果极简悬浮播控坞（云白圆角胶囊 + 柔和微阴影 + 全局变速不变调与缓慢听力控制）
class GlobalMiniPlayer extends ConsumerWidget {
  const GlobalMiniPlayer({super.key});

  String _formatDuration(Duration d) {
    final totalSec = d.inSeconds;
    final mins = (totalSec ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSec % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audio = ref.watch(azAudioProvider);
    final controller = ref.read(azAudioProvider.notifier);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = AzTheme.isDark(context);
    final slowColor = AzTheme.slowAccent(context);

    final maxMs = audio.duration.inMilliseconds > 0
        ? audio.duration.inMilliseconds.toDouble()
        : 1.0;
    final currentMs = audio.position.inMilliseconds.toDouble().clamp(
      0.0,
      maxMs,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Container(
            decoration: AzTheme.floatingCardDecoration(context, radius: 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (audio.hasTrack && audio.duration.inMilliseconds > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: SizedBox(
                      height: 12,
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 2.5,
                          activeTrackColor: scheme.primary,
                          inactiveTrackColor: AzTheme.elevatedSurfaceColor(
                            context,
                          ),
                          thumbColor: scheme.primary,
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 4.5,
                          ),
                          overlayShape: const RoundSliderOverlayShape(
                            overlayRadius: 9,
                          ),
                        ),
                        child: Slider(
                          value: currentMs,
                          min: 0,
                          max: maxMs,
                          onChanged: (v) =>
                              controller.seek(Duration(milliseconds: v.round())),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  child: Row(
                    children: [
                      // Apple Music 风格极简圆形播放键
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: audio.hasTrack
                              ? controller.togglePlayPause
                              : null,
                          borderRadius: BorderRadius.circular(20),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: audio.hasTrack
                                  ? scheme.onSurface
                                  : AzTheme.elevatedSurfaceColor(context),
                            ),
                            alignment: Alignment.center,
                            child: audio.isBuffering
                                ? SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: scheme.surface,
                                    ),
                                  )
                                : Icon(
                                    audio.isPlaying
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    size: 20,
                                    color: audio.hasTrack
                                        ? scheme.surface
                                        : scheme.onSurfaceVariant,
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // 曲目与状态
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              audio.currentTrack?.title ??
                                  '点击任意单词或句子，即刻真人感朗读',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              audio.errorMessage ??
                                  (audio.hasTrack
                                      ? '${audio.currentTrack!.subtitle} · '
                                            '${_formatDuration(audio.position)} / ${_formatDuration(audio.duration)}'
                                      : 'Edge Neural TTS 离线缓存 · 0.5x–2.0x 变速不变调'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 12,
                                color: audio.errorMessage != null
                                    ? scheme.error
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 10),

                      // 单句循环
                      Tooltip(
                        message: audio.isLooping ? '已开启单句循环' : '开启单句循环',
                        child: InkWell(
                          onTap: controller.toggleLoop,
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: audio.isLooping
                                  ? scheme.primary.withValues(alpha: 0.12)
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.repeat_one_rounded,
                              size: 18,
                              color: audio.isLooping
                                  ? scheme.primary
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),

                      // 缓慢听力胶囊
                      InkWell(
                        onTap: controller.toggleSlowMode,
                        borderRadius: BorderRadius.circular(999),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: audio.isSlowMode
                                ? slowColor.withValues(
                                    alpha: isDark ? 0.22 : 0.12,
                                  )
                                : AzTheme.elevatedSurfaceColor(context),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.hearing_rounded,
                                size: 14,
                                color: audio.isSlowMode
                                    ? slowColor
                                    : scheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                audio.isSlowMode
                                    ? '慢听 ${audio.slowModeRate.toStringAsFixed(2)}x'
                                    : '缓慢听力',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: audio.isSlowMode
                                      ? slowColor
                                      : scheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),

                      // 倍速选择胶囊
                      InkWell(
                        onTap: () => SpeedControlSheet.show(context),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AzTheme.elevatedSurfaceColor(context),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${audio.playbackRate.toStringAsFixed(2)}x',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurface,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
