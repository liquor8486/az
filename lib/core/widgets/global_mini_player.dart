import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/az_theme.dart';
import '../audio/az_audio_controller.dart';
import '../design/az_kit.dart';
import '../design/az_waveform.dart';
import 'speed_control_sheet.dart';

/// 驻留声学工作站播控栏：实时多柱频谱波形 + 毫秒级拖拽跳转 + 0.5x–2.0x 变速与慢听控制
class GlobalMiniPlayer extends ConsumerWidget {
  const GlobalMiniPlayer({super.key, this.dockedInStage = true});

  final bool dockedInStage;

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
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);
    final width = MediaQuery.sizeOf(context).width;
    final showWaveform = width >= 680;
    final showInlineSpeeds = width >= 980;

    final maxMs = audio.duration.inMilliseconds > 0
        ? audio.duration.inMilliseconds.toDouble()
        : 0.0;
    final progress = maxMs > 0
        ? (audio.position.inMilliseconds / maxMs).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: AzTheme.cardSurfaceColor(context),
        border: Border(
          top: BorderSide(color: AzTheme.subtleBorderColor(context)),
        ),
      ),
      child: Row(
        children: [
          // 1. 精密主播放/暂停键
          MouseRegion(
            cursor: audio.hasTrack
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            child: GestureDetector(
              onTap: audio.hasTrack ? controller.togglePlayPause : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: audio.hasTrack
                      ? scheme.onSurface
                      : AzTheme.elevatedSurfaceColor(context),
                  borderRadius: BorderRadius.circular(9),
                  border: audio.hasTrack
                      ? null
                      : Border.all(color: AzTheme.subtleBorderColor(context)),
                ),
                alignment: Alignment.center,
                child: audio.isBuffering
                    ? SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.8,
                          color: scheme.surface,
                        ),
                      )
                    : Icon(
                        audio.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        size: 19,
                        color: audio.hasTrack
                            ? (AzTheme.isDark(context)
                                  ? AzTheme.darkFrame
                                  : Colors.white)
                            : AzTheme.mutedTextColor(context),
                      ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // 2. 当前声学轨道标题与元数据
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AzBadge(
                      label: audio.hasTrack
                          ? (audio.isSlowMode ? 'SLOW' : 'NEURAL')
                          : '24kHz READY',
                      tone: audio.isSlowMode
                          ? AzBadgeTone.accent
                          : AzBadgeTone.neutral,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        audio.currentTrack?.title ??
                            '声学语音引擎就绪 · 点击任意音标、单词或双语例句即刻试听',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.8,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  audio.errorMessage ??
                      (audio.hasTrack
                          ? '${audio.currentTrack!.subtitle}  ·  ${_formatDuration(audio.position)} / ${_formatDuration(audio.duration)}'
                          : 'Edge Neural TTS 本地三级缓存 · 0.50x–2.00x 变速不变调'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AzTheme.monoMetricStyle(
                    context,
                    fontSize: 11,
                    color: audio.errorMessage != null
                        ? AzTheme.dangerRed
                        : AzTheme.mutedTextColor(context),
                  ),
                ),
              ],
            ),
          ),

          // 3. 实时声学频谱波形（支持点击跳转）
          if (showWaveform) ...[
            const SizedBox(width: 14),
            Container(
              width: 196,
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AzTheme.elevatedSurfaceColor(context),
                borderRadius: BorderRadius.circular(8.5),
                border: Border.all(color: AzTheme.subtleBorderColor(context)),
              ),
              child: AzAcousticWaveform(
                seedText: audio.currentTrack?.title ?? 'AZ Neural Acoustic Engine',
                isPlaying: audio.isPlaying,
                isSlowMode: audio.isSlowMode,
                progress: progress,
                barCount: 34,
                height: 22,
                onSeekRatio: maxMs > 0
                    ? (ratio) => controller.seek(
                        Duration(milliseconds: (maxMs * ratio).round()),
                      )
                    : null,
              ),
            ),
          ],

          const SizedBox(width: 12),

          // 4. 单句循环键帽
          Tooltip(
            message: audio.isLooping ? '已开启单句循环' : '开启单句循环跟读',
            child: InkWell(
              onTap: controller.toggleLoop,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: audio.isLooping
                      ? AzTheme.brandSoft(context)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: audio.isLooping
                        ? accent.withValues(alpha: 0.45)
                        : AzTheme.subtleBorderColor(context),
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.repeat_one_rounded,
                  size: 15.5,
                  color: audio.isLooping
                      ? accent
                      : AzTheme.mutedTextColor(context),
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          // 5. 快捷三档倍速胶囊（宽屏直达）
          if (showInlineSpeeds) ...[
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: AzTheme.elevatedSurfaceColor(context),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AzTheme.subtleBorderColor(context)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [0.70, 1.00, 1.25].map((r) {
                  final active = (audio.playbackRate - r).abs() < 0.03;
                  return GestureDetector(
                    onTap: () => r < 0.85
                        ? controller.setSlowModeRate(r)
                        : controller.setPlaybackRate(r),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7.5,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? AzTheme.cardSurfaceColor(context)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${r.toStringAsFixed(2)}x',
                          style: AzTheme.monoMetricStyle(
                            context,
                            fontSize: 11,
                            fontWeight: active
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: active
                                ? (r < 0.85 ? accent : scheme.onSurface)
                                : AzTheme.mutedTextColor(context),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(width: 6),
          ],

          // 6. 精细倍速抽屉触发器
          AzKeycapButton(
            compact: true,
            variant: AzButtonVariant.secondary,
            icon: Icons.tune_rounded,
            label: showInlineSpeeds
                ? '调速'
                : '${audio.playbackRate.toStringAsFixed(2)}x',
            tooltip: '0.50x–2.00x 无级精细变速与缓慢听力面板',
            onPressed: () => SpeedControlSheet.show(context),
          ),
        ],
      ),
    );
  }
}
