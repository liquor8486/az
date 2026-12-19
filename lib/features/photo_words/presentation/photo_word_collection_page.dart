import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../../../data/db/user_db.dart';
import '../providers/photo_words_providers.dart';

/// 「拍照单词」合集页：网格展示全部拍照记录（照片缩略图 + 单词 + 日期），
/// 导入无原图的记录显示简洁占位图并标注；点击进入详情页。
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
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);

    return listAsync.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (e, _) => Center(child: Text('加载拍照单词失败：$e')),
      data: (records) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 20, 28, 28),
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
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '共 ${records.length} 条记录',
                        style: TextStyle(
                          fontSize: 14.5,
                          color: AzTheme.mutedTextColor(context),
                        ),
                      ),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: () => startPhotoWordFlow(context, ref),
                        style: FilledButton.styleFrom(backgroundColor: accent),
                        icon: const Icon(Icons.photo_camera_outlined, size: 18),
                        label: const Text('拍照识词'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (records.isEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 48,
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
                            Icons.photo_camera_outlined,
                            size: 40,
                            color: AzTheme.mutedTextColor(context),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '还没有拍照单词记录',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '点击右上角「拍照识词」识别身边物品，保存后就会展示在这里。',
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
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cols = constraints.maxWidth >= 620 ? 3 : 2;
                        const spacing = 14.0;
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

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          decoration: BoxDecoration(
            color: AzTheme.cardSurfaceColor(context),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _hovered
                  ? AzTheme.brandAccent(context).withValues(alpha: 0.55)
                  : AzTheme.subtleBorderColor(context),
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
                        color: AzTheme.elevatedSurfaceColor(context),
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.image_not_supported_outlined,
                              size: 28,
                              color: AzTheme.mutedTextColor(context),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '备份导入 · 无原图',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AzTheme.mutedTextColor(context),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.record.word,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.dateLabel,
                      style: TextStyle(
                        fontSize: 12,
                        color: AzTheme.mutedTextColor(context),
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
