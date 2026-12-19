import 'dart:math' as math;

/// FSRS-4.5 间隔重复调度算法（MIT 开源标准实现与官方默认 17 参数，未手工调参）
/// 参考：open-spaced-repetition / fsrs4anki / ts-fsrs / py-fsrs
enum FsrsState {
  newCard(0),
  learning(1),
  review(2),
  relearning(3);

  const FsrsState(this.code);
  final int code;

  static FsrsState fromCode(int code) {
    return FsrsState.values.firstWhere(
      (s) => s.code == code,
      orElse: () => FsrsState.newCard,
    );
  }
}

enum FsrsRating {
  /// 忘了
  again(1),

  /// 模糊
  hard(2),

  /// 记得
  good(3),

  /// 简单（算法保留）
  easy(4);

  const FsrsRating(this.value);
  final int value;
}

class FsrsCard {
  const FsrsCard({
    required this.due,
    this.stability = 0.0,
    this.difficulty = 0.0,
    this.elapsedDays = 0,
    this.scheduledDays = 0,
    this.reps = 0,
    this.lapses = 0,
    this.state = FsrsState.newCard,
    this.lastReview,
  });

  final DateTime due;
  final double stability;
  final double difficulty;
  final int elapsedDays;
  final int scheduledDays;
  final int reps;
  final int lapses;
  final FsrsState state;
  final DateTime? lastReview;

  FsrsCard copyWith({
    DateTime? due,
    double? stability,
    double? difficulty,
    int? elapsedDays,
    int? scheduledDays,
    int? reps,
    int? lapses,
    FsrsState? state,
    DateTime? lastReview,
  }) {
    return FsrsCard(
      due: due ?? this.due,
      stability: stability ?? this.stability,
      difficulty: difficulty ?? this.difficulty,
      elapsedDays: elapsedDays ?? this.elapsedDays,
      scheduledDays: scheduledDays ?? this.scheduledDays,
      reps: reps ?? this.reps,
      lapses: lapses ?? this.lapses,
      state: state ?? this.state,
      lastReview: lastReview ?? this.lastReview,
    );
  }
}

class FsrsScheduleResult {
  const FsrsScheduleResult({
    required this.card,
    required this.rating,
    required this.reviewedAt,
  });

  final FsrsCard card;
  final FsrsRating rating;
  final DateTime reviewedAt;

  /// 将下次复习时间差格式化为简洁中文（如「1 分钟后」「2 天后」）
  String get intervalLabel {
    final diff = card.due.difference(reviewedAt);
    if (diff.inMinutes < 1) return '1 分钟后';
    if (diff.inHours < 1) return '${diff.inMinutes} 分钟后';
    if (diff.inDays < 1) return '${diff.inHours} 小时后';
    return '${diff.inDays} 天后';
  }
}

/// FSRS-4.5 官方默认参数调度器
class FsrsScheduler {
  const FsrsScheduler({
    this.requestRetention = defaultRequestRetention,
    this.maximumInterval = defaultMaximumInterval,
    this.weights = defaultWeights,
  });

  /// FSRS-4.5 官方默认保留率 0.9
  static const double defaultRequestRetention = 0.9;

  /// FSRS 官方默认最大复习间隔（100 年）
  static const int defaultMaximumInterval = 36500;

  /// FSRS-4.5 官方默认 17 权重参数（来自 open-spaced-repetition）
  static const List<double> defaultWeights = <double>[
    0.4,
    0.6,
    2.4,
    5.8,
    4.93,
    0.94,
    0.86,
    0.01,
    1.49,
    0.14,
    0.94,
    2.18,
    0.05,
    0.34,
    1.26,
    0.29,
    2.61,
  ];

  static const double _decay = -0.5;
  static const double _factor = 19.0 / 81.0;

  final double requestRetention;
  final int maximumInterval;
  final List<double> weights;

  /// 预计算三个常用选项（忘了 / 模糊 / 记得）的排期，方便卡片按钮展示预览间隔
  Map<FsrsRating, FsrsScheduleResult> preview(FsrsCard card, DateTime now) {
    return {
      FsrsRating.again: schedule(card, FsrsRating.again, now),
      FsrsRating.hard: schedule(card, FsrsRating.hard, now),
      FsrsRating.good: schedule(card, FsrsRating.good, now),
    };
  }

  /// 按 FSRS-4.5 公式计算本次作答后的最新卡片状态与下次复习时间
  FsrsScheduleResult schedule(
    FsrsCard card,
    FsrsRating rating,
    DateTime now,
  ) {
    final utcNow = now.toUtc();
    final elapsedDays = card.state == FsrsState.newCard || card.lastReview == null
        ? 0
        : math.max(0, utcNow.difference(card.lastReview!.toUtc()).inDays);

    final base = card.copyWith(
      elapsedDays: elapsedDays,
      lastReview: utcNow,
      reps: card.reps + 1,
    );

    late final FsrsCard nextCard;
    if (card.state == FsrsState.newCard) {
      nextCard = _scheduleNew(base, rating, utcNow);
    } else if (card.state == FsrsState.learning ||
        card.state == FsrsState.relearning) {
      nextCard = _scheduleLearning(base, rating, utcNow);
    } else {
      nextCard = _scheduleReview(base, rating, utcNow);
    }

    return FsrsScheduleResult(
      card: nextCard,
      rating: rating,
      reviewedAt: utcNow,
    );
  }

  FsrsCard _scheduleNew(FsrsCard card, FsrsRating rating, DateTime now) {
    final s = _initStability(rating);
    final d = _initDifficulty(rating);
    switch (rating) {
      case FsrsRating.again:
        return card.copyWith(
          stability: s,
          difficulty: d,
          scheduledDays: 0,
          lapses: card.lapses + 1,
          state: FsrsState.learning,
          due: now.add(const Duration(minutes: 1)),
        );
      case FsrsRating.hard:
        return card.copyWith(
          stability: s,
          difficulty: d,
          scheduledDays: 0,
          state: FsrsState.learning,
          due: now.add(const Duration(minutes: 10)),
        );
      case FsrsRating.good:
      case FsrsRating.easy:
        final interval = _nextInterval(s);
        return card.copyWith(
          stability: s,
          difficulty: d,
          scheduledDays: interval,
          state: FsrsState.review,
          due: now.add(Duration(days: interval)),
        );
    }
  }

  FsrsCard _scheduleLearning(FsrsCard card, FsrsRating rating, DateTime now) {
    final currentS = card.stability > 0 ? card.stability : _initStability(rating);
    final currentD = card.difficulty > 0
        ? card.difficulty
        : _initDifficulty(rating);
    final nextD = _nextDifficulty(currentD, rating);

    switch (rating) {
      case FsrsRating.again:
        return card.copyWith(
          stability: _initStability(FsrsRating.again),
          difficulty: nextD,
          scheduledDays: 0,
          lapses: card.lapses + 1,
          state: card.state == FsrsState.relearning
              ? FsrsState.relearning
              : FsrsState.learning,
          due: now.add(const Duration(minutes: 5)),
        );
      case FsrsRating.hard:
        final hardInterval = math.max(1, _nextInterval(currentS));
        return card.copyWith(
          stability: currentS,
          difficulty: nextD,
          scheduledDays: hardInterval,
          state: FsrsState.review,
          due: now.add(Duration(days: hardInterval)),
        );
      case FsrsRating.good:
      case FsrsRating.easy:
        final r = _forgettingCurve(card.elapsedDays, currentS);
        final nextS = card.elapsedDays > 0
            ? _nextRecallStability(currentD, currentS, r, rating)
            : math.max(currentS, _initStability(rating));
        final interval = _nextInterval(nextS);
        return card.copyWith(
          stability: nextS,
          difficulty: nextD,
          scheduledDays: interval,
          state: FsrsState.review,
          due: now.add(Duration(days: interval)),
        );
    }
  }

  FsrsCard _scheduleReview(FsrsCard card, FsrsRating rating, DateTime now) {
    final s = card.stability > 0 ? card.stability : _initStability(FsrsRating.good);
    final d = card.difficulty > 0 ? card.difficulty : _initDifficulty(FsrsRating.good);
    final r = _forgettingCurve(card.elapsedDays, s);
    final nextD = _nextDifficulty(d, rating);

    if (rating == FsrsRating.again) {
      final forgetS = _nextForgetStability(d, s, r);
      return card.copyWith(
        stability: forgetS,
        difficulty: nextD,
        scheduledDays: 0,
        lapses: card.lapses + 1,
        state: FsrsState.relearning,
        due: now.add(const Duration(minutes: 5)),
      );
    }

    final nextS = _nextRecallStability(d, s, r, rating);
    final hardInterval = _nextInterval(
      _nextRecallStability(d, s, r, FsrsRating.hard),
    );
    var goodInterval = _nextInterval(
      _nextRecallStability(d, s, r, FsrsRating.good),
    );
    goodInterval = math.max(goodInterval, hardInterval + 1);

    final scheduledDays = switch (rating) {
      FsrsRating.hard => hardInterval,
      FsrsRating.good => goodInterval,
      FsrsRating.easy => math.max(
        _nextInterval(nextS),
        goodInterval + 1,
      ),
      FsrsRating.again => 0,
    };

    return card.copyWith(
      stability: nextS,
      difficulty: nextD,
      scheduledDays: scheduledDays,
      state: FsrsState.review,
      due: now.add(Duration(days: scheduledDays)),
    );
  }

  double _initStability(FsrsRating rating) {
    return math.max(weights[rating.value - 1], 0.1);
  }

  double _initDifficulty(FsrsRating rating) {
    final raw = weights[4] - (rating.value - 3) * weights[5];
    return raw.clamp(1.0, 10.0).toDouble();
  }

  double _forgettingCurve(int elapsedDays, double stability) {
    if (stability <= 0) return 0.0;
    return math
        .pow(1.0 + _factor * elapsedDays / stability, _decay)
        .toDouble();
  }

  int _nextInterval(double stability) {
    final raw =
        stability / _factor * (math.pow(requestRetention, 1.0 / _decay) - 1.0);
    return raw.round().clamp(1, maximumInterval);
  }

  double _nextDifficulty(double d, FsrsRating rating) {
    final nextD = d - weights[6] * (rating.value - 3);
    final reverted = _meanReversion(weights[4], nextD);
    return reverted.clamp(1.0, 10.0).toDouble();
  }

  double _meanReversion(double init, double current) {
    return weights[7] * init + (1.0 - weights[7]) * current;
  }

  double _nextRecallStability(
    double d,
    double s,
    double r,
    FsrsRating rating,
  ) {
    final hardPenalty = rating == FsrsRating.hard ? weights[15] : 1.0;
    final easyBonus = rating == FsrsRating.easy ? weights[16] : 1.0;
    final nextS =
        s *
        (1.0 +
            math.exp(weights[8]) *
                (11.0 - d) *
                math.pow(s, -weights[9]) *
                (math.exp((1.0 - r) * weights[10]) - 1.0) *
                hardPenalty *
                easyBonus);
    return math.max(nextS, 0.1);
  }

  double _nextForgetStability(double d, double s, double r) {
    final nextS =
        weights[11] *
        math.pow(d, -weights[12]) *
        (math.pow(s + 1.0, weights[13]) - 1.0) *
        math.exp((1.0 - r) * weights[14]);
    return math.max(nextS, 0.1);
  }
}
