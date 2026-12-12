import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../../../core/audio/az_audio_controller.dart';
import '../../../core/tts/az_tts_service.dart';
import '../../../core/tts/edge_tts_client.dart';

/// 极简通透「Voice Lab · 自由语音试听台」：分段胶囊 + 无边框柔和输入 + 墨黑播控
class VoiceLabCard extends ConsumerStatefulWidget {
  const VoiceLabCard({super.key});

  @override
  ConsumerState<VoiceLabCard> createState() => _VoiceLabCardState();
}

class _VoiceLabCardState extends ConsumerState<VoiceLabCard> {
  static const List<(String label, String text)> _presets = [
    (
      '日常精听',
      'Consistent practice makes English listening clear and natural.',
    ),
    (
      '经典演讲',
      'Stay hungry, stay foolish. Follow your heart and intuition.',
    ),
    (
      '连读训练',
      'Would you like a cup of coffee before we start the meeting?',
    ),
  ];

  final _sampleController = TextEditingController(text: _presets.first.$2);
  int _selectedPreset = 0;
  String _selectedVoice = 'en-US-JennyNeural';
  bool _isSynthesizing = false;
  String? _lastTtsStatus;

  @override
  void dispose() {
    _sampleController.dispose();
    super.dispose();
  }

  Future<void> _testSpeak() async {
    final text = _sampleController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _isSynthesizing = true;
      _lastTtsStatus = '正在合成真人感语音...';
    });
    try {
      final result = await ref
          .read(azTtsServiceProvider)
          .speak(
            text: text,
            voice: _selectedVoice,
            title: text,
            moduleType: 'home_demo',
          );
      final sourceLabel = switch (result.source) {
        TtsSourceKind.cachedEdge => '命中本地缓存（离线秒播）',
        TtsSourceKind.liveEdge => 'Edge Neural TTS 实时合成并已缓存',
        TtsSourceKind.offlineSystem => '离线兜底系统语音',
      };
      if (mounted) {
        setState(() => _lastTtsStatus = '$sourceLabel · ${result.voice}');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _lastTtsStatus = '朗读失败：$e');
      }
    } finally {
      if (mounted) {
        setState(() => _isSynthesizing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final audio = ref.watch(azAudioProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = AzTheme.isDark(context);
    final accent = AzTheme.brandAccent(context);

    return Container(
      padding: const EdgeInsets.all(26),
      decoration: AzTheme.floatingCardDecoration(context, radius: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 顶部标题与状态
          Row(
            children: [
              Text(
                'VOICE LAB',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 3.5,
                ),
                decoration: BoxDecoration(
                  color: audio.isSlowMode
                      ? accent.withValues(alpha: isDark ? 0.22 : 0.12)
                      : AzTheme.elevatedSurfaceColor(context),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  audio.isSlowMode
                      ? '慢听 ${audio.playbackRate.toStringAsFixed(2)}x'
                      : '${audio.playbackRate.toStringAsFixed(2)}x',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: audio.isSlowMode ? accent : scheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '自由句子试听',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 17,
              letterSpacing: -0.2,
            ),
          ),

          const SizedBox(height: 14),

          // Apple 分段控制器风格语料切换
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: AzTheme.elevatedSurfaceColor(context),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                for (var i = 0; i < _presets.length; i++)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _selectedPreset = i;
                        _sampleController.text = _presets[i].$2;
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: _selectedPreset == i
                              ? AzTheme.cardSurfaceColor(context)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                          boxShadow: _selectedPreset == i
                              ? [
                                  BoxShadow(
                                    color: Colors.black.withValues(
                                      alpha: isDark ? 0.28 : 0.06,
                                    ),
                                    blurRadius: 6,
                                    offset: const Offset(0, 1),
                                  ),
                                ]
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _presets[i].$1,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: _selectedPreset == i
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: _selectedPreset == i
                                ? scheme.onSurface
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // 无边框柔和输入区
          TextField(
            controller: _sampleController,
            maxLines: 3,
            minLines: 3,
            style: theme.textTheme.bodyMedium?.copyWith(
              height: 1.55,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            decoration: const InputDecoration(
              hintText: '输入任意英文单词或句子试听真人感发音...',
            ),
          ),

          const SizedBox(height: 14),

          // 底部音色 + 朗读一体化操作栏
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AzTheme.elevatedSurfaceColor(context),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedVoice,
                      isExpanded: true,
                      borderRadius: BorderRadius.circular(16),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w600,
                        fontSize: 12.5,
                      ),
                      items: EdgeTtsClient.recommendedVoices.entries
                          .map(
                            (e) => DropdownMenuItem(
                              value: e.key,
                              child: Text(
                                e.value,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedVoice = v);
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              FilledButton.icon(
                onPressed: _isSynthesizing ? null : _testSpeak,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 13,
                  ),
                ),
                icon: _isSynthesizing
                    ? SizedBox(
                        width: 15,
                        height: 15,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: scheme.surface,
                        ),
                      )
                    : const Icon(Icons.play_arrow_rounded, size: 18),
                label: const Text('试听'),
              ),
            ],
          ),

          if (_lastTtsStatus != null) ...[
            const SizedBox(height: 10),
            Text(
              _lastTtsStatus!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
