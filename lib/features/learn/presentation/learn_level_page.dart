import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../../../core/study/study_session_timer.dart';
import '../../../core/tts/az_tts_service.dart';
import '../../../data/db/database_providers.dart';
import '../../profile/providers/profile_providers.dart';
import '../data/learning_path_catalog.dart';
import '../models/learn_level.dart';
import '../providers/learn_path_providers.dart';
import 'widgets/learn_question_runner.dart';

enum _LevelTab { lesson, practice, quiz }

/// 单个学习关卡详情页：三步闭环（讲解 → 小练习 → 过关测验）
/// - 音标关卡（第 1–4 关）：每个音标卡片点击即可调用现有 Edge TTS 点读发音
/// - 规则关卡（第 5–10 关）：简洁规则要点 + 例句点击朗读
/// - 测验通过后写入本地 az_user.db 并立即解锁下一关
class LearnLevelPage extends ConsumerStatefulWidget {
  const LearnLevelPage({
    super.key,
    required this.levelId,
    this.initialStep,
  });

  final String levelId;
  final String? initialStep;

  @override
  ConsumerState<LearnLevelPage> createState() => _LearnLevelPageState();
}

class _LearnLevelPageState extends ConsumerState<LearnLevelPage> {
  late _LevelTab _tab;
  String? _speakingKey;
  late final ForegroundStudyTimer _studyTimer;
  late final RecordStudyDurationFn _recordStudyDuration;

  @override
  void initState() {
    super.initState();
    _tab = _parseStep(widget.initialStep);
    _recordStudyDuration = ref.read(recordStudyDurationProvider);
    _studyTimer = ForegroundStudyTimer(
      moduleType: 'learn_level',
      targetId: widget.levelId,
      onSettle: (sec) => _recordStudyDuration(
        moduleType: 'learn_level',
        targetId: widget.levelId,
        durationSec: sec,
      ),
    )..start();
  }

  @override
  void dispose() {
    unawaited(_studyTimer.settle());
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant LearnLevelPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.levelId != widget.levelId ||
        oldWidget.initialStep != widget.initialStep) {
      setState(() {
        _tab = _parseStep(widget.initialStep);
        _speakingKey = null;
      });
    }
  }

  _LevelTab _parseStep(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'practice' => _LevelTab.practice,
      'quiz' => _LevelTab.quiz,
      _ => _LevelTab.lesson,
    };
  }

  Future<void> _speak(String text, {String? key}) async {
    setState(() => _speakingKey = key ?? text);
    try {
      final voice =
          ref.read(userProfileProvider).asData?.value.defaultTtsVoice ??
          'en-US-JennyNeural';
      await ref
          .read(azTtsServiceProvider)
          .speak(
            text: text,
            voice: voice,
            title: text,
            moduleType: 'learn_level',
          );
    } finally {
      if (mounted) {
        setState(() => _speakingKey = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final level = findLearnLevelById(widget.levelId);
    final overview = ref.watch(learnPathOverviewProvider);
    final scheme = Theme.of(context).colorScheme;

    if (level == null || level.isPlaceholder) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '该关卡内容待更新',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () => context.go('/learn'),
              child: const Text('返回学习路径'),
            ),
          ],
        ),
      );
    }

    final node = overview.nodeById(level.id);
    if (node != null && node.status == LearnLevelStatus.locked) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 42,
                color: AzTheme.mutedTextColor(context),
              ),
              const SizedBox(height: 12),
              Text(
                '第 ${level.order} 关尚未解锁',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '请先通过前一关的过关测验。',
                style: TextStyle(
                  fontSize: 14.5,
                  color: AzTheme.mutedTextColor(context),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () => context.go('/learn'),
                child: const Text('返回学习路径'),
              ),
            ],
          ),
        ),
      );
    }

    final nextNode = overview.nextPlayableAfter(level.id);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 18, 28, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 标题行
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '第 ${level.order} 关 · ${level.title}',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    level.stage.title,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: AzTheme.mutedTextColor(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // 三步切换条：讲解 / 小练习 / 过关测验
              _StepSwitcher(
                current: _tab,
                onChanged: (next) => setState(() => _tab = next),
              ),
              const SizedBox(height: 18),

              if (_tab == _LevelTab.lesson)
                _buildLessonBody(context, level)
              else if (_tab == _LevelTab.practice)
                LearnQuestionRunner(
                  questions: level.practiceQuestions,
                  isQuiz: false,
                  passRequiredCount: level.practiceQuestions.length,
                  onSpeak: (text) => _speak(text),
                  onPracticeFinished: () =>
                      setState(() => _tab = _LevelTab.quiz),
                )
              else
                LearnQuestionRunner(
                  questions: level.quizQuestions,
                  isQuiz: true,
                  passRequiredCount: level.passRequiredCount,
                  onSpeak: (text) => _speak(text),
                  nextLevelTitle: nextNode?.level.title,
                  onQuizPassed: (correct, total) async {
                    await ref.read(completeLearnLevelProvider)(
                      level: level,
                      correctCount: correct,
                      totalCount: total,
                    );
                  },
                  onGoNextLevel: nextNode == null
                      ? null
                      : () => context.go('/learn/level/${nextNode.level.id}'),
                  onBackToPath: () => context.go('/learn'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLessonBody(BuildContext context, LearnLevel level) {
    final accent = AzTheme.brandAccent(context);
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 简洁导语
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AzTheme.cardSurfaceColor(context),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AzTheme.subtleBorderColor(context)),
          ),
          child: Text(
            level.intro,
            style: TextStyle(
              fontSize: 15.5,
              height: 1.65,
              color: scheme.onSurface,
            ),
          ),
        ),
        const SizedBox(height: 16),

        if (level.hasPhonetics)
          _buildPhoneticsGrid(context, level.phonetics)
        else
          _buildRulePointsList(context, level.rulePoints),

        const SizedBox(height: 22),
        SizedBox(
          height: 50,
          child: FilledButton(
            onPressed: () => setState(() => _tab = _LevelTab.practice),
            style: FilledButton.styleFrom(
              backgroundColor: accent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              '进入小练习',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AzTheme.isDark(context)
                    ? const Color(0xFF042F2E)
                    : Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneticsGrid(
    BuildContext context,
    List<LearnPhoneticCard> cards,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 600 ? 3 : 2;
        final spacing = 12.0;
        final itemWidth = (constraints.maxWidth - spacing * (cols - 1)) / cols;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards.map((card) {
            final isPlaying = _speakingKey == card.symbol;
            return SizedBox(
              width: itemWidth,
              child: _PhoneticTapCard(
                card: card,
                isPlaying: isPlaying,
                onTap: () => _speak(card.ttsText, key: card.symbol),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildRulePointsList(
    BuildContext context,
    List<LearnRulePoint> points,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);

    return Column(
      children: [
        for (var i = 0; i < points.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AzTheme.cardSurfaceColor(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AzTheme.subtleBorderColor(context)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  points[i].heading,
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  points[i].body,
                  style: TextStyle(
                    fontSize: 14.5,
                    height: 1.6,
                    color: AzTheme.secondaryTextColor(context),
                  ),
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () => _speak(points[i].exampleEn),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: AzTheme.elevatedSurfaceColor(context),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                points[i].exampleEn,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: scheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                points[i].exampleZh,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AzTheme.mutedTextColor(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.volume_up_rounded,
                          size: 19,
                          color: accent,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _StepSwitcher extends StatelessWidget {
  const _StepSwitcher({required this.current, required this.onChanged});

  final _LevelTab current;
  final ValueChanged<_LevelTab> onChanged;

  @override
  Widget build(BuildContext context) {
    final accent = AzTheme.brandAccent(context);
    const items = [
      (_LevelTab.lesson, '1. 讲解'),
      (_LevelTab.practice, '2. 小练习'),
      (_LevelTab.quiz, '3. 过关测验'),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AzTheme.cardSurfaceColor(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AzTheme.subtleBorderColor(context)),
      ),
      child: Row(
        children: items.map((item) {
          final selected = item.$1 == current;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(item.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? AzTheme.brandSoft(context) : null,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  item.$2,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? accent
                        : AzTheme.secondaryTextColor(context),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _PhoneticTapCard extends StatefulWidget {
  const _PhoneticTapCard({
    required this.card,
    required this.isPlaying,
    required this.onTap,
  });

  final LearnPhoneticCard card;
  final bool isPlaying;
  final VoidCallback onTap;

  @override
  State<_PhoneticTapCard> createState() => _PhoneticTapCardState();
}

class _PhoneticTapCardState extends State<_PhoneticTapCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final accent = AzTheme.brandAccent(context);
    final scheme = Theme.of(context).colorScheme;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: widget.isPlaying
                ? AzTheme.brandSoft(context)
                : (_hovered
                      ? AzTheme.elevatedSurfaceColor(context)
                      : AzTheme.cardSurfaceColor(context)),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: widget.isPlaying
                  ? accent
                  : AzTheme.subtleBorderColor(context),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    widget.card.symbol,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: accent,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    widget.isPlaying
                        ? Icons.graphic_eq_rounded
                        : Icons.volume_up_rounded,
                    size: 18,
                    color: accent,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${widget.card.exampleWord} · ${widget.card.exampleZh}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.card.tip,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.4,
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
