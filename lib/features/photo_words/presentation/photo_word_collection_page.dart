import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/shell/az_adaptive_shell.dart';
import '../../../app/theme/az_theme.dart';
import '../../../data/db/user_db.dart';
import '../providers/photo_words_providers.dart';

/// 「拍照单词」合集页（苹果式）：
/// 浅灰底 + 大标题 + 纯白圆角 22 轻阴影网格卡片；无原图导入显示简洁占位与标注。
class PhotoWordCollectionPage extends ConsumerWidget {
  const PhotoWordCollectionPage({super.key});

  String _formatDate(int utcMs) {
    final dt = DateTime.fromMillisecondsSinceEpoch(utcMs, isUtc: true).toLocal();
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listAsync = ref.watch(photoWordsListProvider);
    final isWide =
        MediaQuery.sizeOf(context).width >= AzAdaptiveShell.wideBreakpoint;
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);
    final weakText = AzTheme.mutedTextColor(context);

    return listAsync.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (e, _) => Center(child: Text('加载拍照单词失败：$e')),
      data: (records) {
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            isWide ? 48 : 20,
            isWide ? 34 : 20,
            isWide ? 48 : 20,
            36,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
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
                              '共 ${records.length} 条记录',
                              style: AzTheme.pageKickerStyle(context),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '拍照单词',
                              style: AzTheme.pageTitleStyle(
                                context,
                                fontSize: isWide ? 34 : 32,
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton(
                        onPressed: () => startPhotoWordFlow(context, ref),
                        style: FilledButton.styleFrom(
                          backgroundColor: accent,
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 11,
                          ),
                        ),
                        child: const Text(
                          '拍照识词',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (records.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(28),
                      decoration: AzTheme.appleCardDecoration(context),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '还没有拍照单词记录',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '点击右上角「拍照识词」识别身边物品，保存后就会展示在这里。',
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
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cols = constraints.maxWidth >= 620 ? 3 : 2;
                        const spacing = 16.0;
                        final cardWidth =
                            (constraints.maxWidth - spacing * (cols - 1)) /
                            cols;

                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: records.map((rec) {
                            return SizedBox(
                              width: cardWidth,
                              child: _PhotoWordGridCard(
                                record: rec,
                                dateLabel: _formatDate(rec.capturedAt),
                                onTap: () => context.go(
                                  '/photo-words/detail/${rec.syncId}',
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      },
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

class _PhotoWordGridCard extends ConsumerStatefulWidget {
  const _PhotoWordGridCard({
    required this.record,
    required this.dateLabel,
    required this.onTap,
  });

  final PhotoWordRecord record;
  final String dateLabel;
  final VoidCallback onTap;

  @override
  ConsumerState<_PhotoWordGridCard> createState() => _PhotoWordGridCardState();
}

class _PhotoWordGridCardState extends ConsumerState<_PhotoWordGridCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final fileAsync = ref.watch(
      photoWordFileProvider(widget.record.localPhotoFileName),
    );
    final File? photoFile = fileAsync.asData?.value;
    final scheme = Theme.of(context).colorScheme;
    final weakText = AzTheme.mutedTextColor(context);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          decoration: AzTheme.appleCardDecoration(
            context,
            hovered: _hovered,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 4 / 3,
                child: photoFile != null && photoFile.existsSync()
                    ? Image.file(photoFile, fit: BoxFit.cover)
                    : Container(
                        padding: const EdgeInsets.all(14),
                        color: AzTheme.elevatedSurfaceColor(context),
                        child: Center(
                          child: Text(
                            '备份导入 · 无原图',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12.5, color: weakText),
                          ),
                        ),
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 13, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.record.word,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.dateLabel,
                      style: TextStyle(
                        fontSize: 12,
                        color: weakText,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
