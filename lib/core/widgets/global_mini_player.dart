import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/az_theme.dart';
import '../audio/az_audio_controller.dart';
import 'speed_control_sheet.dart';

/// 全局迷你音频播控条（常驻页面底部，所有模块音频共用 0.5x-2.0x 倍速与缓慢听力模式）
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

    final maxMs = audio.duration.inMilliseconds > 0
        ? audio.duration.inMilliseconds.toDouble()
        : 1.0;
    final currentMs = audio.position.inMilliseconds.toDouble().clamp(
      0.0,
      maxMs,
    );

    return Material(
      color: scheme.surface,
      elevation: 3,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                // 播放/暂停按钮
                IconButton.filledTonal(
                  onPressed: audio.hasTrack ? controller.togglePlayPause : null,
                  icon: audio.isBuffering
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          audio.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                        ),
                  tooltip: audio.isPlaying ? '暂停' : '播放',
                ),
                const SizedBox(width: 10),

                // 当前播放标题与状态
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        audio.currentTrack?.title ?? '全局听力引擎已就绪（点击任意单词/句子开始收听）',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        audio.errorMessage ??
                            (audio.hasTrack
                                ? '${audio.currentTrack!.subtitle} · '
                                      '${_formatDuration(audio.position)} / ${_formatDuration(audio.duration)}'
                                : '支持 0.5x–2.0x 变速不变调 · Edge Neural TTS 本地缓存'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: audio.errorMessage != null
                              ? scheme.error
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),

                // 单曲循环按钮
                IconButton(
                  onPressed: controller.toggleLoop,
                  icon: Icon(
                    Icons.repeat_one_rounded,
                    color: audio.isLooping
                        ? scheme.primary
                        : scheme.onSurfaceVariant,
                  ),
                  tooltip: audio.isLooping ? '已开启单句循环' : '开启单句循环',
                ),

                // 缓慢听力模式快捷开关胶囊
                FilterChip(
                  selected: audio.isSlowMode,
                  selectedColor: AzTheme.slowModeAccent.withValues(alpha: 0.16),
                  checkmarkColor: AzTheme.slowModeAccent,
                  avatar: audio.isSlowMode
                      ? null
                      : const Icon(Icons.hearing_rounded, size: 16),
                  label: Text(
                    audio.isSlowMode
                        ? '慢听 ${audio.slowModeRate.toStringAsFixed(2)}x'
                        : '缓慢听力',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: audio.isSlowMode
                          ? AzTheme.slowModeAccent
                          : scheme.onSurface,
                    ),
                  ),
                  onSelected: (_) => controller.toggleSlowMode(),
                ),
                const SizedBox(width: 8),

                // 倍速选择按钮（打开 0.5x - 2.0x 面板）
                OutlinedButton(
                  onPressed: () => SpeedControlSheet.show(context),
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: Text(
                    '${audio.playbackRate.toStringAsFixed(2)}x',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            if (audio.hasTrack && audio.duration.inMilliseconds > 0)
              SizedBox(
                height: 18,
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 2.5,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 5,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 10,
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
          ],
        ),
      ),
    );
  }
}
