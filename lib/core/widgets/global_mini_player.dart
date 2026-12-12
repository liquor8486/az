import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/az_theme.dart';
import '../audio/az_audio_controller.dart';
import 'speed_control_sheet.dart';

/// 全局迷你音频播控坞（常驻底部，全应用共用 0.5x–2.0x 变速不变调与缓慢听力模式）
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

    final maxMs = audio.duration.inMilliseconds > 0
        ? audio.duration.inMilliseconds.toDouble()
        : 1.0;
    final currentMs = audio.position.inMilliseconds.toDouble().clamp(
      0.0,
      maxMs,
    );

    return Container(
      decoration: BoxDecoration(
        color: AzTheme.sidebarColor(context),
        border: Border(
          top: BorderSide(color: AzTheme.subtleBorderColor(context), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.05),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (audio.hasTrack && audio.duration.inMilliseconds > 0)
            SizedBox(
              height: 12,
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 2.5,
                  activeTrackColor: scheme.primary,
                  inactiveTrackColor: AzTheme.subtleBorderColor(context),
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            child: Row(
              children: [
                // 精致圆形播控按钮
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: audio.hasTrack ? controller.togglePlayPause : null,
                    borderRadius: BorderRadius.circular(22),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: audio.hasTrack
                            ? const LinearGradient(
                                colors: [Color(0xFF0D9488), Color(0xFF14B8A6)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : null,
                        color: audio.hasTrack
                            ? null
                            : AzTheme.elevatedSurfaceColor(context),
                        border: audio.hasTrack
                            ? null
                            : Border.all(
                                color: AzTheme.subtleBorderColor(context),
                              ),
                      ),
                      alignment: Alignment.center,
                      child: audio.isBuffering
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              audio.isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 22,
                              color: audio.hasTrack
                                  ? Colors.white
                                  : scheme.onSurfaceVariant,
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // 曲目与状态信息
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: audio.errorMessage != null
                                  ? scheme.error
                                  : (audio.isPlaying
                                        ? AzTheme.brandTealBright
                                        : AzTheme.brandTeal.withValues(
                                            alpha: 0.7,
                                          )),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              audio.currentTrack?.title ??
                                  '全局音频引擎就绪 · 点击任意词句即刻收听',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Padding(
                        padding: const EdgeInsets.only(left: 15),
                        child: Text(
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
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: audio.isLooping
                            ? AzTheme.brandTeal.withValues(alpha: 0.16)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.repeat_one_rounded,
                        size: 19,
                        color: audio.isLooping
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // 缓慢听力胶囊开关
                InkWell(
                  onTap: controller.toggleSlowMode,
                  borderRadius: BorderRadius.circular(10),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: audio.isSlowMode
                          ? AzTheme.brandTeal.withValues(
                              alpha: isDark ? 0.24 : 0.14,
                            )
                          : AzTheme.elevatedSurfaceColor(context),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: audio.isSlowMode
                            ? scheme.primary.withValues(alpha: 0.6)
                            : AzTheme.subtleBorderColor(context),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.hearing_rounded,
                          size: 15,
                          color: audio.isSlowMode
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          audio.isSlowMode
                              ? '慢听 ${audio.slowModeRate.toStringAsFixed(2)}x'
                              : '缓慢听力',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: audio.isSlowMode
                                ? scheme.primary
                                : scheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // 倍速调节按钮
                InkWell(
                  onTap: () => SpeedControlSheet.show(context),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AzTheme.elevatedSurfaceColor(context),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AzTheme.subtleBorderColor(context),
                      ),
                    ),
                    child: Text(
                      '${audio.playbackRate.toStringAsFixed(2)}x',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
