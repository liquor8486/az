import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../../../core/audio/az_audio_controller.dart';
import '../../../core/design/az_kit.dart';
import '../../../core/design/az_waveform.dart';
import '../../../core/study/study_session_timer.dart';
import '../../../core/tts/az_tts_service.dart';
import '../../../data/db/database_providers.dart';

/// 缓慢听力声学训练中心：三步科学变速精听控制台 + 连读弱读实战句子靶场
class ListeningCenterPage extends ConsumerStatefulWidget {
  const ListeningCenterPage({super.key});

  @override
  ConsumerState<ListeningCenterPage> createState() =>
      _ListeningCenterPageState();
}

class _ListeningCenterPageState extends ConsumerState<ListeningCenterPage> {
  static const List<(String tag, String en, String cn, String tip)> _drills = [
    (
      '连读 + 失去爆破',
      "You can't connect the dots looking forward; you can only connect them looking backwards.",
      '你在向前看时无法把点滴串联起来；只有在回头看时才能将它们连成线。',
      '注意 can\'t /t/ 弱化失爆，connect the 中 /t/ 与 /ð/ 同化衔接。',
    ),
    (
      '介词与冠词弱读',
      'With this faith, we will be able to hew out of the mountain of despair a stone of hope.',
      '怀着这份信念，我们将能从绝望之山中劈出一块希望之石。',
      'out of the 常连读为 /aʊt̬əv ðə/，stone of hope 中 of 弱读为 /əv/。',
    ),
    (
      '日常高频连读',
      'Would you like a cup of coffee before we start the meeting?',
      '在我们开始开会之前，你想来一杯咖啡吗？',
      'Would you 同化为 /wʊdʒuː/，cup of 弱化为 /kʌpə/。',
    ),
    (
      '条件长句节奏',
      'Slow listening helps you hear how native speakers articulate consonants clearly.',
      '缓慢听力能帮你听清母语者是如何清晰发出辅音的。',
      '0.70x 慢听下重点捕捉 helps you 与 articulate 词尾清辅音。',
    ),
  ];

  bool _hideScript = false;
  int _activeDrill = 0;
  late final ForegroundStudyTimer _studyTimer;
  late final RecordStudyDurationFn _recordStudyDuration;

  @override
  void initState() {
    super.initState();
    _recordStudyDuration = ref.read(recordStudyDurationProvider);
    _studyTimer = ForegroundStudyTimer(
      moduleType: 'listening',
      targetId: 'listening_center',
      onSettle: (sec) => _recordStudyDuration(
        moduleType: 'listening',
        targetId: 'listening_center',
        durationSec: sec,
      ),
    )..start();
  }

  @override
  void dispose() {
    unawaited(_studyTimer.settle());
    super.dispose();
  }

  Future<void> _activateStage(double rate, {required bool slow}) async {
    final ctrl = ref.read(azAudioProvider.notifier);
    if (slow) {
      await ctrl.setSlowModeRate(rate);
      if (!ref.read(azAudioProvider).isSlowMode) {
        await ctrl.toggleSlowMode();
      }
    } else {
      await ctrl.setPlaybackRate(rate);
    }
    await _playDrill(_activeDrill);
  }

  Future<void> _playDrill(int idx) async {
    setState(() => _activeDrill = idx);
    final d = _drills[idx];
    await ref
        .read(azTtsServiceProvider)
        .speak(
          text: d.$2,
          voice: 'en-US-JennyNeural',
          title: '[${d.$1}] ${d.$2}',
          moduleType: 'listening_drill',
        );
    await ref
        .read(userDbProvider)
        .logLearningEvent(
          moduleType: 'listening',
          targetId: 'drill_$idx',
          action: 'speed_drill',
          durationSec: 0,
          playbackRate: ref.read(azAudioProvider).playbackRate,
        );
  }

  @override
  Widget build(BuildContext context) {
    final audio = ref.watch(azAudioProvider);
    final ctrl = ref.read(azAudioProvider.notifier);
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);

    final stages = [
      ('STAGE 01 · 抓细节', '0.70x 缓慢精听', 0.70, true, '保持原声调不变形，辨识连读与弱读尾音'),
      ('STAGE 02 · 对语感', '1.00x 母语原速', 1.00, false, '将已拆解的声音细节还原为自然语流'),
      ('STAGE 03 · 拉上限', '1.25x 进阶反应', 1.25, false, '提升大脑即时解码速率，回听原速更从容'),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1140),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. 三步变速精听法控制台
              AzSurfaceCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const AzEyebrow(
                          text: 'PITCH-PRESERVED ACOUSTIC CONSOLE',
                          accentDot: true,
                        ),
                        const Spacer(),
                        AzKeycapButton(
                          compact: true,
                          variant: audio.isLooping
                              ? AzButtonVariant.accent
                              : AzButtonVariant.secondary,
                          icon: Icons.repeat_one_rounded,
                          label: audio.isLooping ? '单句循环中' : '开启单句循环',
                          onPressed: ctrl.toggleLoop,
                        ),
                        const SizedBox(width: 8),
                        AzKeycapButton(
                          compact: true,
                          variant: _hideScript
                              ? AzButtonVariant.primary
                              : AzButtonVariant.secondary,
                          icon: _hideScript
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          label: _hideScript ? '盲听遮罩已开' : '开启盲听遮罩',
                          onPressed: () =>
                              setState(() => _hideScript = !_hideScript),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        for (var i = 0; i < stages.length; i++) ...[
                          if (i > 0) const SizedBox(width: 12),
                          Expanded(
                            child: AzSurfaceCard(
                              selected:
                                  (audio.playbackRate - stages[i].$3).abs() <
                                  0.04,
                              color: AzTheme.elevatedSurfaceColor(context),
                              padding: const EdgeInsets.all(14),
                              onTap: () => _activateStage(
                                stages[i].$3,
                                slow: stages[i].$4,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    stages[i].$1,
                                    style: AzTheme.monoMetricStyle(
                                      context,
                                      fontSize: 10.5,
                                      color: accent,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    stages[i].$2,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    stages[i].$5,
                                    style: TextStyle(
                                      fontSize: 11.8,
                                      color: AzTheme.mutedTextColor(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AzTheme.elevatedSurfaceColor(context),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AzTheme.subtleBorderColor(context),
                        ),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 240,
                            child: AzAcousticWaveform(
                              seedText: _drills[_activeDrill].$2,
                              isPlaying: audio.isPlaying,
                              isSlowMode: audio.isSlowMode,
                              barCount: 40,
                              height: 26,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                activeTrackColor: accent,
                                thumbColor: accent,
                                trackHeight: 3,
                              ),
                              child: Slider(
                                value: audio.playbackRate.clamp(0.5, 2.0),
                                min: 0.5,
                                max: 2.0,
                                divisions: 30,
                                onChanged: ctrl.setPlaybackRate,
                              ),
                            ),
                          ),
                          AzBadge(
                            label: '${audio.playbackRate.toStringAsFixed(2)}x',
                            tone: AzBadgeTone.ink,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // 2. 连读弱读实战靶场
              for (var i = 0; i < _drills.length; i++) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AzSurfaceCard(
                    selected: i == _activeDrill,
                    padding: const EdgeInsets.all(16),
                    onTap: () => _playDrill(i),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  AzBadge(
                                    label: 'DRILL 0${i + 1}',
                                    tone: i == _activeDrill
                                        ? AzBadgeTone.accent
                                        : AzBadgeTone.neutral,
                                  ),
                                  const SizedBox(width: 8),
                                  AzBadge(label: _drills[i].$1),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _hideScript
                                    ? '••••••••  [盲听模式开启中，点击先听语音辨音，右上角可揭晓原文]'
                                    : _drills[i].$2,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: _hideScript
                                      ? AzTheme.mutedTextColor(context)
                                      : scheme.onSurface,
                                ),
                              ),
                              if (!_hideScript) ...[
                                const SizedBox(height: 4),
                                Text(
                                  _drills[i].$3,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: AzTheme.secondaryTextColor(context),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '听音要领：${_drills[i].$4}',
                                  style: TextStyle(
                                    fontSize: 11.8,
                                    color: accent,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        AzKeycapButton(
                          variant: i == _activeDrill
                              ? AzButtonVariant.primary
                              : AzButtonVariant.secondary,
                          icon: Icons.play_arrow_rounded,
                          label: '精听此句',
                          onPressed: () => _playDrill(i),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
