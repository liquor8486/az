import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/shell/az_adaptive_shell.dart';
import '../../../app/theme/az_theme.dart';
import '../../../core/tts/az_tts_service.dart';
import '../../../data/db/database_providers.dart';
import '../../../data/db/user_db.dart';
import '../../profile/providers/profile_providers.dart';
import '../data/photo_word_storage.dart';
import '../providers/photo_words_providers.dart';

/// 拍照单词详情页（墨蓝编辑风）：
/// 大图（无原图时展示简洁占位说明）、衬线大字单词、音标、释义、发音、
/// 防重复生词本状态标注、墨蓝胶囊「加入生词本」、纯文字「删除记录」。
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
              backgroundColor: AzTheme.dangerRed,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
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
    final isWideScreen =
        MediaQuery.sizeOf(context).width >= AzAdaptiveShell.wideBreakpoint;
    final scheme = Theme.of(context).colorScheme;
    final inkBlue = AzTheme.brandAccent(context);
    final accentGold = AzTheme.accentGold(context);
    final hairline = AzTheme.subtleBorderColor(context);
    final secondaryText = AzTheme.secondaryTextColor(context);
    final weakText = AzTheme.mutedTextColor(context);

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
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => context.go('/photo-words'),
                  style: FilledButton.styleFrom(
                    backgroundColor: inkBlue,
                    foregroundColor: AzTheme.isDark(context)
                        ? AzTheme.darkFrame
                        : Colors.white,
                    shape: const StadiumBorder(),
                  ),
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

        final statusLineParts = <String>[
          if (inNotebook) '已在生词本',
          ?learnedStatus,
        ];

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            isWideScreen ? 64 : 24,
            isWideScreen ? 32 : 20,
            isWideScreen ? 64 : 24,
            32,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 660;
                  final photoWidget = Container(
                    height: isWide ? 360 : 250,
                    decoration: BoxDecoration(
                      color: AzTheme.canvasColor(context),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: hairline),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: photoFile != null && photoFile.existsSync()
                        ? Image.file(photoFile, fit: BoxFit.cover)
                        : Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '跨端备份导入（无本地原图）',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: secondaryText,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '备份文件仅保留单词与拍摄时间，不含照片本体。',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: weakText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                  );

                  final infoWidget = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: rec.word,
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontFamilyFallback:
                                    AzTheme.editorialSerifFallback,
                                fontSize: 44,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.8,
                                height: 1.08,
                                color: scheme.onSurface,
                              ),
                            ),
                            TextSpan(
                              text: '.',
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontFamilyFallback:
                                    AzTheme.editorialSerifFallback,
                                fontSize: 44,
                                fontWeight: FontWeight.w700,
                                height: 1.08,
                                color: accentGold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 16,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (rec.phonetic.isNotEmpty)
                            Text(
                              rec.phonetic,
                              style: TextStyle(
                                fontSize: 16,
                                fontFamilyFallback: AzTheme.ipaFontFallback,
                                color: weakText,
                              ),
                            ),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _speak(rec.word),
                            child: MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Text(
                                  _speaking ? '朗读中…' : '发音 →',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: inkBlue,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      if (statusLineParts.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          statusLineParts.join(' · '),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: inkBlue,
                          ),
                        ),
                      ],

                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        child: Divider(height: 1, color: hairline),
                      ),
                      Text(
                        rec.meaningZh.isNotEmpty ? rec.meaningZh : '暂无释义',
                        style: TextStyle(
                          fontSize: 16.5,
                          height: 1.6,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '记录时间：${_formatDateTime(rec.capturedAt)}',
                        style: TextStyle(
                          fontSize: 13,
                          color: weakText,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 26),

                      // 墨蓝胶囊主操作 + 纯文字删除次操作
                      Wrap(
                        spacing: 20,
                        runSpacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          FilledButton(
                            onPressed: inNotebook || _addingToNotebook
                                ? null
                                : () => _addToNotebook(rec.word),
                            style: FilledButton.styleFrom(
                              backgroundColor: inkBlue,
                              foregroundColor: AzTheme.isDark(context)
                                  ? AzTheme.darkFrame
                                  : Colors.white,
                              shape: const StadiumBorder(),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 13,
                              ),
                            ),
                            child: Text(
                              inNotebook ? '已在生词本' : '加入生词本',
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _confirmAndDelete(rec),
                            child: MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                  horizontal: 2,
                                ),
                                child: Text(
                                  '删除记录',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: AzTheme.dangerRed,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 48, child: photoWidget),
                        const SizedBox(width: 32),
                        Expanded(flex: 52, child: infoWidget),
                      ],
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      photoWidget,
                      const SizedBox(height: 22),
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
