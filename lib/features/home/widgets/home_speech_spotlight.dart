import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../../../core/audio/az_audio_controller.dart';
import '../../../core/design/az_kit.dart';
import '../../../core/tts/az_tts_service.dart';
import '../../../data/db/content_db.dart';
import '../../../data/db/database_providers.dart';

/// 首页下半区「经典演讲双语精听精选」卡片：真实读取 speeches + speech_segments 表，支持一键原速/慢听
class HomeSpeechSpotlightCard extends ConsumerStatefulWidget {
  const HomeSpeechSpotlightCard({super.key});

  @override
  ConsumerState<HomeSpeechSpotlightCard> createState() =>
      _HomeSpeechSpotlightCardState();
}

class _HomeSpeechSpotlightCardState
    extends ConsumerState<HomeSpeechSpotlightCard> {
  int _speechIndex = 0;

  Future<void> _auditionSegment(
    Speech speech,
    SpeechSegment seg, {
    required bool slow,
  }) async {
    final audioCtrl = ref.read(azAudioProvider.notifier);
    if (slow && !ref.read(azAudioProvider).isSlowMode) {
      await audioCtrl.toggleSlowMode();
    } else if (!slow && ref.read(azAudioProvider).isSlowMode) {
      await audioCtrl.toggleSlowMode();
    }
    await ref
        .read(azTtsServiceProvider)
        .speak(
          text: seg.enText,
          voice: 'en-US-GuyNeural',
          title: '${speech.speaker} · ${seg.enText}',
          moduleType: 'speech_spotlight',
        );
    await ref
        .read(userDbProvider)
        .logLearningEvent(
          moduleType: 'speeches',
          targetId: speech.slug,
          action: slow ? 'slow_listen' : 'listen',
          durationSec: 20,
        );
  }

  String _shortSpeaker(String speaker) {
    if (speaker.contains('King')) return 'MLK';
    if (speaker.contains('Jobs')) return 'Jobs';
    if (speaker.contains('Lincoln')) return 'Lincoln';
    return speaker.split(' ').first;
  }

  @override
  Widget build(BuildContext context) {
    final speechesAsync = ref.watch(allSpeechesProvider);
    final scheme = Theme.of(context).colorScheme;

    return AzSurfaceCard(
      padding: const EdgeInsets.all(15),
      child: speechesAsync.when(
        loading: () => const SizedBox(
          height: 150,
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
        error: (e, _) => Text('演讲精选加载失败：$e'),
        data: (speeches) {
          if (speeches.isEmpty) return const SizedBox.shrink();
          final idx = _speechIndex % speeches.length;
          final sp = speeches[idx];
          final segsAsync = ref.watch(speechSegmentsProvider(sp.id));

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AzEyebrow(text: 'SPEECH SPOTLIGHT', accentDot: true),
                  const SizedBox(width: 8),
                  AzBadge(label: sp.difficulty, tone: AzBadgeTone.accent),
                  const Spacer(),
                  for (var i = 0; i < speeches.length; i++) ...[
                    if (i > 0) const SizedBox(width: 5),
                    GestureDetector(
                      onTap: () => setState(() => _speechIndex = i),
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: i == idx
                                ? scheme.onSurface
                                : AzTheme.elevatedSurfaceColor(context),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _shortSpeaker(speeches[i].speaker),
                            style: AzTheme.monoMetricStyle(
                              context,
                              fontSize: 10.5,
                              color: i == idx
                                  ? (AzTheme.isDark(context)
                                        ? AzTheme.darkFrame
                                        : Colors.white)
                                  : AzTheme.mutedTextColor(context),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 7),
              Text(
                '${sp.titleCn}  ·  ${sp.speaker}${sp.speechYear != null ? ' (${sp.speechYear})' : ''}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              segsAsync.when(
                loading: () => const SizedBox(height: 54),
                error: (e, _) => Text('$e'),
                data: (segs) {
                  if (segs.isEmpty) return const SizedBox.shrink();
                  final first = segs.first;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: AzTheme.elevatedSurfaceColor(context),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AzTheme.subtleBorderColor(context),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '“${first.enText}”',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontFamilyFallback:
                                    AzTheme.editorialSerifFallback,
                                fontSize: 13.4,
                                fontWeight: FontWeight.w600,
                                height: 1.38,
                                color: scheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              first.cnText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: AzTheme.secondaryTextColor(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 9),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          AzKeycapButton(
                            compact: true,
                            variant: AzButtonVariant.primary,
                            icon: Icons.play_arrow_rounded,
                            label: '原速试听',
                            onPressed: () =>
                                _auditionSegment(sp, first, slow: false),
                          ),
                          AzKeycapButton(
                            compact: true,
                            variant: AzButtonVariant.accent,
                            icon: Icons.hearing_rounded,
                            label: '0.70x 慢速拆解',
                            onPressed: () =>
                                _auditionSegment(sp, first, slow: true),
                          ),
                          AzKeycapButton(
                            compact: true,
                            variant: AzButtonVariant.secondary,
                            label: '进入双语演讲厅',
                            trailingIcon: Icons.arrow_forward_rounded,
                            onPressed: () => context.go('/speeches'),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
