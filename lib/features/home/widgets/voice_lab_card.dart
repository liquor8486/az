import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../../../core/audio/az_audio_controller.dart';
import '../../../core/design/az_kit.dart';
import '../../../core/design/az_waveform.dart';
import '../../../core/tts/az_tts_service.dart';
import '../../../core/tts/edge_tts_client.dart';

/// 声学语音试听工作台：内嵌实时频谱示波窗 + 定制键帽音色选择器 + 预设语料一键慢听
class VoiceLabCard extends ConsumerStatefulWidget {
  const VoiceLabCard({super.key});

  @override
  ConsumerState<VoiceLabCard> createState() => _VoiceLabCardState();
}

class _VoiceLabCardState extends ConsumerState<VoiceLabCard> {
  static const List<(int idx, String label, String text)> _presets = [
    (
      0,
      '日常精听',
      'Consistent practice makes English listening clear and natural.',
    ),
    (
      1,
      '经典演讲',
      'Stay hungry, stay foolish. Follow your heart and intuition.',
    ),
    (
      2,
      '连读弱读',
      'Would you like a cup of coffee before we start the meeting?',
    ),
  ];

  final _sampleController = TextEditingController(text: _presets.first.$3);
  int _selectedPreset = 0;
  String _selectedVoice = 'en-US-JennyNeural';
  bool _isSynthesizing = false;
  String _telemetry = 'Edge Neural 24kHz · 免配置本地三级缓存';

  @override
  void dispose() {
    _sampleController.dispose();
    super.dispose();
  }

  Future<void> _testSpeak({bool forceSlow = false}) async {
    final text = _sampleController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _isSynthesizing = true;
      _telemetry = '正在合成真人感声学流...';
    });
    try {
      if (forceSlow && !ref.read(azAudioProvider).isSlowMode) {
        await ref.read(azAudioProvider.notifier).toggleSlowMode();
      }
      final result = await ref
          .read(azTtsServiceProvider)
          .speak(
            text: text,
            voice: _selectedVoice,
            title: text,
            moduleType: 'home_demo',
          );
      final sourceLabel = switch (result.source) {
        TtsSourceKind.cachedEdge => '本地缓存秒播',
        TtsSourceKind.liveEdge => 'Neural 实时合成并缓存',
        TtsSourceKind.offlineSystem => '离线系统语音兜底',
      };
      if (mounted) {
        setState(() => _telemetry = '$sourceLabel · ${result.voice}');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _telemetry = '合成异常：$e');
      }
    } finally {
      if (mounted) setState(() => _isSynthesizing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final audio = ref.watch(azAudioProvider);
    final scheme = Theme.of(context).colorScheme;
    final voiceOptions = EdgeTtsClient.recommendedVoices.entries
        .map((e) => (e.key, e.value))
        .toList();

    return AzSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AzEyebrow(text: 'ACOUSTIC VOICE LAB'),
              const Spacer(),
              AzBadge(
                label: audio.isSlowMode
                    ? 'SLOW ${audio.playbackRate.toStringAsFixed(2)}x'
                    : '${audio.playbackRate.toStringAsFixed(2)}x',
                tone: audio.isSlowMode
                    ? AzBadgeTone.accent
                    : AzBadgeTone.neutral,
              ),
            ],
          ),
          const SizedBox(height: 10),

          // 声学频谱示波器视窗
          Container(
            padding: const EdgeInsets.fromLTRB(12, 9, 12, 8),
            decoration: BoxDecoration(
              color: AzTheme.elevatedSurfaceColor(context),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AzTheme.subtleBorderColor(context)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AzAcousticWaveform(
                  seedText: _sampleController.text,
                  isPlaying: audio.isPlaying,
                  isSlowMode: audio.isSlowMode,
                  barCount: 36,
                  height: 26,
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Icon(
                      Icons.bolt_rounded,
                      size: 12,
                      color: AzTheme.brandAccent(context),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        _telemetry,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AzTheme.monoMetricStyle(context, fontSize: 10.5),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 11),

          // 定制分段语料切换
          AzSegmentedControl<int>(
            expand: true,
            selected: _selectedPreset,
            segments: _presets.map((p) => (p.$1, p.$2, null)).toList(),
            onChanged: (idx) => setState(() {
              _selectedPreset = idx;
              _sampleController.text = _presets[idx].$3;
            }),
          ),

          const SizedBox(height: 9),

          // 台词输入编辑窗
          TextField(
            controller: _sampleController,
            maxLines: 2,
            minLines: 2,
            onChanged: (_) => setState(() {}),
            style: TextStyle(
              height: 1.45,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: scheme.onSurface,
            ),
            decoration: const InputDecoration(
              hintText: '输入任意英文单词、连读短句或演讲台词即刻试听...',
            ),
          ),

          const SizedBox(height: 9),

          // 定制弹出音色选择器 + 原速/慢听双动作
          Row(
            children: [
              Expanded(
                child: AzPopupSelect<String>(
                  expand: true,
                  value: _selectedVoice,
                  leadingIcon: Icons.graphic_eq_rounded,
                  options: voiceOptions,
                  selectedLabelBuilder: (key, full) {
                    if (key.contains('Jenny')) return 'Jenny · 美音女声';
                    if (key.contains('Guy')) return 'Guy · 美音男声';
                    if (key.contains('Aria')) return 'Aria · 美音知性';
                    if (key.contains('Sonia')) return 'Sonia · 英音女声';
                    if (key.contains('Ryan')) return 'Ryan · 英音男声';
                    return full;
                  },
                  onChanged: (v) => setState(() => _selectedVoice = v),
                ),
              ),
              const SizedBox(width: 8),
              AzKeycapButton(
                variant: AzButtonVariant.secondary,
                compact: false,
                icon: Icons.hearing_rounded,
                label: '慢听',
                tooltip: '以缓慢听力模式（0.70x 原调）拆解连读',
                loading: _isSynthesizing,
                onPressed: () => _testSpeak(forceSlow: true),
              ),
              const SizedBox(width: 6),
              AzKeycapButton(
                variant: AzButtonVariant.primary,
                icon: Icons.play_arrow_rounded,
                label: '试听',
                loading: _isSynthesizing,
                onPressed: _testSpeak,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
