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
                  TextButton(
                    onPressed: () => context.go('/today'),
                    child: const Text('返回今日 →'),
                  ),
                  const SizedBox(width: 16),
                  FilledButton(
                    onPressed: () => context.go('/words'),
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: AzTheme.isDark(context)
                          ? AzTheme.darkFrame
                          : Colors.white,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 12,
                      ),
                    ),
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
    final inkBlue = AzTheme.brandAccent(context);
    final accentGold = AzTheme.accentGold(context);
    final hairline = AzTheme.subtleBorderColor(context);
    final secondaryText = AzTheme.secondaryTextColor(context);
    final weakText = AzTheme.mutedTextColor(context);
    final hasExample = word.exampleEn.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 24),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: hairline, width: 1),
          bottom: BorderSide(color: hairline, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (word.examTags.isNotEmpty) ...[
            Text(
              word.examTags.toUpperCase(),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
                color: accentGold,
              ),
            ),
            const SizedBox(height: 10),
          ],

          // 衬线大字单词（带金色句点）
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: word.word,
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontFamilyFallback: AzTheme.editorialSerifFallback,
                    fontSize: 52,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1.0,
                    height: 1.08,
                    color: scheme.onSurface,
                  ),
                ),
                TextSpan(
                  text: '.',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontFamilyFallback: AzTheme.editorialSerifFallback,
                    fontSize: 52,
                    fontWeight: FontWeight.w700,
                    height: 1.08,
                    color: accentGold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 音标 + 纯文字发音按钮
          Wrap(
            spacing: 18,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                word.phonetic.isNotEmpty ? word.phonetic : word.phoneticUs,
                style: TextStyle(
                  fontSize: 17,
                  fontFamilyFallback: AzTheme.ipaFontFallback,
                  color: weakText,
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onSpeak,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      speaking ? '朗读中…' : '发音 →',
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

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 22),
            child: Divider(height: 1, color: hairline),
          ),

          // 词性与中文释义
          if (word.partOfSpeech.isNotEmpty) ...[
            Text(
              word.partOfSpeech,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: inkBlue,
              ),
            ),
            const SizedBox(height: 8),
          ],
          Text(
            word.cnDefinition,
            style: TextStyle(
              fontSize: 18,
              height: 1.65,
              fontWeight: FontWeight.w400,
              color: scheme.onSurface,
            ),
          ),

          const SizedBox(height: 22),

          // 例句区（细线左竖边，无彩色填充框）
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(left: 14, top: 4, bottom: 4),
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: hairline, width: 2)),
            ),
            child: hasExample
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        word.exampleEn,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.55,
                          color: scheme.onSurface,
                        ),
                      ),
                      if (word.exampleZh.trim().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          word.exampleZh,
                          style: TextStyle(fontSize: 13.5, color: secondaryText),
                        ),
                      ],
                    ],
                  )
                : Text(
                    '例句待补充',
                    style: TextStyle(fontSize: 13.5, color: weakText),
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
    final inkBlue = AzTheme.brandAccent(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Text(
            isFavorite ? '移出生词本' : '加入生词本 →',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: isFavorite ? inkBlue : AzTheme.secondaryTextColor(context),
            ),
          ),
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
    final inkBlue = AzTheme.brandAccent(context);
    final scheme = Theme.of(context).colorScheme;
    final hairline = AzTheme.subtleBorderColor(context);

    final isPrimary = widget.tone == _RatingTone.good;
    final bg = isPrimary
        ? (_hovered ? inkBlue.withValues(alpha: 0.90) : inkBlue)
        : Colors.transparent;
    final fg = isPrimary
        ? (isDark ? AzTheme.darkFrame : Colors.white)
        : (_hovered ? inkBlue : scheme.onSurface);
    final subFg = isPrimary
        ? fg.withValues(alpha: 0.82)
        : AzTheme.mutedTextColor(context);
    final border = isPrimary
        ? inkBlue
        : (_hovered ? inkBlue.withValues(alpha: 0.45) : hairline);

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
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.interval,
                style: TextStyle(fontSize: 12, color: subFg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
