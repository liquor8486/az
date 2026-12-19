import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/az_theme.dart';
import '../../models/learn_level.dart';

/// 通用题目作答组件（支持「小练习」即时判题模式与「过关测验」统一交卷模式）
/// 支持选择题与填空题，简洁大字号，不堆术语。
class LearnQuestionRunner extends StatefulWidget {
  const LearnQuestionRunner({
    super.key,
    required this.questions,
    required this.isQuiz,
    required this.passRequiredCount,
    required this.onSpeak,
    this.onPracticeFinished,
    this.onQuizPassed,
    this.nextLevelTitle,
    this.onGoNextLevel,
    this.onBackToPath,
  });

  final List<LearnQuestion> questions;
  final bool isQuiz;
  final int passRequiredCount;
  final ValueChanged<String> onSpeak;
  final VoidCallback? onPracticeFinished;
  final Future<void> Function(int correctCount, int totalCount)? onQuizPassed;
  final String? nextLevelTitle;
  final VoidCallback? onGoNextLevel;
  final VoidCallback? onBackToPath;

  @override
  State<LearnQuestionRunner> createState() => _LearnQuestionRunnerState();
}

class _LearnQuestionRunnerState extends State<LearnQuestionRunner> {
  final Map<String, String> _answers = <String, String>{};
  final Map<String, TextEditingController> _controllers =
      <String, TextEditingController>{};
  final Set<String> _checkedPracticeIds = <String>{};

  bool _quizSubmitted = false;
  bool _quizPassed = false;
  int _quizCorrectCount = 0;

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  @override
  void didUpdateWidget(covariant LearnQuestionRunner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.questions != widget.questions ||
        oldWidget.isQuiz != widget.isQuiz) {
      _disposeControllers();
      _answers.clear();
      _checkedPracticeIds.clear();
      _quizSubmitted = false;
      _quizPassed = false;
      _quizCorrectCount = 0;
      _initControllers();
    }
  }

  void _initControllers() {
    for (final q in widget.questions) {
      if (q.type == LearnQuestionType.fillBlank) {
        _controllers[q.id] = TextEditingController();
      }
    }
  }

  void _disposeControllers() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    _controllers.clear();
  }

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  void _selectChoice(LearnQuestion q, String option) {
    if (widget.isQuiz && _quizSubmitted) return;
    setState(() {
      _answers[q.id] = option;
      if (!widget.isQuiz) {
        _checkedPracticeIds.add(q.id);
      }
    });
  }

  void _checkFillBlankPractice(LearnQuestion q) {
    final text = _controllers[q.id]?.text ?? '';
    setState(() {
      _answers[q.id] = text;
      _checkedPracticeIds.add(q.id);
    });
  }

  Future<void> _submitQuiz() async {
    var correct = 0;
    for (final q in widget.questions) {
      final ans = q.type == LearnQuestionType.fillBlank
          ? (_controllers[q.id]?.text ?? '')
          : (_answers[q.id] ?? '');
      _answers[q.id] = ans;
      if (q.isCorrectAnswer(ans)) {
        correct++;
      }
    }
    final passed = correct >= widget.passRequiredCount;
    setState(() {
      _quizSubmitted = true;
      _quizPassed = passed;
      _quizCorrectCount = correct;
    });

    if (passed && widget.onQuizPassed != null) {
      await widget.onQuizPassed!(correct, widget.questions.length);
    }
  }

  void _resetQuiz() {
    setState(() {
      _answers.clear();
      for (final c in _controllers.values) {
        c.clear();
      }
      _quizSubmitted = false;
      _quizPassed = false;
      _quizCorrectCount = 0;
    });
  }

  bool get _allAnswered {
    for (final q in widget.questions) {
      final val = q.type == LearnQuestionType.fillBlank
          ? (_controllers[q.id]?.text ?? '')
          : (_answers[q.id] ?? '');
      if (val.trim().isEmpty) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.isQuiz && _quizSubmitted) ...[
          _buildQuizResultBanner(context),
          const SizedBox(height: 16),
        ],
        for (var i = 0; i < widget.questions.length; i++) ...[
          if (i > 0) const SizedBox(height: 14),
          _buildQuestionCard(context, i + 1, widget.questions[i]),
        ],
        const SizedBox(height: 20),
        if (!widget.isQuiz)
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              onPressed: widget.onPracticeFinished,
              style: FilledButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: AzTheme.isDark(context)
                    ? AzTheme.darkFrame
                    : Colors.white,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 26,
                  vertical: 14,
                ),
              ),
              child: const Text(
                '进入过关测验',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          )
        else if (!_quizSubmitted)
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              onPressed: _allAnswered ? _submitQuiz : null,
              style: FilledButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: AzTheme.isDark(context)
                    ? AzTheme.darkFrame
                    : Colors.white,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
              ),
              child: Text(
                '提交过关测验（答对 ${widget.passRequiredCount}/${widget.questions.length} 题即过关）',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: _allAnswered
                      ? (AzTheme.isDark(context)
                            ? AzTheme.darkFrame
                            : Colors.white)
                      : scheme.onSurface.withValues(alpha: 0.45),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildQuizResultBanner(BuildContext context) {
    final isDark = AzTheme.isDark(context);
    final accent = AzTheme.brandAccent(context);
    final bg = _quizPassed
        ? AzTheme.brandSoft(context)
        : (isDark ? const Color(0xFF2B1B1D) : const Color(0xFFFEF2F2));
    final fg = _quizPassed
        ? accent
        : (isDark ? const Color(0xFFFCA5A5) : const Color(0xFFB91C1C));

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: fg.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _quizPassed
                    ? Icons.check_circle_rounded
                    : Icons.info_outline_rounded,
                size: 22,
                color: fg,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _quizPassed
                      ? '恭喜过关！答对 $_quizCorrectCount / ${widget.questions.length} 题'
                      : '本次答对 $_quizCorrectCount / ${widget.questions.length} 题，差一点就能过关',
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _quizPassed
                ? (widget.nextLevelTitle != null
                      ? '下一关「${widget.nextLevelTitle}」已解锁，进度已保存至本地。'
                      : '本阶段关卡已全部通关，进度已保存至本地。')
                : '查看下方解析后再试一次，答对 ${widget.passRequiredCount} 题即可解锁下一关。',
            style: TextStyle(
              fontSize: 13.5,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              if (_quizPassed && widget.onGoNextLevel != null)
                FilledButton(
                  onPressed: widget.onGoNextLevel,
                  child: const Text('前往下一关'),
                ),
              if (_quizPassed && widget.onBackToPath != null)
                OutlinedButton(
                  onPressed: widget.onBackToPath,
                  child: const Text('查看路径总览'),
                ),
              if (!_quizPassed)
                FilledButton(
                  onPressed: _resetQuiz,
                  child: const Text('再测一次'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(BuildContext context, int number, LearnQuestion q) {
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);
    final showFeedback = widget.isQuiz
        ? _quizSubmitted
        : _checkedPracticeIds.contains(q.id);
    final currentAnswer = _answers[q.id] ?? '';
    final isCorrect = showFeedback && q.isCorrectAnswer(currentAnswer);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AzTheme.cardSurfaceColor(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AzTheme.subtleBorderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '$number. ${q.prompt}',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    height: 1.45,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              if (q.speakText != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  tooltip: '朗读参考发音',
                  onPressed: () => widget.onSpeak(q.speakText!),
                  icon: Icon(Icons.volume_up_rounded, size: 20, color: accent),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          if (q.type == LearnQuestionType.choice)
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: q.options.map((opt) {
                final selected = currentAnswer == opt;
                Color bg = AzTheme.elevatedSurfaceColor(context);
                Color border = AzTheme.subtleBorderColor(context);
                Color textColor = scheme.onSurface;

                if (showFeedback && q.isCorrectAnswer(opt)) {
                  bg = AzTheme.brandSoft(context);
                  border = accent;
                  textColor = accent;
                } else if (selected && showFeedback && !isCorrect) {
                  bg = const Color(0xFFFEF2F2);
                  border = const Color(0xFFDC2626);
                  textColor = const Color(0xFFB91C1C);
                } else if (selected) {
                  bg = AzTheme.brandSoft(context);
                  border = accent;
                  textColor = accent;
                }

                return InkWell(
                  onTap: () => _selectChoice(q, opt),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: border),
                    ),
                    child: Text(
                      opt,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: textColor,
                      ),
                    ),
                  ),
                );
              }).toList(),
            )
          else
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controllers[q.id],
                    enabled: !(widget.isQuiz && _quizSubmitted),
                    onChanged: (v) {
                      setState(() => _answers[q.id] = v);
                    },
                    onSubmitted: (_) {
                      if (!widget.isQuiz) _checkFillBlankPractice(q);
                    },
                    decoration: InputDecoration(
                      hintText: q.hint ?? '输入答案',
                      isDense: true,
                      filled: true,
                      fillColor: AzTheme.elevatedSurfaceColor(context),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: AzTheme.subtleBorderColor(context),
                        ),
                      ),
                    ),
                  ),
                ),
                if (!widget.isQuiz) ...[
                  const SizedBox(width: 10),
                  OutlinedButton(
                    onPressed: () => _checkFillBlankPractice(q),
                    child: const Text('核对'),
                  ),
                ],
              ],
            ),
          if (showFeedback) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: isCorrect
                    ? AzTheme.brandSoft(context)
                    : (AzTheme.isDark(context)
                          ? const Color(0xFF2B1B1D)
                          : const Color(0xFFFEF2F2)),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                isCorrect
                    ? '回答正确：${q.explanation}'
                    : '参考答案「${q.displayAnswer}」：${q.explanation}',
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: scheme.onSurface,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
