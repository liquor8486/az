import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/shell/az_adaptive_shell.dart';
import '../../../app/theme/az_theme.dart';
import '../../../data/db/database_providers.dart';
import '../providers/word_study_providers.dart';

/// 生词本列表页（苹果式）：白卡圆角 22 轻阴影分组 + 无衬线单词 + 苹果蓝胶囊「卡片复习」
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
    final isWide =
        MediaQuery.sizeOf(context).width >= AzAdaptiveShell.wideBreakpoint;
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);
    final hairline = AzTheme.subtleBorderColor(context);
    final weakText = AzTheme.mutedTextColor(context);

    return overviewAsync.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (e, _) => Center(child: Text('加载生词本失败：$e')),
      data: (overview) {
        final items = overview.notebookWords;

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            isWide ? 48 : 20,
            isWide ? 34 : 20,
            isWide ? 48 : 20,
            36,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '共 ${items.length} 词',
                              style: AzTheme.pageKickerStyle(context),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '生词本',
                              style: AzTheme.pageTitleStyle(
                                context,
                                fontSize: isWide ? 34 : 32,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (items.isNotEmpty)
                        FilledButton(
                          onPressed: () =>
                              context.go('/words/study?mode=notebook'),
                          style: FilledButton.styleFrom(
                            backgroundColor: accent,
                            foregroundColor: Colors.white,
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 11,
                            ),
                          ),
                          child: const Text('卡片复习'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (items.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(28),
                      decoration: AzTheme.appleCardDecoration(context),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '生词本还是空的',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '在任意单词卡点击「加入生词本」，即可在这里集中查看并复习。',
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.5,
                              color: weakText,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      decoration: AzTheme.appleCardDecoration(context),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (var i = 0; i < items.length; i++) ...[
                            if (i > 0)
                              Divider(
                                height: 1,
                                thickness: 1,
                                indent: 22,
                                endIndent: 22,
                                color: hairline,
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
    final weakText = AzTheme.mutedTextColor(context);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          color: _hovered
              ? (AzTheme.isDark(context)
                    ? Colors.white.withValues(alpha: 0.04)
                    : Colors.black.withValues(alpha: 0.02))
              : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          w.word,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: scheme.onSurface,
                          ),
                        ),
                        Text(
                          w.phonetic.isNotEmpty ? w.phonetic : w.phoneticUs,
                          style: AzTheme.ipaTextStyle(context, fontSize: 13.5),
                        ),
                        Text(
                          widget.scheduleText,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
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
                        height: 1.5,
                        color: AzTheme.secondaryTextColor(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: widget.onRemove,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 6,
                  ),
                  child: Text(
                    '移出',
                    style: TextStyle(fontSize: 13, color: weakText),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '›',
                  style: TextStyle(fontSize: 18, height: 1, color: weakText),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
