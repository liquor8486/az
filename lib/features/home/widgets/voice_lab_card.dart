import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../../../core/audio/az_audio_controller.dart';
import '../../../core/tts/az_tts_service.dart';
import '../../../core/tts/edge_tts_client.dart';

/// 首页「Edge Neural TTS + 缓慢听力实验室」交互试听台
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

  final _sampleController = TextEditingController(
    text: _presets.first.$2,
  );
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
        TtsSourceKind.cachedEdge => '命中本地缓存（零流量秒播）',
        TtsSourceKind.liveEdge => 'Edge Neural TTS 实时合成并已缓存',
        TtsSourceKind.offlineSystem => '网络不可用，已切换系统离线语音兜底',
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

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AzTheme.cardSurfaceColor(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AzTheme.subtleBorderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题栏 + 倍速实时胶囊
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AzTheme.brandTeal.withValues(
                    alpha: isDark ? 0.2 : 0.12,
                  ),
                  borderRadius: BorderRadius.circular(11),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.graphic_eq_rounded,
                  size: 20,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Edge Neural TTS · 缓慢听力试听台',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '免配置微软神经语音，合成即缓存本地，全应用共享变速引擎',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: audio.isSlowMode
                      ? AzTheme.brandTeal.withValues(alpha: isDark ? 0.24 : 0.14)
                      : AzTheme.elevatedSurfaceColor(context),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: audio.isSlowMode
                        ? scheme.primary.withValues(alpha: 0.5)
                        : AzTheme.subtleBorderColor(context),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      audio.isSlowMode
                          ? Icons.hearing_rounded
                          : Icons.speed_rounded,
                      size: 14,
                      color: audio.isSlowMode
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      audio.isSlowMode
                          ? '缓慢听力 ${audio.playbackRate.toStringAsFixed(2)}x'
                          : '当前倍速 ${audio.playbackRate.toStringAsFixed(2)}x',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: audio.isSlowMode
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // 快捷示例语料标签
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < _presets.length; i++)
                ChoiceChip(
                  label: Text(_presets[i].$1),
                  selected: _selectedPreset == i,
                  showCheckmark: false,
                  selectedColor: AzTheme.brandTeal.withValues(
                    alpha: isDark ? 0.22 : 0.14,
                  ),
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _selectedPreset == i
                        ? scheme.primary
                        : scheme.onSurfaceVariant,
                  ),
                  onSelected: (_) {
                    setState(() {
                      _selectedPreset = i;
                      _sampleController.text = _presets[i].$2;
                    });
                  },
                ),
            ],
          ),

          const SizedBox(height: 12),

          // 精致文本输入区
          TextField(
            controller: _sampleController,
            maxLines: 2,
            style: theme.textTheme.bodyLarge?.copyWith(
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
            decoration: const InputDecoration(
              hintText: '输入任意英文单词或句子，点击下方试听真人感发音...',
            ),
          ),

          const SizedBox(height: 14),

          // 音色选择器 + 操作按钮栏
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AzTheme.elevatedSurfaceColor(context),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AzTheme.subtleBorderColor(context)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedVoice,
                    isDense: false,
                    borderRadius: BorderRadius.circular(12),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                    items: EdgeTtsClient.recommendedVoices.entries
                        .map(
                          (e) => DropdownMenuItem(
                            value: e.key,
                            child: Text(e.value),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedVoice = v);
                    },
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: _isSynthesizing ? null : _testSpeak,
                icon: _isSynthesizing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.volume_up_rounded, size: 18),
                label: const Text('真人感朗读'),
              ),
              OutlinedButton.icon(
                onPressed: () =>
                    ref.read(azAudioProvider.notifier).toggleSlowMode(),
                icon: Icon(
                  Icons.hearing_rounded,
                  size: 18,
                  color: audio.isSlowMode ? scheme.primary : null,
                ),
                label: Text(audio.isSlowMode ? '恢复标准语速' : '一键缓慢听力'),
              ),
            ],
          ),

          if (_lastTtsStatus != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AzTheme.elevatedSurfaceColor(context),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 15,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _lastTtsStatus!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
