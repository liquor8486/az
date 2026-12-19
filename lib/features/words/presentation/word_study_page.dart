import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../../../core/srs/fsrs.dart';
import '../../../core/study/study_session_timer.dart';
import '../../../core/tts/az_tts_service.dart';
import '../../../data/db/content_db.dart';
import '../../../data/db/database_providers.dart';
import '../../profile/providers/profile_providers.dart';
import '../providers/word_study_providers.dart';

/// 单词卡学习页（一屏一词）：
/// 大字单词、音标、Edge TTS 发音、词性、释义、例句占位（「例句待补充」）、
/// 一键生词本收藏、FSRS 三个评价按钮（忘了 / 模糊 / 记得）与快捷键。
class WordStudyPage extends ConsumerStatefulWidget {
  const WordStudyPage({
    super.key,
    this.mode = 'mixed',
    this.startWord,
  });

  final String mode;
  final String? startWord;

  @override
  ConsumerState<WordStudyPage> createState() => _WordStudyPageState();
}

class _WordStudyPageState extends ConsumerState<WordStudyPage> {
  final FsrsScheduler _scheduler = const FsrsScheduler();
  final FocusNode _focusNode = FocusNode();
  late final ForegroundStudyTimer _studyTimer;
  late final RecordStudyDurationFn _recordStudyDuration;

  List<String>? _sessionWordKeys;
  int _currentIndex = 0;
  int _completedInSession = 0;
  bool _submitting = false;
  bool _speaking = false;
  String? _lastFeedback;

  @override
  void initState() {
    super.initState();
    _recordStudyDuration = ref.read(recordStudyDurationProvider);
    _studyTimer = ForegroundStudyTimer(
      moduleType: 'vocabulary',
      targetId: 'word_study_${widget.mode}',
      onSettle: (sec) => _recordStudyDuration(
        moduleType: 'vocabulary',
        targetId: 'word_study_${widget.mode}',
        durationSec: sec,
      ),
    )..start();
  }

  @override
  void dispose() {
    unawaited(_studyTimer.settle());
    _focusNode.dispose();
    super.dispose();
  }

  void _ensureSessionInitialized(WordStudyOverview overview) {
    if (_sessionWordKeys != null) return;
    final queue = buildStudyQueue(
      overview,
      mode: widget.mode,
      startWord: widget.startWord,
    );
    _sessionWordKeys = queue
        .map((e) => e.word.word.toLowerCase())
        .toList(growable: false);
    _currentIndex = 0;
  }

  String _modeLabel() {
    return switch (widget.mode) {
      'new' => '今日新词',
      'review' => '待复习',
      'notebook' => '生词本复习',
      _ => '单词学习',
    };
  }

  Future<void> _speakWord(Word word) async {
    if (_speaking) return;
    setState(() => _speaking = true);
    try {
      final voice =
          ref.read(userProfileProvider).asData?.value.defaultTtsVoice ??
          'en-US-JennyNeural';
      await ref
          .read(azTtsServiceProvider)
          .speak(
            text: word.word,
            voice: voice,
            title: '${word.word} ${word.phonetic}',
            moduleType: 'vocabulary',
          );
    } finally {
      if (mounted) {
        setState(() => _speaking = false);
      }
    }
  }

  Future<void> _toggleFavorite(WordWithProgress item) async {
    final nextFav = !item.isFavorite;
    await ref
        .read(userDbProvider)
        .upsertWordProgress(wordKey: item.word.word, isFavorite: nextFav);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(nextFav ? '已加入生词本' : '已移出生词本'),
        duration: const Duration(milliseconds: 1400),
      ),
    );
  }

  Future<void> _rateCurrent(WordWithProgress item, FsrsRating rating) async {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      final result = await ref
          .read(userDbProvider)
          .recordWordFsrsReview(
            wordKey: item.word.word,
            rating: rating,
            scheduler: _scheduler,
          );
      if (!mounted) return;
      final ratingText = switch (rating) {
        FsrsRating.again => '忘了',
        FsrsRating.hard => '模糊',
        FsrsRating.good => '记得',
        FsrsRating.easy => '简单',
      };
      setState(() {
        _completedInSession++;
        _currentIndex++;
        _lastFeedback =
            '${item.word.word} · $ratingText · 下次复习 ${result.intervalLabel}';
      });
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final overviewAsync = ref.watch(wordStudyOverviewProvider);

    return overviewAsync.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (e, _) => Center(child: Text('加载单词卡失败：$e')),
      data: (overview) {
        _ensureSessionInitialized(overview);
        final keys = _sessionWordKeys ?? const <String>[];

        if (keys.isEmpty || _currentIndex >= keys.length) {
          return _buildCompletedOrEmptyState(context, keys.isEmpty);
        }

        final currentKey = keys[_currentIndex];
        final currentItem = overview.allWordsByKey[currentKey];
        if (currentItem == null) {
          return _buildCompletedOrEmptyState(context, true);
        }

        final nowUtc = DateTime.now().toUtc();
        final previews = _scheduler.preview(
          currentItem.toFsrsCard(nowUtc),
          nowUtc,
        );

        return CallbackShortcuts(
          bindings: <ShortcutActivator, VoidCallback>{
            const SingleActivator(LogicalKeyboardKey.digit1): () =>
                _rateCurrent(currentItem, FsrsRating.again),
            const SingleActivator(LogicalKeyboardKey.digit2): () =>
                _rateCurrent(currentItem, FsrsRating.hard),
            const SingleActivator(LogicalKeyboardKey.digit3): () =>
                _rateCurrent(currentItem, FsrsRating.good),
            const SingleActivator(LogicalKeyboardKey.space): () =>
                _speakWord(currentItem.word),
            const SingleActivator(LogicalKeyboardKey.keyS): () =>
                _toggleFavorite(currentItem),
          },
          child: Focus(
            focusNode: _focusNode,
            autofocus: true,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(28, 16, 28, 20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 顶部进度与一键生词本操作栏
                      Row(
                        children: [
                          Text(
                            '${_modeLabel()}  ${_currentIndex + 1} / ${keys.length}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AzTheme.secondaryTextColor(context),
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const Spacer(),
                          _NotebookToggleButton(
                            isFavorite: currentItem.isFavorite,
                            onTap: () => _toggleFavorite(currentItem),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // 核心单词卡（一屏一词）
                      _WordCardBody(
                        item: currentItem,
                        speaking: _speaking,
                        onSpeak: () => _speakWord(currentItem.word),
                      ),
                      const SizedBox(height: 18),

                      // 三个 FSRS 评价按钮（忘了 / 模糊 / 记得）
                      Row(
                        children: [
                          Expanded(
                            child: _RatingButton(
                              label: '忘了',
                              interval:
                                  previews[FsrsRating.again]!.intervalLabel,
                              tone: _RatingTone.again,
                              disabled: _submitting,
                              onTap: () =>
                                  _rateCurrent(currentItem, FsrsRating.again),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _RatingButton(
                              label: '模糊',
                              interval:
                                  previews[FsrsRating.hard]!.intervalLabel,
                              tone: _RatingTone.hard,
                              disabled: _submitting,
                              onTap: () =>
                                  _rateCurrent(currentItem, FsrsRating.hard),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _RatingButton(
                              label: '记得',
                              interval:
                                  previews[FsrsRating.good]!.intervalLabel,
                              tone: _RatingTone.good,
                              disabled: _submitting,
                              onTap: () =>
                                  _rateCurrent(currentItem, FsrsRating.good),
                            ),
                          ),
                        ],
                      ),
                      if (_lastFeedback != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          _lastFeedback!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AzTheme.mutedTextColor(context),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCompletedOrEmptyState(BuildContext context, bool wasEmpty) {
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);

    final title = wasEmpty
        ? (widget.mode == 'review'
              ? '暂无待复习单词'
              : widget.mode == 'notebook'
              ? '生词本还没有单词'
              : '今日目标已完成')
        : '本轮学习完成';
    final description = wasEmpty
        ? '可以先去学习今日新词，或前往其他模块继续练习。'
        : '本次共完成 $_completedInSession 个单词，FSRS 复习排期已保存至本地。';

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                wasEmpty
                    ? Icons.check_circle_outline_rounded
                    : Icons.verified_outlined,
                size: 48,
                color: accent,
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                description,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.6,
                  color: AzTheme.secondaryTextColor(context),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: () => context.go('/today'),
                    child: const Text('返回今日'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: () => context.go('/words'),
                    child: const Text('返回单词页'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WordCardBody extends StatelessWidget {
  const _WordCardBody({
    required this.item,
    required this.speaking,
    required this.onSpeak,
  });

  final WordWithProgress item;
  final bool speaking;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    final word = item.word;
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);
    final hasExample = word.exampleEn.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
      decoration: BoxDecoration(
        color: AzTheme.cardSurfaceColor(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AzTheme.subtleBorderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 单词大字 + 四六级标记
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  word.word,
                  style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                    height: 1.15,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              if (word.examTags.isNotEmpty)
                Text(
                  word.examTags,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AzTheme.mutedTextColor(context),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),

          // 音标 + Edge TTS 发音按钮
          Row(
            children: [
              Text(
                word.phonetic.isNotEmpty ? word.phonetic : word.phoneticUs,
                style: TextStyle(
                  fontSize: 18,
                  color: AzTheme.secondaryTextColor(context),
                ),
              ),
              const SizedBox(width: 14),
              InkWell(
                onTap: onSpeak,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AzTheme.brandSoft(context),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        speaking
                            ? Icons.graphic_eq_rounded
                            : Icons.volume_up_rounded,
                        size: 18,
                        color: accent,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        speaking ? '朗读中' : '发音',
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

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Divider(
              height: 1,
              color: AzTheme.subtleBorderColor(context),
            ),
          ),

          // 词性与中文释义
          if (word.partOfSpeech.isNotEmpty) ...[
            Text(
              word.partOfSpeech,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
            const SizedBox(height: 8),
          ],
          Text(
            word.cnDefinition,
            style: TextStyle(
              fontSize: 18.5,
              height: 1.65,
              fontWeight: FontWeight.w500,
              color: scheme.onSurface,
            ),
          ),

          const SizedBox(height: 22),

          // 例句区（无例句时按要求显示「例句待补充」，绝不 AI 现场编造）
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AzTheme.elevatedSurfaceColor(context),
              borderRadius: BorderRadius.circular(12),
            ),
            child: hasExample
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        word.exampleEn,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          color: scheme.onSurface,
                        ),
                      ),
                      if (word.exampleZh.trim().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          word.exampleZh,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: AzTheme.secondaryTextColor(context),
                          ),
                        ),
                      ],
                    ],
                  )
                : Text(
                    '例句待补充',
                    style: TextStyle(
                      fontSize: 14,
                      color: AzTheme.mutedTextColor(context),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _NotebookToggleButton extends StatelessWidget {
  const _NotebookToggleButton({required this.isFavorite, required this.onTap});

  final bool isFavorite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = AzTheme.brandAccent(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isFavorite
              ? AzTheme.brandSoft(context)
              : AzTheme.cardSurfaceColor(context),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isFavorite
                ? accent.withValues(alpha: 0.45)
                : AzTheme.subtleBorderColor(context),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isFavorite
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              size: 18,
              color: isFavorite ? accent : AzTheme.secondaryTextColor(context),
            ),
            const SizedBox(width: 6),
            Text(
              isFavorite ? '移出生词本' : '加入生词本',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: isFavorite ? accent : AzTheme.secondaryTextColor(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _RatingTone { again, hard, good }

class _RatingButton extends StatefulWidget {
  const _RatingButton({
    required this.label,
    required this.interval,
    required this.tone,
    required this.disabled,
    required this.onTap,
  });

  final String label;
  final String interval;
  final _RatingTone tone;
  final bool disabled;
  final VoidCallback onTap;

  @override
  State<_RatingButton> createState() => _RatingButtonState();
}

class _RatingButtonState extends State<_RatingButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = AzTheme.isDark(context);
    final accent = AzTheme.brandAccent(context);

    final (Color bg, Color fg, Color border) = switch (widget.tone) {
      _RatingTone.again => (
        isDark ? const Color(0xFF2B1B1D) : const Color(0xFFFEF2F2),
        isDark ? const Color(0xFFFCA5A5) : const Color(0xFFB91C1C),
        isDark ? const Color(0xFF5C262B) : const Color(0xFFFECACA),
      ),
      _RatingTone.hard => (
        isDark ? const Color(0xFF2B2418) : const Color(0xFFFFFBEB),
        isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309),
        isDark ? const Color(0xFF5A451E) : const Color(0xFFFDE68A),
      ),
      _RatingTone.good => (
        accent,
        isDark ? const Color(0xFF042F2E) : Colors.white,
        accent,
      ),
    };

    return MouseRegion(
      cursor: widget.disabled
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.disabled ? null : widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: _hovered ? bg.withValues(alpha: 0.88) : bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                widget.interval,
                style: TextStyle(
                  fontSize: 12.5,
                  color: fg.withValues(alpha: 0.82),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
