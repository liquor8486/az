import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../app/theme/az_theme.dart';
import '../../../core/ai/photo_word_vision_service.dart';
import '../../../core/tts/az_tts_service.dart';
import '../../../data/db/content_db.dart';
import '../../../data/db/database_providers.dart';
import '../../profile/providers/profile_providers.dart';
import '../data/photo_word_storage.dart';
import '../providers/photo_words_providers.dart';

/// 拍照识词识别结果页：
/// - 识别中显示清晰加载状态；失败给出人话错误提示，绝不白屏
/// - 识别成功后优先查本地核心 2000 词库补全音标与释义，查不到则回退 AI 释义
/// - 支持点读发音、切换备选词、手动改单词，点「保存」存入合集，点「取消」不存
class PhotoWordResultPage extends ConsumerStatefulWidget {
  const PhotoWordResultPage({super.key, required this.imagePath});

  final String imagePath;

  @override
  ConsumerState<PhotoWordResultPage> createState() =>
      _PhotoWordResultPageState();
}

class _PhotoWordResultPageState extends ConsumerState<PhotoWordResultPage> {
  static const _uuid = Uuid();

  bool _loading = true;
  bool _saving = false;
  bool _speaking = false;
  PhotoRecognitionException? _error;
  PhotoRecognitionResult? _recognition;

  String _selectedWord = '';
  String _aiMeaningZh = '';
  Word? _localLexiconMatch;

  @override
  void initState() {
    super.initState();
    _runRecognition();
  }

  @override
  void didUpdateWidget(covariant PhotoWordResultPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imagePath != widget.imagePath) {
      _runRecognition();
    }
  }

  Future<void> _runRecognition() async {
    setState(() {
      _loading = true;
      _error = null;
      _recognition = null;
      _selectedWord = '';
      _aiMeaningZh = '';
      _localLexiconMatch = null;
    });

    try {
      await ref.read(coreLexiconLoaderProvider).ensureLoaded();
      final result = await ref
          .read(photoWordVisionServiceProvider)
          .recognizeImageFile(widget.imagePath);
      if (!mounted) return;
      _recognition = result;
      await _applyWordSelection(result.primary.word, result.primary.meaningZh);
    } on PhotoRecognitionException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = PhotoRecognitionException(
          kind: PhotoRecognitionErrorKind.unknown,
          userMessage: '识别过程出现异常，请重试。',
          technicalDetail: e.toString(),
        );
        _loading = false;
      });
    }
  }

  Future<void> _applyWordSelection(String word, String fallbackMeaning) async {
    final clean = word.trim().toLowerCase();
    final matched = clean.isEmpty
        ? null
        : await ref.read(contentDbProvider).findWordByText(clean);
    if (!mounted) return;
    setState(() {
      _selectedWord = clean;
      _aiMeaningZh = fallbackMeaning.trim();
      _localLexiconMatch = matched;
      _loading = false;
    });
  }

  String get _effectivePhonetic {
    final local = _localLexiconMatch;
    if (local != null) {
      if (local.phonetic.trim().isNotEmpty) return local.phonetic.trim();
      if (local.phoneticUs.trim().isNotEmpty) return local.phoneticUs.trim();
    }
    return '';
  }

  String get _effectiveMeaningZh {
    final local = _localLexiconMatch;
    if (local != null && local.cnDefinition.trim().isNotEmpty) {
      return local.cnDefinition.trim();
    }
    return _aiMeaningZh.isNotEmpty ? _aiMeaningZh : '暂无释义';
  }

  Future<void> _speakSelectedWord() async {
    if (_speaking || _selectedWord.isEmpty) return;
    setState(() => _speaking = true);
    try {
      final voice =
          ref.read(userProfileProvider).asData?.value.defaultTtsVoice ??
          'en-US-JennyNeural';
      await ref
          .read(azTtsServiceProvider)
          .speak(
            text: _selectedWord,
            voice: voice,
            title: _selectedWord,
            moduleType: 'photo_words',
          );
    } finally {
      if (mounted) setState(() => _speaking = false);
    }
  }

  Future<void> _showManualEditDialog() async {
    final wordCtrl = TextEditingController(text: _selectedWord);
    final meaningCtrl = TextEditingController(text: _aiMeaningZh);

    final updated = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          '手动修改单词',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: wordCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: '英文单词',
                  hintText: '如 apple、cup、laptop',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: meaningCtrl,
                decoration: const InputDecoration(
                  labelText: '中文意思（若本地词库无此词时使用）',
                  hintText: '如 苹果',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('确定'),
          ),
        ],
      ),
    );

    if (updated == true) {
      final nextWord = wordCtrl.text.trim();
      if (nextWord.isNotEmpty) {
        await _applyWordSelection(nextWord, meaningCtrl.text.trim());
      }
    }
    wordCtrl.dispose();
    meaningCtrl.dispose();
  }

  Future<void> _saveToCollection() async {
    if (_saving || _selectedWord.isEmpty) return;
    setState(() => _saving = true);
    try {
      final syncId = _uuid.v4();
      final storage = ref.read(photoWordStorageProvider);
      final savedFileName = await storage.savePhotoFile(
        sourcePath: widget.imagePath,
        syncId: syncId,
      );
      await ref
          .read(userDbProvider)
          .savePhotoWord(
            syncId: syncId,
            word: _selectedWord,
            phonetic: _effectivePhonetic,
            meaningZh: _effectiveMeaningZh,
            localPhotoFileName: savedFileName,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已将「$_selectedWord」保存到拍照单词合集')),
      );
      context.go('/photo-words');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('保存失败：$e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);
    final photoFile = File(widget.imagePath);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 18, 28, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 660;
              final photoCard = Container(
                height: isWide ? 340 : 230,
                decoration: BoxDecoration(
                  color: AzTheme.cardSurfaceColor(context),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AzTheme.subtleBorderColor(context)),
                ),
                clipBehavior: Clip.antiAlias,
                child: photoFile.existsSync()
                    ? Image.file(photoFile, fit: BoxFit.cover)
                    : Center(
                        child: Text(
                          '图片预览不可用',
                          style: TextStyle(
                            color: AzTheme.mutedTextColor(context),
                          ),
                        ),
                      ),
              );

              final detailCard = _loading
                  ? _buildLoadingCard(context, accent)
                  : _error != null
                  ? _buildErrorCard(context, _error!, scheme, accent)
                  : _buildResultCard(context, scheme, accent);

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 46, child: photoCard),
                    const SizedBox(width: 20),
                    Expanded(flex: 54, child: detailCard),
                  ],
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  photoCard,
                  const SizedBox(height: 16),
                  detailCard,
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingCard(BuildContext context, Color accent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 54),
      decoration: BoxDecoration(
        color: AzTheme.cardSurfaceColor(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AzTheme.subtleBorderColor(context)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(strokeWidth: 2.5, color: accent),
          const SizedBox(height: 18),
          Text(
            '正在识别图片中的主要物体…',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '识别完成后会自动匹配本地核心 2000 词库音标与释义',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AzTheme.mutedTextColor(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(
    BuildContext context,
    PhotoRecognitionException error,
    ColorScheme scheme,
    Color accent,
  ) {
    final needSettings =
        error.kind == PhotoRecognitionErrorKind.missingKey ||
        error.kind == PhotoRecognitionErrorKind.invalidKey ||
        error.kind == PhotoRecognitionErrorKind.unsupportedModel;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AzTheme.cardSurfaceColor(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AzTheme.subtleBorderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 24,
                color: Color(0xFFB91C1C),
              ),
              const SizedBox(width: 10),
              Text(
                '识别未成功',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            error.userMessage,
            style: TextStyle(
              fontSize: 14.5,
              height: 1.6,
              color: AzTheme.secondaryTextColor(context),
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton(
                onPressed: _runRecognition,
                style: FilledButton.styleFrom(backgroundColor: accent),
                child: const Text('重试识别'),
              ),
              if (needSettings)
                OutlinedButton(
                  onPressed: () => context.go('/settings?section=ai'),
                  child: const Text('去设置检查 AI'),
                ),
              OutlinedButton(
                onPressed: () => startPhotoWordFlow(context, ref),
                child: const Text('重选图片'),
              ),
              TextButton(
                onPressed: () => context.go('/today'),
                child: const Text('取消'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(
    BuildContext context,
    ColorScheme scheme,
    Color accent,
  ) {
    final options = _recognition?.allOptions ?? const <PhotoWordCandidate>[];
    final fromLocal = _localLexiconMatch != null;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AzTheme.cardSurfaceColor(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AzTheme.subtleBorderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 单词大字 + 手动修改入口
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  _selectedWord,
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: _showManualEditDialog,
                icon: const Icon(Icons.edit_outlined, size: 17),
                label: const Text('修改单词'),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // 音标 + TTS 发音按钮
          Row(
            children: [
              if (_effectivePhonetic.isNotEmpty) ...[
                Text(
                  _effectivePhonetic,
                  style: TextStyle(
                    fontSize: 16.5,
                    color: AzTheme.secondaryTextColor(context),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              InkWell(
                onTap: _speakSelectedWord,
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
                        size: 17,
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
              const Spacer(),
              Text(
                fromLocal ? '本地核心词库' : 'AI 释义',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AzTheme.mutedTextColor(context),
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Divider(
              height: 1,
              color: AzTheme.subtleBorderColor(context),
            ),
          ),

          // 中文释义
          Text(
            _effectiveMeaningZh,
            style: TextStyle(
              fontSize: 16.5,
              height: 1.55,
              color: scheme.onSurface,
            ),
          ),

          // 备选词切换
          if (options.length > 1) ...[
            const SizedBox(height: 18),
            Text(
              '备选词（点击切换）',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AzTheme.mutedTextColor(context),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: options.map((opt) {
                final selected = opt.word == _selectedWord;
                return InkWell(
                  onTap: () => _applyWordSelection(opt.word, opt.meaningZh),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? AzTheme.brandSoft(context)
                          : AzTheme.elevatedSurfaceColor(context),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected
                            ? accent
                            : AzTheme.subtleBorderColor(context),
                      ),
                    ),
                    child: Text(
                      opt.meaningZh.isNotEmpty
                          ? '${opt.word} · ${opt.meaningZh}'
                          : opt.word,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected ? accent : scheme.onSurface,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],

          const SizedBox(height: 22),

          // 底部「取消」与「保存」
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: OutlinedButton(
                    onPressed: _saving ? null : () => context.go('/today'),
                    child: const Text('取消'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 46,
                  child: FilledButton(
                    onPressed: _saving ? null : _saveToCollection,
                    style: FilledButton.styleFrom(backgroundColor: accent),
                    child: Text(
                      _saving ? '保存中…' : '保存到合集',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: AzTheme.isDark(context)
                            ? const Color(0xFF042F2E)
                            : Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
