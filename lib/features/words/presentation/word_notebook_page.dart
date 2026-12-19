import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../../../data/db/database_providers.dart';
import '../providers/word_study_providers.dart';

/// 生词本列表页：查看已收藏词汇，支持一键移出，点击任意词条直达单词卡复习
class WordNotebookPage extends ConsumerWidget {
  const WordNotebookPage({super.key});

  String _nextReviewSummary(WordWithProgress item) {
    final p = item.progress;
    if (p == null || p.reviewCount == 0 || p.nextReviewAt == null) {
      return '待首次复习';
    }
    final now = DateTime.now().toUtc();
    final due = DateTime.fromMillisecondsSinceEpoch(
      p.nextReviewAt!,
      isUtc: true,
    );
    final diff = due.difference(now);
    if (diff.isNegative || diff.inMinutes <= 0) {
      return '已到期复习';
    }
    if (diff.inHours < 1) {
      return '${diff.inMinutes} 分钟后复习';
    }
    if (diff.inDays < 1) {
      return '${diff.inHours} 小时后复习';
    }
    return '${diff.inDays} 天后复习';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overviewAsync = ref.watch(wordStudyOverviewProvider);
    final scheme = Theme.of(context).colorScheme;

    return overviewAsync.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (e, _) => Center(child: Text('加载生词本失败：$e')),
      data: (overview) {
        final items = overview.notebookWords;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 22, 28, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        '生词本',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '共 ${items.length} 词',
                        style: TextStyle(
                          fontSize: 15,
                          color: AzTheme.mutedTextColor(context),
                        ),
                      ),
                      const Spacer(),
                      if (items.isNotEmpty)
                        FilledButton.icon(
                          onPressed: () =>
                              context.go('/words/study?mode=notebook'),
                          icon: const Icon(Icons.play_arrow_rounded, size: 18),
                          label: const Text('卡片复习'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (items.isEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 42,
                      ),
                      decoration: BoxDecoration(
                        color: AzTheme.cardSurfaceColor(context),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AzTheme.subtleBorderColor(context),
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.bookmark_border_rounded,
                            size: 38,
                            color: AzTheme.mutedTextColor(context),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '生词本还是空的',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '在任意单词卡点击「加入生词本」，即可在这里集中查看并复习。',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: AzTheme.mutedTextColor(context),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      decoration: BoxDecoration(
                        color: AzTheme.cardSurfaceColor(context),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AzTheme.subtleBorderColor(context),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (var i = 0; i < items.length; i++) ...[
                            if (i > 0)
                              Divider(
                                height: 1,
                                thickness: 1,
                                indent: 18,
                                color: AzTheme.subtleBorderColor(context),
                              ),
                            _NotebookWordRow(
                              item: items[i],
                              scheduleText: _nextReviewSummary(items[i]),
                              onTap: () => context.go(
                                '/words/study?mode=notebook&word=${Uri.encodeQueryComponent(items[i].word.word)}',
                              ),
                              onRemove: () async {
                                await ref
                                    .read(userDbProvider)
                                    .upsertWordProgress(
                                      wordKey: items[i].word.word,
                                      isFavorite: false,
                                    );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NotebookWordRow extends StatefulWidget {
  const _NotebookWordRow({
    required this.item,
    required this.scheduleText,
    required this.onTap,
    required this.onRemove,
  });

  final WordWithProgress item;
  final String scheduleText;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  State<_NotebookWordRow> createState() => _NotebookWordRowState();
}

class _NotebookWordRowState extends State<_NotebookWordRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final w = widget.item.word;
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          color: _hovered
              ? AzTheme.elevatedSurfaceColor(context)
              : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          w.word,
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          w.phonetic.isNotEmpty ? w.phonetic : w.phoneticUs,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: AzTheme.mutedTextColor(context),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          widget.scheduleText,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: accent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      w.cnDefinition,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.45,
                        color: AzTheme.secondaryTextColor(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                tooltip: '移出生词本',
                onPressed: widget.onRemove,
                icon: Icon(
                  Icons.bookmark_remove_outlined,
                  size: 20,
                  color: AzTheme.mutedTextColor(context),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: AzTheme.mutedTextColor(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
