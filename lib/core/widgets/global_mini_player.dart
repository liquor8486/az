import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/az_theme.dart';
import '../audio/az_audio_controller.dart';
import 'speed_control_sheet.dart';

/// 底部轻盈居中悬浮播控胶囊（不遮挡上方内容，支持全局 0.5x–2.0x 变速与缓慢听力）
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
    final accent = AzTheme.brandAccent(context);

    final maxMs = audio.duration.inMilliseconds > 0
        ? audio.duration.inMilliseconds.toDouble()
        : 1.0;
    final currentMs = audio.position.inMilliseconds.toDouble().clamp(
      0.0,
      maxMs,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Container(
            decoration: AzTheme.floatingCardDecoration(context, radius: 999),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  child: Row(
                    children: [
                      // 墨黑/象牙白圆形播放键
                      InkWell(
                        onTap: audio.hasTrack
                            ? controller.togglePlayPause
                            : null,
                        borderRadius: BorderRadius.circular(20),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: audio.hasTrack
                                ? scheme.onSurface
                                : AzTheme.elevatedSurfaceColor(context),
                          ),
                          alignment: Alignment.center,
                          child: audio.isBuffering
                              ? SizedBox(
                                  width: 15,
                                  height: 15,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: scheme.surface,
                                  ),
                                )
                              : Icon(
                                  audio.isPlaying
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  size: 19,
                                  color: audio.hasTrack
                                      ? scheme.surface
                                      : scheme.onSurfaceVariant,
                                ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // 曲目与实时进度文字
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              audio.currentTrack?.title ??
                                  '全局音频引擎就绪 · 点击任意词句即刻试听',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: scheme.onSurface,
                              ),
                            ),
                            if (audio.errorMessage != null || audio.hasTrack)
                              Text(
                                audio.errorMessage ??
                                    '${audio.currentTrack!.subtitle} · '
                                        '${_formatDuration(audio.position)} / ${_formatDuration(audio.duration)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 11,
                                  color: audio.errorMessage != null
                                      ? scheme.error
                                      : scheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),

                      if (audio.hasTrack &&
                          audio.duration.inMilliseconds > 0) ...[
                        SizedBox(
                          width: 110,
                          height: 20,
                          child: SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 2.5,
                              activeTrackColor: accent,
                              inactiveTrackColor: AzTheme.elevatedSurfaceColor(
                                context,
                              ),
                              thumbColor: accent,
                              thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 4,
                              ),
                              overlayShape: const RoundSliderOverlayShape(
                                overlayRadius: 8,
                              ),
                            ),
                            child: Slider(
                              value: currentMs,
                              min: 0,
                              max: maxMs,
                              onChanged: (v) => controller.seek(
                                Duration(milliseconds: v.round()),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],

                      // 单句循环
                      Tooltip(
                        message: audio.isLooping ? '已开启单句循环' : '开启单句循环',
                        child: InkWell(
                          onTap: controller.toggleLoop,
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: audio.isLooping
                                  ? accent.withValues(alpha: 0.14)
                                  : Colors.transparent,
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.repeat_one_rounded,
                              size: 16.5,
                              color: audio.isLooping
                                  ? accent
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),

                      // 缓慢听力胶囊
                      InkWell(
                        onTap: controller.toggleSlowMode,
                        borderRadius: BorderRadius.circular(999),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5.5,
                          ),
                          decoration: BoxDecoration(
                            color: audio.isSlowMode
                                ? accent.withValues(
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
                                size: 13.5,
                                color: audio.isSlowMode
                                    ? accent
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
                                      ? accent
                                      : scheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),

                      // 倍速按钮
                      InkWell(
                        onTap: () => SpeedControlSheet.show(context),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5.5,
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
