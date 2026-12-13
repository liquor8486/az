import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../../../core/design/az_kit.dart';
import '../../../core/design/az_markdown_lite.dart';
import '../../../core/tts/az_tts_service.dart';
import '../../../data/db/database_providers.dart';

class _StudyLesson {
  const _StudyLesson({
    required this.keyId,
    required this.moduleType,
    required this.title,
    required this.badge,
    required this.summary,
    required this.markdown,
    required this.examplesJson,
    this.isChild = false,
  });

  final String keyId;
  final String moduleType;
  final String title;
  final String badge;
  final String summary;
  final String markdown;
  final String examplesJson;
  final bool isChild;
}

/// 八大词性工作坊（读取 parts_of_speech 表）
class PartsOfSpeechPage extends ConsumerWidget {
  const PartsOfSpeechPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posAsync = ref.watch(allPartsOfSpeechProvider);
    return posAsync.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (e, _) => Center(child: Text('词性专题加载失败：$e')),
      data: (list) => _EditorialCurriculumView(
        eyebrow: 'PARTS OF SPEECH',
        tocTitle: '八大核心词性目录',
        lessons: list
            .map(
              (p) => _StudyLesson(
                keyId: p.code,
                moduleType: 'pos',
                title: '${p.nameCn} · ${p.nameEn}',
                badge: p.code.toUpperCase(),
                summary: p.summary,
                markdown: p.rulesMd,
                examplesJson: p.examplesJson,
              ),
            )
            .toList(),
      ),
    );
  }
}

/// 系统语法章节阅读器（读取 grammar_chapters 表，支持两级目录与完成打卡）
class GrammarPage extends ConsumerWidget {
  const GrammarPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grammarAsync = ref.watch(allGrammarChaptersProvider);
    return grammarAsync.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (e, _) => Center(child: Text('语法章节加载失败：$e')),
      data: (list) => _EditorialCurriculumView(
        eyebrow: 'SYSTEMATIC GRAMMAR',
        tocTitle: '系统语法章节树',
        lessons: list
            .map(
              (g) => _StudyLesson(
                keyId: g.slug,
                moduleType: 'grammar',
                title: g.title,
                badge: g.level,
                summary: g.summary,
                markdown: g.contentMd,
                examplesJson: g.examplesJson,
                isChild: g.parentId != null,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _EditorialCurriculumView extends ConsumerStatefulWidget {
  const _EditorialCurriculumView({
    required this.eyebrow,
    required this.tocTitle,
    required this.lessons,
  });

  final String eyebrow;
  final String tocTitle;
  final List<_StudyLesson> lessons;

  @override
  ConsumerState<_EditorialCurriculumView> createState() =>
      _EditorialCurriculumViewState();
}

class _EditorialCurriculumViewState
    extends ConsumerState<_EditorialCurriculumView> {
  String? _selectedKey;

  List<Map<String, String>> _parseExamples(String rawJson) {
    try {
      final list = jsonDecode(rawJson) as List<dynamic>;
      return list.map((e) {
        final m = e as Map<String, dynamic>;
        return {
          'en': (m['en'] ?? '').toString(),
          'cn': (m['cn'] ?? '').toString(),
          'tag': (m['highlight'] ?? m['note'] ?? '').toString(),
        };
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _speakExample(_StudyLesson lesson, String en, String cn) async {
    await ref
        .read(azTtsServiceProvider)
        .speak(
          text: en,
          voice: 'en-US-JennyNeural',
          title: '$en · $cn',
          moduleType: lesson.moduleType,
        );
    await ref
        .read(userDbProvider)
        .logLearningEvent(
          moduleType: lesson.moduleType,
          targetId: lesson.keyId,
          action: 'listen_example',
          durationSec: 15,
        );
  }

  Future<void> _toggleCompleted(_StudyLesson lesson, bool current) async {
    await ref
        .read(userDbProvider)
        .saveProgressState(
          moduleType: lesson.moduleType,
          targetId: lesson.keyId,
          isCompleted: !current,
          scrollProgress: !current ? 1.0 : 0.0,
        );
    if (!current) {
      await ref
          .read(userDbProvider)
          .logLearningEvent(
            moduleType: lesson.moduleType,
            targetId: lesson.keyId,
            action: 'complete_chapter',
            durationSec: 120,
          );
    }
  }

  Future<void> _toggleBookmark(_StudyLesson lesson, bool current) async {
    await ref
        .read(userDbProvider)
        .saveProgressState(
          moduleType: lesson.moduleType,
          targetId: lesson.keyId,
          isBookmarked: !current,
        );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.lessons.isEmpty) {
      return const Center(child: Text('暂无章节内容'));
    }
    final progressMap =
        ref.watch(allProgressStatesMapProvider).asData?.value ?? const {};
    final active = widget.lessons.firstWhere(
      (l) => l.keyId == _selectedKey,
      orElse: () => widget.lessons.first,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 780;
          final toc = _buildToc(context, active, progressMap);
          final reader = _buildReader(context, active, progressMap);

          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(width: 262, child: toc),
                const SizedBox(width: 14),
                Expanded(child: reader),
              ],
            );
          }
          return Column(
            children: [
              SizedBox(height: 145, child: toc),
              const SizedBox(height: 12),
              Expanded(child: reader),
            ],
          );
        },
      ),
    );
  }

  Widget _buildToc(
    BuildContext context,
    _StudyLesson active,
    Map<String, dynamic> progressMap,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);

    return AzSurfaceCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 2, 6, 8),
            child: Text(
              widget.tocTitle,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AzTheme.mutedTextColor(context),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: widget.lessons.length,
              separatorBuilder: (_, _) => const SizedBox(height: 4),
              itemBuilder: (context, i) {
                final l = widget.lessons[i];
                final isSel = l.keyId == active.keyId;
                final state = progressMap['${l.moduleType}:${l.keyId}'];
                final done = state?.isCompleted == true;

                return GestureDetector(
                  onTap: () => setState(() => _selectedKey = l.keyId),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      padding: EdgeInsets.fromLTRB(
                        l.isChild ? 20 : 10,
                        8,
                        10,
                        8,
                      ),
                      decoration: BoxDecoration(
                        color: isSel
                            ? AzTheme.brandSoft(context)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8.5),
                        border: isSel
                            ? Border.all(color: accent.withValues(alpha: 0.35))
                            : null,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            done
                                ? Icons.check_circle_rounded
                                : (l.isChild
                                      ? Icons.subdirectory_arrow_right_rounded
                                      : Icons.article_outlined),
                            size: 15,
                            color: done
                                ? accent
                                : (isSel
                                      ? accent
                                      : AzTheme.mutedTextColor(context)),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: isSel
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isSel
                                    ? scheme.onSurface
                                    : AzTheme.secondaryTextColor(context),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          AzBadge(
                            label: l.badge,
                            tone: isSel
                                ? AzBadgeTone.accent
                                : AzBadgeTone.neutral,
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
    );
  }

  Widget _buildReader(
    BuildContext context,
    _StudyLesson lesson,
    Map<String, dynamic> progressMap,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final syncKey = '${lesson.moduleType}:${lesson.keyId}';
    final state = progressMap[syncKey];
    final completed = state?.isCompleted == true;
    final bookmarked = state?.isBookmarked == true;
    final examples = _parseExamples(lesson.examplesJson);

    return AzSurfaceCard(
      padding: const EdgeInsets.all(22),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AzEyebrow(text: widget.eyebrow, accentDot: true),
                const SizedBox(width: 8),
                AzBadge(label: lesson.badge, tone: AzBadgeTone.accent),
                const Spacer(),
                AzKeycapButton(
                  compact: true,
                  variant: bookmarked
                      ? AzButtonVariant.primary
                      : AzButtonVariant.secondary,
                  icon: bookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  label: bookmarked ? '已收藏' : '收藏',
                  onPressed: () => _toggleBookmark(lesson, bookmarked),
                ),
                const SizedBox(width: 8),
                AzKeycapButton(
                  compact: true,
                  variant: completed
                      ? AzButtonVariant.accent
                      : AzButtonVariant.secondary,
                  icon: completed
                      ? Icons.check_circle_rounded
                      : Icons.check_circle_outline_rounded,
                  label: completed ? '已完成打卡' : '标记学完',
                  onPressed: () => _toggleCompleted(lesson, completed),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              lesson.title,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              lesson.summary,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.5,
                color: AzTheme.secondaryTextColor(context),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(height: 1),
            ),
            AzMarkdownView(markdown: lesson.markdown),

            if (examples.isNotEmpty) ...[
              const SizedBox(height: 18),
              const AzEyebrow(text: 'BILINGUAL EXAMPLES · 双语例句跟读'),
              const SizedBox(height: 10),
              for (final ex in examples)
                Padding(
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
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    ex['en']!,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                  if (ex['tag']!.isNotEmpty)
                                    AzBadge(
                                      label: ex['tag']!,
                                      tone: AzBadgeTone.accent,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                ex['cn']!,
                                style: TextStyle(
                                  fontSize: 12.8,
                                  color: AzTheme.secondaryTextColor(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        AzKeycapButton(
                          compact: true,
                          variant: AzButtonVariant.primary,
                          icon: Icons.volume_up_rounded,
                          label: '试听',
                          onPressed: () =>
                              _speakExample(lesson, ex['en']!, ex['cn']!),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
