import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../../../core/audio/az_audio_controller.dart';
import '../../../core/tts/az_tts_service.dart';
import '../../../core/tts/edge_tts_client.dart';

/// 首页首屏「实时语音试听台」：苹果极简柔和质感，免配置 Edge Neural TTS + 缓慢听力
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
    final slowColor = AzTheme.slowAccent(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: AzTheme.floatingCardDecoration(context, radius: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题 + 当前倍速胶囊
          Row(
            children: [
              Text(
                '语音试听台',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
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
                      ? slowColor.withValues(alpha: 0.12)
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
                    color: audio.isSlowMode
                        ? slowColor
                        : scheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '免配置微软神经语音，支持 0.5x–2.0x 变速不变调',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 14),

          // 极简分段语料胶囊
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var i = 0; i < _presets.length; i++)
                InkWell(
                  onTap: () => setState(() {
                    _selectedPreset = i;
                    _sampleController.text = _presets[i].$2;
                  }),
                  borderRadius: BorderRadius.circular(999),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _selectedPreset == i
                          ? scheme.primary.withValues(alpha: 0.12)
                          : AzTheme.elevatedSurfaceColor(context),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      _presets[i].$1,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _selectedPreset == i
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),

          // 柔和无硬边框文本区
          TextField(
            controller: _sampleController,
            maxLines: 3,
            minLines: 3,
            style: theme.textTheme.bodyMedium?.copyWith(
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
            decoration: const InputDecoration(
              hintText: '输入任意英文单词或句子试听真人感发音...',
            ),
          ),

          const SizedBox(height: 12),

          // 音色选择器
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AzTheme.elevatedSurfaceColor(context),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedVoice,
                isExpanded: true,
                borderRadius: BorderRadius.circular(14),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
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

          const SizedBox(height: 12),

          // 朗读 + 缓慢听力操作栏
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _isSynthesizing ? null : _testSpeak,
                  icon: _isSynthesizing
                      ? const SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.play_arrow_rounded, size: 18),
                  label: const Text('朗读试听'),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () =>
                    ref.read(azAudioProvider.notifier).toggleSlowMode(),
                icon: Icon(
                  Icons.hearing_rounded,
                  size: 16,
                  color: audio.isSlowMode ? slowColor : null,
                ),
                label: Text(audio.isSlowMode ? '常速' : '慢听'),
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
