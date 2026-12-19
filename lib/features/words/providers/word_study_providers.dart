import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/srs/fsrs.dart';
import '../../../data/db/content_db.dart';
import '../../../data/db/database_providers.dart';
import '../../../data/db/user_db.dart';
import '../../profile/providers/profile_providers.dart';

class WordWithProgress {
  const WordWithProgress({required this.word, this.progress});

  final Word word;
  final UserWordProgressData? progress;

  bool get isFavorite => progress?.isFavorite ?? false;

  bool get isNew => progress == null || progress!.reviewCount == 0;

  bool get isMastered => progress?.status == 'mastered';

  bool isDueAt(int nowMs) {
    final p = progress;
    if (p == null || p.reviewCount == 0) return false;
    final due = p.nextReviewAt;
    if (due == null) return false;
    return due <= nowMs;
  }

  FsrsCard toFsrsCard(DateTime nowUtc) {
    final p = progress;
    if (p == null || p.reviewCount == 0) {
      return FsrsCard(due: nowUtc);
    }
    return FsrsCard(
      due: p.nextReviewAt != null
          ? DateTime.fromMillisecondsSinceEpoch(p.nextReviewAt!, isUtc: true)
          : nowUtc,
      stability: p.fsrsStability,
      difficulty: p.fsrsDifficulty,
      elapsedDays: p.fsrsElapsedDays,
      scheduledDays: p.fsrsScheduledDays,
      reps: p.reviewCount,
      lapses: p.fsrsLapses,
      state: FsrsState.fromCode(p.fsrsState),
      lastReview: p.lastReviewedAt != null
          ? DateTime.fromMillisecondsSinceEpoch(p.lastReviewedAt!, isUtc: true)
          : null,
    );
  }
}

class WordStudyOverview {
  const WordStudyOverview({
    required this.dailyNewGoal,
    required this.todayNewLearnedCount,
    required this.remainingNewCount,
    required this.dueReviewCount,
    required this.masteredCount,
    required this.learningCount,
    required this.notebookCount,
    required this.totalWordsCount,
    required this.todayNewWords,
    required this.dueReviewWords,
    required this.notebookWords,
    required this.allWordsByKey,
  });

  static const empty = WordStudyOverview(
    dailyNewGoal: 20,
    todayNewLearnedCount: 0,
    remainingNewCount: 0,
    dueReviewCount: 0,
    masteredCount: 0,
    learningCount: 0,
    notebookCount: 0,
    totalWordsCount: 0,
    todayNewWords: <WordWithProgress>[],
    dueReviewWords: <WordWithProgress>[],
    notebookWords: <WordWithProgress>[],
    allWordsByKey: <String, WordWithProgress>{},
  );

  final int dailyNewGoal;
  final int todayNewLearnedCount;
  final int remainingNewCount;
  final int dueReviewCount;
  final int masteredCount;
  final int learningCount;
  final int notebookCount;
  final int totalWordsCount;
  final List<WordWithProgress> todayNewWords;
  final List<WordWithProgress> dueReviewWords;
  final List<WordWithProgress> notebookWords;
  final Map<String, WordWithProgress> allWordsByKey;

  int get totalTodayTodoCount => dueReviewCount + remainingNewCount;
}

String _localDateKey(DateTime dt) {
  final y = dt.year.toString().padLeft(4, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

WordStudyOverview computeWordStudyOverview({
  required List<Word> words,
  required Map<String, UserWordProgressData> progressMap,
  required int dailyNewGoal,
  DateTime? nowLocal,
}) {
  final now = nowLocal ?? DateTime.now();
  final nowMs = now.toUtc().millisecondsSinceEpoch;
  final todayKey = _localDateKey(now);
  final safeGoal = dailyNewGoal.clamp(5, 200);

  var todayNewLearned = 0;
  var mastered = 0;
  var learning = 0;
  final dueReviews = <WordWithProgress>[];
  final unseenWords = <WordWithProgress>[];
  final notebook = <WordWithProgress>[];
  final byKey = <String, WordWithProgress>{};

  for (final w in words) {
    final key = w.word.toLowerCase();
    final p = progressMap[key];
    final item = WordWithProgress(word: w, progress: p);
    byKey[key] = item;

    if (p != null && p.isFavorite) {
      notebook.add(item);
    }

    if (p == null || p.reviewCount == 0) {
      unseenWords.add(item);
      continue;
    }

    if (p.status == 'mastered') {
      mastered++;
    } else if (p.status == 'learning') {
      learning++;
    }

    final firstTs = p.firstLearnedAt ?? p.lastReviewedAt;
    if (firstTs != null && firstTs > 0) {
      final firstLocal = DateTime.fromMillisecondsSinceEpoch(
        firstTs,
        isUtc: true,
      ).toLocal();
      if (_localDateKey(firstLocal) == todayKey) {
        todayNewLearned++;
      }
    }

    if (item.isDueAt(nowMs)) {
      dueReviews.add(item);
    }
  }

  // 待复习按最早到期优先排序
  dueReviews.sort((a, b) {
    final aDue = a.progress?.nextReviewAt ?? 0;
    final bDue = b.progress?.nextReviewAt ?? 0;
    return aDue.compareTo(bDue);
  });

  // 生词本按最近收藏/更新时间倒序
  notebook.sort((a, b) {
    final aUpd = a.progress?.updatedAt ?? 0;
    final bUpd = b.progress?.updatedAt ?? 0;
    return bUpd.compareTo(aUpd);
  });

  final remainingQuota = (safeGoal - todayNewLearned).clamp(0, safeGoal);
  final todayNew = unseenWords.take(remainingQuota).toList(growable: false);

  return WordStudyOverview(
    dailyNewGoal: safeGoal,
    todayNewLearnedCount: todayNewLearned,
    remainingNewCount: todayNew.length,
    dueReviewCount: dueReviews.length,
    masteredCount: mastered,
    learningCount: learning,
    notebookCount: notebook.length,
    totalWordsCount: words.length,
    todayNewWords: todayNew,
    dueReviewWords: dueReviews,
    notebookWords: notebook,
    allWordsByKey: byKey,
  );
}

List<WordWithProgress> buildStudyQueue(
  WordStudyOverview overview, {
  required String mode,
  String? startWord,
}) {
  final normalizedStart = startWord?.trim().toLowerCase();

  List<WordWithProgress> list;
  switch (mode) {
    case 'new':
      list = List<WordWithProgress>.of(overview.todayNewWords);
    case 'review':
      list = List<WordWithProgress>.of(overview.dueReviewWords);
    case 'notebook':
      list = List<WordWithProgress>.of(overview.notebookWords);
    default:
      final seen = <String>{};
      list = <WordWithProgress>[];
      for (final item in [
        ...overview.dueReviewWords,
        ...overview.todayNewWords,
      ]) {
        if (seen.add(item.word.word.toLowerCase())) {
          list.add(item);
        }
      }
  }

  if (normalizedStart != null && normalizedStart.isNotEmpty) {
    final existingIdx = list.indexWhere(
      (e) => e.word.word.toLowerCase() == normalizedStart,
    );
    if (existingIdx > 0) {
      final target = list.removeAt(existingIdx);
      list.insert(0, target);
    } else if (existingIdx < 0) {
      final found = overview.allWordsByKey[normalizedStart];
      if (found != null) {
        list.insert(0, found);
      }
    }
  }

  return list;
}

final wordStudyOverviewProvider = Provider<AsyncValue<WordStudyOverview>>((
  ref,
) {
  final wordsAsync = ref.watch(featuredWordsProvider);
  final progressAsync = ref.watch(allWordProgressMapProvider);
  final profileAsync = ref.watch(userProfileProvider);

  if (wordsAsync.hasError) {
    return AsyncValue.error(wordsAsync.error!, wordsAsync.stackTrace!);
  }
  if (progressAsync.hasError) {
    return AsyncValue.error(progressAsync.error!, progressAsync.stackTrace!);
  }
  if (wordsAsync.isLoading || progressAsync.isLoading) {
    return const AsyncValue.loading();
  }

  final words = wordsAsync.asData?.value ?? const <Word>[];
  final progressMap =
      progressAsync.asData?.value ?? const <String, UserWordProgressData>{};
  final goal = profileAsync.asData?.value.dailyNewWordGoal ?? 20;

  return AsyncValue.data(
    computeWordStudyOverview(
      words: words,
      progressMap: progressMap,
      dailyNewGoal: goal,
    ),
  );
});
