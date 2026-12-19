/// 「学习」板块闯关路径数据模型
enum LearnStage {
  phonetics('48 国际音标', '听清并读准英语 48 个基本音素'),
  phonics('拼读规则', '掌握字母与字母组合的常见读音规律'),
  pos('核心词性', '分清名词、动词、形容词等在句中的角色'),
  sentence('句子成分', '一眼看懂英语句子的主干结构'),
  tense('核心时态', '掌握日常最高频的时间表达方式');

  const LearnStage(this.title, this.subtitle);
  final String title;
  final String subtitle;
}

enum LearnQuestionType { choice, fillBlank }

class LearnPhoneticCard {
  const LearnPhoneticCard({
    required this.symbol,
    required this.exampleWord,
    required this.exampleZh,
    required this.tip,
    this.speakText,
  });

  final String symbol;
  final String exampleWord;
  final String exampleZh;
  final String tip;

  /// 传给 Edge TTS 的朗读文本（默认读例词，确保发音清晰自然）
  final String? speakText;

  String get ttsText => speakText ?? exampleWord;
}

class LearnRulePoint {
  const LearnRulePoint({
    required this.heading,
    required this.body,
    required this.exampleEn,
    required this.exampleZh,
  });

  final String heading;
  final String body;
  final String exampleEn;
  final String exampleZh;
}

class LearnQuestion {
  const LearnQuestion({
    required this.id,
    required this.type,
    required this.prompt,
    required this.acceptedAnswers,
    required this.explanation,
    this.options = const <String>[],
    this.hint,
    this.speakText,
  });

  final String id;
  final LearnQuestionType type;
  final String prompt;

  /// 支持一个或多个等价标准答案（忽略大小写与首尾空格）
  final List<String> acceptedAnswers;
  final String explanation;
  final List<String> options;
  final String? hint;
  final String? speakText;

  bool isCorrectAnswer(String input) {
    final normalized = input
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), ' ');
    if (normalized.isEmpty) return false;
    return acceptedAnswers.any(
      (a) => a.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ') == normalized,
    );
  }

  String get displayAnswer => acceptedAnswers.first;
}

class LearnLevel {
  const LearnLevel({
    required this.id,
    required this.order,
    required this.stage,
    required this.title,
    required this.summary,
    this.isPlaceholder = false,
    this.intro = '',
    this.phonetics = const <LearnPhoneticCard>[],
    this.rulePoints = const <LearnRulePoint>[],
    this.practiceQuestions = const <LearnQuestion>[],
    this.quizQuestions = const <LearnQuestion>[],
  });

  final String id;
  final int order;
  final LearnStage stage;
  final String title;
  final String summary;

  /// 第 11 关起仅列目录占位，标注「待更新」
  final bool isPlaceholder;

  final String intro;
  final List<LearnPhoneticCard> phonetics;
  final List<LearnRulePoint> rulePoints;
  final List<LearnQuestion> practiceQuestions;
  final List<LearnQuestion> quizQuestions;

  bool get hasPhonetics => phonetics.isNotEmpty;

  /// 过关所需最少答对题数（默认答对 2/3 以上即过关）
  int get passRequiredCount {
    if (quizQuestions.isEmpty) return 0;
    return (quizQuestions.length * 2 + 2) ~/ 3;
  }
}
