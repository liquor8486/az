import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/shell/az_adaptive_shell.dart';
import '../../../app/theme/az_theme.dart';
import '../../../data/db/user_db.dart';
import '../providers/photo_words_providers.dart';

/// 「拍照单词」合集页（墨蓝编辑风）：
/// 细线描边网格展示照片缩略图 + 衬线英文单词 + 日期；无原图导入显示简洁占位与标注。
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
    final inkBlue = AzTheme.brandAccent(context);
    final hairline = AzTheme.subtleBorderColor(context);
    final weakText = AzTheme.mutedTextColor(context);

    return listAsync.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (e, _) => Center(child: Text('加载拍照单词失败：$e')),
      data: (records) {
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            isWide ? 64 : 24,
            isWide ? 32 : 20,
            isWide ? 64 : 24,
            32,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text(
                        '拍照单词',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.6,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '共 ${records.length} 条记录',
                        style: TextStyle(fontSize: 14, color: weakText),
                      ),
                      const Spacer(),
                      FilledButton(
                        onPressed: () => startPhotoWordFlow(context, ref),
                        style: FilledButton.styleFrom(
                          backgroundColor: inkBlue,
                          foregroundColor: AzTheme.isDark(context)
                              ? AzTheme.darkFrame
                              : Colors.white,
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
                  const SizedBox(height: 24),
                  if (records.isEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 48),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: hairline),
                          bottom: BorderSide(color: hairline),
                        ),
                      ),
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
                        const spacing = 18.0;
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
    final inkBlue = AzTheme.brandAccent(context);
    final hairline = AzTheme.subtleBorderColor(context);
    final weakText = AzTheme.mutedTextColor(context);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          decoration: BoxDecoration(
            color: AzTheme.canvasColor(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _hovered ? inkBlue.withValues(alpha: 0.55) : hairline,
            ),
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
                        decoration: BoxDecoration(
                          border: Border(bottom: BorderSide(color: hairline)),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '备份导入 · 无原图',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12.5, color: weakText),
                            ),
                          ],
                        ),
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.record.word,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontFamilyFallback: AzTheme.editorialSerifFallback,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: _hovered ? inkBlue : scheme.onSurface,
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
