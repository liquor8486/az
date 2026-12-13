import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../../../core/audio/az_audio_controller.dart';
import '../../../core/design/az_kit.dart';
import '../../../core/tts/az_tts_service.dart';
import '../../../data/db/content_db.dart';
import '../../../data/db/database_providers.dart';
import '../../../data/db/user_db.dart';

/// 趣味词库工作坊：左词条索引 + 右编辑级词典卡片（双解/趣味记忆/词根/双语例句朗读/掌握度同步）
class VocabularyPage extends ConsumerStatefulWidget {
  const VocabularyPage({super.key});

  @override
  ConsumerState<VocabularyPage> createState() => _VocabularyPageState();
}

class _VocabularyPageState extends ConsumerState<VocabularyPage> {
  String _filter = 'all';
  String _query = '';
  int _selectedWordId = -1;

  List<String> _parsePos(String raw) {
    try {
      return (jsonDecode(raw) as List<dynamic>).map((e) => '$e').toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _speak(
    String text, {
    required String title,
    bool uk = false,
    bool slow = false,
    required String wordKey,
  }) async {
    if (slow && !ref.read(azAudioProvider).isSlowMode) {
      await ref.read(azAudioProvider.notifier).toggleSlowMode();
    }
    await ref
        .read(azTtsServiceProvider)
        .speak(
          text: text,
          voice: uk ? 'en-GB-SoniaNeural' : 'en-US-JennyNeural',
          title: title,
          moduleType: 'vocabulary',
        );
    await ref
        .read(userDbProvider)
        .logLearningEvent(
          moduleType: 'vocabulary',
          targetId: wordKey,
          action: 'study_word',
          durationSec: 18,
        );
  }

  Future<void> _setStatus(Word w, String status) async {
    await ref
        .read(userDbProvider)
        .upsertWordProgress(
          wordKey: w.word,
          status: status,
          familiarity: switch (status) {
            'mastered' => 5,
            'learning' => 3,
            _ => 0,
          },
        );
  }

  Future<void> _toggleFav(Word w, bool current) async {
    await ref
        .read(userDbProvider)
        .upsertWordProgress(wordKey: w.word, isFavorite: !current);
  }

  Future<void> _saveExampleSentence(WordExample ex) async {
    await ref
        .read(userDbProvider)
        .saveSentence(
          sourceText: ex.enSentence,
          targetText: ex.cnTranslation,
          sourceLang: 'en',
          targetLang: 'zh',
          sourceType: 'vocab_example',
          engine: 'curated',
          isFavorite: true,
        );
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('例句已加入句子收藏本')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final wordsAsync = ref.watch(featuredWordsProvider);
    final progressMap =
        ref.watch(allWordProgressMapProvider).asData?.value ??
        const <String, UserWordProgressData>{};

    return wordsAsync.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (e, _) => Center(child: Text('词库加载失败：$e')),
      data: (words) {
        final masteredCount = words
            .where((w) => progressMap[w.word.toLowerCase()]?.status == 'mastered')
            .length;
        final filtered = words.where((w) {
          final p = progressMap[w.word.toLowerCase()];
          final matchFilter = switch (_filter) {
            'fav' => p?.isFavorite == true,
            'learning' => p?.status == 'learning',
            'mastered' => p?.status == 'mastered',
            _ => true,
          };
          if (!matchFilter) return false;
          if (_query.trim().isEmpty) return true;
          final q = _query.trim().toLowerCase();
          return w.word.toLowerCase().contains(q) ||
              w.cnDefinition.toLowerCase().contains(q) ||
              w.enDefinition.toLowerCase().contains(q);
        }).toList();

        final selected = filtered.isNotEmpty
            ? filtered.firstWhere(
                (w) => w.id == _selectedWordId,
                orElse: () => filtered.first,
              )
            : (words.isNotEmpty ? words.first : null);

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  AzSegmentedControl<String>(
                    selected: _filter,
                    segments: const [
                      ('all', '全部词条', null),
                      ('fav', '生词本 ★', null),
                      ('learning', '学习中', null),
                      ('mastered', '已掌握', null),
                    ],
                    onChanged: (v) => setState(() => _filter = v),
                  ),
                  SizedBox(
                    width: 210,
                    child: TextField(
                      onChanged: (v) => setState(() => _query = v),
                      style: const TextStyle(fontSize: 12.5),
                      decoration: const InputDecoration(
                        hintText: '搜索英文单词或释义...',
                        prefixIcon: Icon(Icons.search_rounded, size: 16),
                      ),
                    ),
                  ),
                  AzBadge(
                    label: '已掌握 $masteredCount / ${words.length}',
                    tone: AzBadgeTone.accent,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 780;
                    final listPane = _buildWordList(
                      context,
                      filtered,
                      selected,
                      progressMap,
                    );
                    final detailPane = selected != null
                        ? _buildDetail(context, selected, progressMap)
                        : const SizedBox.shrink();

                    if (isWide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(width: 274, child: listPane),
                          const SizedBox(width: 14),
                          Expanded(child: detailPane),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        SizedBox(height: 165, child: listPane),
                        const SizedBox(height: 12),
                        Expanded(child: detailPane),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWordList(
    BuildContext context,
    List<Word> words,
    Word? selected,
    Map<String, UserWordProgressData> progressMap,
  ) {
    if (words.isEmpty) {
      return const AzSurfaceCard(
        child: Center(child: Text('当前筛选下暂无词条')),
      );
    }
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);

    return AzSurfaceCard(
      padding: const EdgeInsets.all(10),
      child: ListView.separated(
        itemCount: words.length,
        separatorBuilder: (_, _) => const SizedBox(height: 4),
        itemBuilder: (context, i) {
          final w = words[i];
          final isSel = selected?.id == w.id;
          final p = progressMap[w.word.toLowerCase()];
          final status = p?.status ?? 'new';
          final isFav = p?.isFavorite ?? false;

          return GestureDetector(
            onTap: () => setState(() => _selectedWordId = w.id),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: isSel ? AzTheme.brandSoft(context) : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  border: isSel
                      ? Border.all(color: accent.withValues(alpha: 0.35))
                      : null,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: switch (status) {
                          'mastered' => accent,
                          'learning' => AzTheme.warmAmber,
                          _ => AzTheme.subtleBorderColor(context),
                        },
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                w.word,
                                style: TextStyle(
                                  fontSize: 13.8,
                                  fontWeight: FontWeight.w700,
                                  color: scheme.onSurface,
                                ),
                              ),
                              if (isFav) ...[
                                const SizedBox(width: 5),
                                const Icon(
                                  Icons.star_rounded,
                                  size: 13,
                                  color: AzTheme.warmAmber,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            w.cnDefinition,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AzTheme.mutedTextColor(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    AzBadge(label: w.level),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetail(
    BuildContext context,
    Word w,
    Map<String, UserWordProgressData> progressMap,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final p = progressMap[w.word.toLowerCase()];
    final status = p?.status ?? 'new';
    final isFav = p?.isFavorite ?? false;
    final posList = _parsePos(w.posTagsJson);
    final examplesAsync = ref.watch(wordExamplesProvider(w.id));

    return AzSurfaceCard(
      padding: const EdgeInsets.all(22),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const AzEyebrow(text: 'LEXICON ENTRY', accentDot: true),
                const SizedBox(width: 8),
                AzBadge(label: w.level, tone: AzBadgeTone.accent),
                for (final pos in posList) ...[
                  const SizedBox(width: 5),
                  AzBadge(label: pos),
                ],
                const Spacer(),
                AzKeycapButton(
                  compact: true,
                  variant: isFav
                      ? AzButtonVariant.primary
                      : AzButtonVariant.secondary,
                  icon: isFav ? Icons.star_rounded : Icons.star_border_rounded,
                  label: isFav ? '已收藏' : '加入生词本',
                  onPressed: () => _toggleFav(w, isFav),
                ),
                const SizedBox(width: 8),
                AzSegmentedControl<String>(
                  selected: status,
                  segments: const [
                    ('new', '未学', null),
                    ('learning', '学习中', null),
                    ('mastered', '已掌握', null),
                  ],
                  onChanged: (s) => _setStatus(w, s),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(w.word, style: AzTheme.editorialWordStyle(context, fontSize: 40)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                AzKeycapButton(
                  variant: AzButtonVariant.primary,
                  icon: Icons.volume_up_rounded,
                  label: '美音 ${w.phoneticUs}',
                  onPressed: () => _speak(
                    w.word,
                    title: '${w.word} (US)',
                    wordKey: w.word,
                  ),
                ),
                AzKeycapButton(
                  variant: AzButtonVariant.secondary,
                  icon: Icons.record_voice_over_rounded,
                  label: '英音 ${w.phoneticUk}',
                  onPressed: () => _speak(
                    w.word,
                    title: '${w.word} (UK)',
                    uk: true,
                    wordKey: w.word,
                  ),
                ),
                AzKeycapButton(
                  variant: AzButtonVariant.secondary,
                  icon: Icons.hearing_rounded,
                  label: '0.70x 慢速拼读',
                  onPressed: () => _speak(
                    w.word,
                    title: '${w.word} (慢速)',
                    slow: true,
                    wordKey: w.word,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              w.cnDefinition,
              style: TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              w.enDefinition,
              style: TextStyle(
                fontSize: 13.8,
                height: 1.5,
                color: AzTheme.secondaryTextColor(context),
              ),
            ),
            const SizedBox(height: 16),

            // 趣味记忆 + 词根技巧双卡
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _MemoryBox(
                    title: '趣味画面记忆钩子',
                    icon: Icons.lightbulb_outline_rounded,
                    body: w.funMnemonic,
                  ),
                ),
                if (w.memoryTips.isNotEmpty) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MemoryBox(
                      title: '词根词缀与派生联想',
                      icon: Icons.hub_outlined,
                      body: w.memoryTips,
                    ),
                  ),
                ],
              ],
            ),

            const SizedBox(height: 18),
            const AzEyebrow(text: 'CONTEXTUAL SENTENCES · 真实例句跟读'),
            const SizedBox(height: 10),
            examplesAsync.when(
              loading: () => const CircularProgressIndicator(strokeWidth: 2),
              error: (e, _) => Text('$e'),
              data: (examples) => Column(
                children: examples
                    .map(
                      (ex) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Container(
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: AzTheme.elevatedSurfaceColor(context),
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: AzTheme.subtleBorderColor(context),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      ex.enSentence,
                                      style: TextStyle(
                                        fontSize: 13.8,
                                        fontWeight: FontWeight.w700,
                                        color: scheme.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      ex.cnTranslation,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: AzTheme.secondaryTextColor(
                                          context,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              AzKeycapButton(
                                compact: true,
                                variant: AzButtonVariant.secondary,
                                icon: Icons.bookmark_add_outlined,
                                label: '存句',
                                onPressed: () => _saveExampleSentence(ex),
                              ),
                              const SizedBox(width: 6),
                              AzKeycapButton(
                                compact: true,
                                variant: AzButtonVariant.primary,
                                icon: Icons.volume_up_rounded,
                                label: '朗读',
                                onPressed: () => _speak(
                                  ex.enSentence,
                                  title: ex.enSentence,
                                  wordKey: w.word,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MemoryBox extends StatelessWidget {
  const _MemoryBox({
    required this.title,
    required this.icon,
    required this.body,
  });

  final String title;
  final IconData icon;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AzTheme.elevatedSurfaceColor(context),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AzTheme.subtleBorderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: AzTheme.brandAccent(context)),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: TextStyle(
              fontSize: 12.8,
              height: 1.5,
              color: AzTheme.secondaryTextColor(context),
            ),
          ),
        ],
      ),
    );
  }
}
