import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../../../core/audio/az_audio_controller.dart';
import '../../../core/design/az_kit.dart';
import '../../../core/study/study_session_timer.dart';
import '../../../core/tts/az_tts_service.dart';
import '../../../data/db/content_db.dart';
import '../../../data/db/database_providers.dart';

/// 著名英语演讲双语精听厅：篇目卡座 + 中英对照/纯英盲听/中文回译三态 + 逐句时间轴点读与收藏
class SpeechesPage extends ConsumerStatefulWidget {
  const SpeechesPage({super.key});

  @override
  ConsumerState<SpeechesPage> createState() => _SpeechesPageState();
}

class _SpeechesPageState extends ConsumerState<SpeechesPage> {
  int _selectedSpeechIdx = 0;
  int _activeSegId = -1;
  String _readingMode = 'bilingual'; // bilingual | blind_en | recall_cn
  late final ForegroundStudyTimer _studyTimer;
  late final RecordStudyDurationFn _recordStudyDuration;

  @override
  void initState() {
    super.initState();
    _recordStudyDuration = ref.read(recordStudyDurationProvider);
    _studyTimer = ForegroundStudyTimer(
      moduleType: 'speeches',
      targetId: 'speeches_studio',
      onSettle: (sec) => _recordStudyDuration(
        moduleType: 'speeches',
        targetId: 'speeches_studio',
        durationSec: sec,
      ),
    )..start();
  }

  @override
  void dispose() {
    unawaited(_studyTimer.settle());
    super.dispose();
  }

  String _fmtMs(int ms) {
    final sec = ms ~/ 1000;
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _playSegment(
    Speech speech,
    SpeechSegment seg, {
    bool forceSlow = false,
  }) async {
    setState(() => _activeSegId = seg.id);
    if (forceSlow && !ref.read(azAudioProvider).isSlowMode) {
      await ref.read(azAudioProvider.notifier).toggleSlowMode();
    }
    await ref
        .read(azTtsServiceProvider)
        .speak(
          text: seg.enText,
          voice: 'en-US-GuyNeural',
          title: '${speech.speaker} [${_fmtMs(seg.startMs)}] · ${seg.enText}',
          moduleType: 'speeches',
        );
    await ref
        .read(userDbProvider)
        .saveProgressState(
          moduleType: 'speech',
          targetId: speech.slug,
          lastPositionMs: seg.startMs,
          lastPlaybackRate: ref.read(azAudioProvider).playbackRate,
        );
    await ref
        .read(userDbProvider)
        .logLearningEvent(
          moduleType: 'speeches',
          targetId: speech.slug,
          action: 'segment_listen',
          durationSec: 0,
        );
  }

  Future<void> _playFullSpeech(
    Speech speech,
    List<SpeechSegment> segs, {
    required bool slow,
  }) async {
    if (segs.isEmpty) return;
    final audioCtrl = ref.read(azAudioProvider.notifier);
    if (slow && !ref.read(azAudioProvider).isSlowMode) {
      await audioCtrl.toggleSlowMode();
    } else if (!slow && ref.read(azAudioProvider).isSlowMode) {
      await audioCtrl.toggleSlowMode();
    }
    final joined = segs.map((s) => s.enText).join(' ');
    await ref
        .read(azTtsServiceProvider)
        .speak(
          text: joined,
          voice: 'en-US-GuyNeural',
          title: '${speech.titleEn} · ${speech.speaker}',
          moduleType: 'speeches_full',
        );
    await ref
        .read(userDbProvider)
        .logLearningEvent(
          moduleType: 'speeches',
          targetId: speech.slug,
          action: 'complete',
          durationSec: 0,
        );
  }

  Future<void> _saveQuote(Speech speech, SpeechSegment seg) async {
    await ref
        .read(userDbProvider)
        .saveSentence(
          sourceText: seg.enText,
          targetText: seg.cnText,
          sourceLang: 'en',
          targetLang: 'zh',
          sourceType: 'speech_quote',
          engine: speech.speaker,
          isFavorite: true,
        );
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('演讲金句已收藏')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final speechesAsync = ref.watch(allSpeechesProvider);
    final progressMap =
        ref.watch(allProgressStatesMapProvider).asData?.value ?? const {};

    return speechesAsync.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (e, _) => Center(child: Text('演讲库加载失败：$e')),
      data: (speeches) {
        if (speeches.isEmpty) return const Center(child: Text('暂无演讲内容'));
        final idx = _selectedSpeechIdx % speeches.length;
        final activeSpeech = speeches[idx];
        final bookmarked =
            progressMap['speech:${activeSpeech.slug}']?.isBookmarked == true;
        final segsAsync = ref.watch(speechSegmentsProvider(activeSpeech.id));

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. 顶部名篇切换砖列
              SizedBox(
                height: 78,
                child: Row(
                  children: [
                    for (var i = 0; i < speeches.length; i++) ...[
                      if (i > 0) const SizedBox(width: 12),
                      Expanded(
                        child: AzSurfaceCard(
                          selected: i == idx,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          onTap: () => setState(() => _selectedSpeechIdx = i),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      speeches[i].speaker,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurface,
                                      ),
                                    ),
                                  ),
                                  AzBadge(
                                    label:
                                        '${speeches[i].speechYear ?? ''} · ${speeches[i].difficulty}',
                                    tone: i == idx
                                        ? AzBadgeTone.accent
                                        : AzBadgeTone.neutral,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                speeches[i].titleCn,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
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
              ),

              const SizedBox(height: 12),

              // 2. 演讲操作栏与阅读模式切换
              segsAsync.when(
                loading: () => const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => Expanded(child: Text('$e')),
                data: (segs) => Expanded(
                  child: AzSurfaceCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            AzKeycapButton(
                              variant: AzButtonVariant.primary,
                              icon: Icons.play_arrow_rounded,
                              label: '全文原速连播',
                              onPressed: () => _playFullSpeech(
                                activeSpeech,
                                segs,
                                slow: false,
                              ),
                            ),
                            AzKeycapButton(
                              variant: AzButtonVariant.accent,
                              icon: Icons.hearing_rounded,
                              label: '0.70x 全文慢听',
                              onPressed: () => _playFullSpeech(
                                activeSpeech,
                                segs,
                                slow: true,
                              ),
                            ),
                            AzKeycapButton(
                              variant: AzButtonVariant.secondary,
                              icon: bookmarked
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              label: bookmarked ? '已收藏名篇' : '收藏名篇',
                              onPressed: () => ref
                                  .read(userDbProvider)
                                  .saveProgressState(
                                    moduleType: 'speech',
                                    targetId: activeSpeech.slug,
                                    isBookmarked: !bookmarked,
                                  ),
                            ),
                            AzSegmentedControl<String>(
                              selected: _readingMode,
                              segments: const [
                                ('bilingual', '中英对照', null),
                                ('blind_en', '纯英盲听', null),
                                ('recall_cn', '看中回译', null),
                              ],
                              onChanged: (m) =>
                                  setState(() => _readingMode = m),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          activeSpeech.summaryCn,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AzTheme.mutedTextColor(context),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: ListView.separated(
                            itemCount: segs.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (ctx, i) {
                              final seg = segs[i];
                              final active = seg.id == _activeSegId;
                              final accent = AzTheme.brandAccent(ctx);
                              final scheme = Theme.of(ctx).colorScheme;

                              return GestureDetector(
                                onTap: () => _playSegment(activeSpeech, seg),
                                child: MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 140),
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? AzTheme.brandSoft(ctx)
                                          : AzTheme.elevatedSurfaceColor(ctx),
                                      borderRadius: BorderRadius.circular(11),
                                      border: Border.all(
                                        color: active
                                            ? accent.withValues(alpha: 0.5)
                                            : AzTheme.subtleBorderColor(ctx),
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(top: 2),
                                          child: Text(
                                            '${_fmtMs(seg.startMs)}–${_fmtMs(seg.endMs)}',
                                            style: AzTheme.monoMetricStyle(
                                              ctx,
                                              fontSize: 11,
                                              color: active
                                                  ? accent
                                                  : AzTheme.mutedTextColor(ctx),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              if (_readingMode != 'recall_cn')
                                                Text(
                                                  seg.enText,
                                                  style: TextStyle(
                                                    fontFamily: 'Georgia',
                                                    fontFamilyFallback: AzTheme
                                                        .editorialSerifFallback,
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w600,
                                                    height: 1.45,
                                                    color: scheme.onSurface,
                                                  ),
                                                ),
                                              if (_readingMode == 'bilingual')
                                                const SizedBox(height: 5),
                                              if (_readingMode != 'blind_en')
                                                Text(
                                                  seg.cnText,
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    height: 1.45,
                                                    color: AzTheme
                                                        .secondaryTextColor(
                                                          ctx,
                                                        ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        AzKeycapButton(
                                          compact: true,
                                          variant: AzButtonVariant.ghost,
                                          icon: Icons.hearing_rounded,
                                          label: '慢听',
                                          onPressed: () => _playSegment(
                                            activeSpeech,
                                            seg,
                                            forceSlow: true,
                                          ),
                                        ),
                                        AzKeycapButton(
                                          compact: true,
                                          variant: AzButtonVariant.ghost,
                                          icon: Icons.bookmark_add_outlined,
                                          label: '金句',
                                          onPressed: () =>
                                              _saveQuote(activeSpeech, seg),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
