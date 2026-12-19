import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../../../core/tts/az_tts_service.dart';
import '../../../data/db/database_providers.dart';
import '../../../data/db/user_db.dart';
import '../../profile/providers/profile_providers.dart';
import '../data/photo_word_storage.dart';
import '../providers/photo_words_providers.dart';

/// 拍照单词详情页：
/// 大图（导入无原图时显示占位图并标注）、单词、音标、释义、TTS 发音、
/// 已在生词本/已学状态标注（不重复添加）、加入生词本、删除记录。
class PhotoWordDetailPage extends ConsumerStatefulWidget {
  const PhotoWordDetailPage({super.key, required this.recordId});

  final String recordId;

  @override
  ConsumerState<PhotoWordDetailPage> createState() =>
      _PhotoWordDetailPageState();
}

class _PhotoWordDetailPageState extends ConsumerState<PhotoWordDetailPage> {
  bool _speaking = false;
  bool _addingToNotebook = false;

  String _formatDateTime(int utcMs) {
    final dt = DateTime.fromMillisecondsSinceEpoch(utcMs, isUtc: true).toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)} ${two(dt.hour)}:${two(dt.minute)}';
  }

  Future<void> _speak(String word) async {
    if (_speaking || word.isEmpty) return;
    setState(() => _speaking = true);
    try {
      final voice =
          ref.read(userProfileProvider).asData?.value.defaultTtsVoice ??
          'en-US-JennyNeural';
      await ref
          .read(azTtsServiceProvider)
          .speak(
            text: word,
            voice: voice,
            title: word,
            moduleType: 'photo_words',
          );
    } finally {
      if (mounted) setState(() => _speaking = false);
    }
  }

  Future<void> _addToNotebook(String word) async {
    if (_addingToNotebook) return;
    setState(() => _addingToNotebook = true);
    try {
      await ref
          .read(userDbProvider)
          .upsertWordProgress(wordKey: word, isFavorite: true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('已将「$word」加入生词本')),
        );
      }
    } finally {
      if (mounted) setState(() => _addingToNotebook = false);
    }
  }

  Future<void> _confirmAndDelete(PhotoWordRecord record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          '删除拍照记录',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        content: Text('确定删除「${record.word}」这条拍照记录吗？本机保存的原图也将一并清理。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
            ),
            child: const Text('确认删除'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await ref
        .read(photoWordStorageProvider)
        .deletePhotoFile(record.localPhotoFileName);
    await ref.read(userDbProvider).softDeletePhotoWord(record.syncId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已删除该条拍照记录')),
    );
    context.go('/photo-words');
  }

  @override
  Widget build(BuildContext context) {
    final listAsync = ref.watch(photoWordsListProvider);
    final progressMap =
        ref.watch(allWordProgressMapProvider).asData?.value ??
        const <String, UserWordProgressData>{};
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);

    return listAsync.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (e, _) => Center(child: Text('加载详情失败：$e')),
      data: (records) {
        PhotoWordRecord? record;
        for (final r in records) {
          if (r.syncId == widget.recordId) {
            record = r;
            break;
          }
        }
        if (record == null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '未找到该拍照记录',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => context.go('/photo-words'),
                  child: const Text('返回拍照单词合集'),
                ),
              ],
            ),
          );
        }

        final rec = record;
        final fileAsync = ref.watch(
          photoWordFileProvider(rec.localPhotoFileName),
        );
        final File? photoFile = fileAsync.asData?.value;
        final progress = progressMap[rec.word.toLowerCase()];
        final inNotebook = progress?.isFavorite ?? false;
        final learnedStatus = progress == null || progress.reviewCount == 0
            ? null
            : (progress.status == 'mastered' ? '已掌握' : '已学（学习中）');

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 20, 28, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 780),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 660;
                  final photoWidget = Container(
                    height: isWide ? 360 : 250,
                    decoration: BoxDecoration(
                      color: AzTheme.cardSurfaceColor(context),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AzTheme.subtleBorderColor(context),
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: photoFile != null && photoFile.existsSync()
                        ? Image.file(photoFile, fit: BoxFit.cover)
                        : Container(
                            color: AzTheme.elevatedSurfaceColor(context),
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.image_not_supported_outlined,
                                  size: 42,
                                  color: AzTheme.mutedTextColor(context),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  '跨端备份导入（无本地原图）',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AzTheme.secondaryTextColor(context),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '备份文件仅保留单词与拍摄时间，不含照片本体。',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: AzTheme.mutedTextColor(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  );

                  final infoWidget = Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AzTheme.cardSurfaceColor(context),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AzTheme.subtleBorderColor(context),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rec.word,
                          style: TextStyle(
                            fontSize: 38,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            if (rec.phonetic.isNotEmpty) ...[
                              Text(
                                rec.phonetic,
                                style: TextStyle(
                                  fontSize: 17,
                                  color: AzTheme.secondaryTextColor(context),
                                ),
                              ),
                              const SizedBox(width: 12),
                            ],
                            InkWell(
                              onTap: () => _speak(rec.word),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AzTheme.brandSoft(context),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _speaking
                                          ? Icons.graphic_eq_rounded
                                          : Icons.volume_up_rounded,
                                      size: 18,
                                      color: accent,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      _speaking ? '朗读中' : '发音',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: accent,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        // 词库学习 / 生词本状态标注（不重复添加）
                        if (inNotebook || learnedStatus != null) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              if (inNotebook)
                                _StatusChip(label: '已在生词本', color: accent),
                              if (learnedStatus != null)
                                _StatusChip(
                                  label: learnedStatus,
                                  color: const Color(0xFF0284C7),
                                ),
                            ],
                          ),
                        ],

                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Divider(
                            height: 1,
                            color: AzTheme.subtleBorderColor(context),
                          ),
                        ),
                        Text(
                          rec.meaningZh.isNotEmpty ? rec.meaningZh : '暂无释义',
                          style: TextStyle(
                            fontSize: 16.5,
                            height: 1.6,
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          '记录时间：${_formatDateTime(rec.capturedAt)}',
                          style: TextStyle(
                            fontSize: 13,
                            color: AzTheme.mutedTextColor(context),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 22),

                        // 操作按钮：加入生词本（已在则禁用防重复） + 删除记录
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 46,
                                child: FilledButton.icon(
                                  onPressed: inNotebook || _addingToNotebook
                                      ? null
                                      : () => _addToNotebook(rec.word),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: accent,
                                  ),
                                  icon: Icon(
                                    inNotebook
                                        ? Icons.bookmark_added_rounded
                                        : Icons.bookmark_add_outlined,
                                    size: 19,
                                  ),
                                  label: Text(
                                    inNotebook ? '已在生词本' : '加入生词本',
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            SizedBox(
                              height: 46,
                              child: OutlinedButton.icon(
                                onPressed: () => _confirmAndDelete(rec),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFFB91C1C),
                                  side: const BorderSide(
                                    color: Color(0xFFFECACA),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 19,
                                ),
                                label: const Text('删除记录'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 48, child: photoWidget),
                        const SizedBox(width: 20),
                        Expanded(flex: 52, child: infoWidget),
                      ],
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      photoWidget,
                      const SizedBox(height: 16),
                      infoWidget,
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
