import 'dart:io';

import 'package:az/app/theme/az_theme.dart';
import 'package:az/core/srs/fsrs.dart';
import 'package:az/core/tts/az_tts_service.dart';
import 'package:az/data/db/content_db.dart';
import 'package:az/data/db/database_providers.dart';
import 'package:az/data/db/user_db.dart';
import 'package:az/features/profile/providers/profile_providers.dart';
import 'package:az/features/words/presentation/word_notebook_page.dart';
import 'package:az/features/words/presentation/word_study_page.dart';
import 'package:az/features/words/presentation/words_home_page.dart';
import 'package:az/features/words/providers/word_study_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _RecordingTtsService implements AzTtsService {
  final List<String> spokenTexts = <String>[];

  @override
  Future<void> clearCache() async {}

  @override
  Future<int> getCacheSizeBytes() async => 0;

  @override
  Future<TtsPlayResult> speak({
    required String text,
    String voice = 'en-US-JennyNeural',
    String? title,
    String moduleType = 'tts',
  }) async {
    spokenTexts.add(text);
    return TtsPlayResult(source: TtsSourceKind.offlineSystem, voice: voice);
  }
}

Word _sampleWord(int id, String text, String phonetic, String meaning) {
  return Word(
    id: id,
    word: text,
    phonetic: phonetic,
    phoneticUs: phonetic,
    phoneticUk: phonetic,
    partOfSpeech: 'n. / v.',
    posTagsJson: '["n.","v."]',
    enDefinition: '',
    cnDefinition: meaning,
    examTags: 'CET4/CET6',
    exampleEn: '',
    exampleZh: '',
    funMnemonic: '',
    memoryTips: '',
    level: 'CET4/CET6',
    frequencyRank: id,
    lexiconVersion: '2026.12.2',
    audioUsUrl: null,
    audioUkUrl: null,
    createdAt: DateTime.utc(2026, 12, 19),
  );
}

void main() {
  group('FSRS-4.5 official default scheduler', () {
    const scheduler = FsrsScheduler();
    final t0 = DateTime.utc(2026, 12, 19, 8, 0, 0);

    test('uses official 17 default weights and orders again < hard < good', () {
      expect(FsrsScheduler.defaultWeights.length, 17);
      expect(FsrsScheduler.defaultRequestRetention, 0.9);

      final fresh = FsrsCard(due: t0);
      final again = scheduler.schedule(fresh, FsrsRating.again, t0);
      final hard = scheduler.schedule(fresh, FsrsRating.hard, t0);
      final good = scheduler.schedule(fresh, FsrsRating.good, t0);

      expect(again.card.state, FsrsState.learning);
      expect(hard.card.state, FsrsState.learning);
      expect(good.card.state, FsrsState.review);

      expect(again.card.due.isBefore(hard.card.due), isTrue);
      expect(hard.card.due.isBefore(good.card.due), isTrue);
      expect(good.card.scheduledDays, 2); // w[2] = 2.4 -> ~2 days
    });

    test('reviewing a learned card grows interval on Good and lapses on Again', () {
      final fresh = FsrsCard(due: t0);
      final r1 = scheduler.schedule(fresh, FsrsRating.good, t0);
      final t1 = r1.card.due;

      final r2Good = scheduler.schedule(r1.card, FsrsRating.good, t1);
      expect(r2Good.card.state, FsrsState.review);
      expect(r2Good.card.scheduledDays, greaterThan(r1.card.scheduledDays));
      expect(r2Good.card.stability, greaterThan(r1.card.stability));

      final r2Again = scheduler.schedule(r1.card, FsrsRating.again, t1);
      expect(r2Again.card.state, FsrsState.relearning);
      expect(r2Again.card.lapses, 1);
      expect(r2Again.card.due.difference(t1).inMinutes, 5);
    });
  });

  group('Disk SQLite persistence across app restart (5 words studied)', () {
    test(
      'persists 5 words FSRS state, due dates, notebook favorites and daily goal across DB reopen',
      () async {
        final tempDir = await Directory.systemTemp.createTemp('az_fsrs_persist_');
        final dbFile = File('${tempDir.path}${Platform.pathSeparator}az_user.db');
        final nowUtc = DateTime.utc(2026, 12, 19, 8, 30, 0);

        final words = <Word>[
          _sampleWord(1, 'claim', '/kleim/', 'n. 要求，断言；v. 认领，主张'),
          _sampleWord(2, 'potential', '/pəˈtenʃəl/', 'n. 潜力；adj. 潜在的'),
          _sampleWord(3, 'invest', '/inˈvest/', 'v. 投资，投入'),
          _sampleWord(4, 'chapter', '/ˈtʃæptə/', 'n. 章，篇'),
          _sampleWord(5, 'deserve', '/diˈzəːv/', 'v. 值得，应得'),
          _sampleWord(6, 'budget', '/ˈbʌdʒit/', 'n. 预算；v. 编预算'),
        ];

        try {
          // 第一次运行：修改每日新词量、学完 5 个词并收藏 2 个词
          final db1 = UserDatabase.forTesting(NativeDatabase(dbFile));
          await db1.updateProfile(dailyNewWordGoal: 25);

          await db1.recordWordFsrsReview(
            wordKey: 'claim',
            rating: FsrsRating.again,
            nowUtc: nowUtc,
          );
          await db1.recordWordFsrsReview(
            wordKey: 'potential',
            rating: FsrsRating.hard,
            nowUtc: nowUtc,
          );
          await db1.recordWordFsrsReview(
            wordKey: 'invest',
            rating: FsrsRating.good,
            nowUtc: nowUtc,
          );
          await db1.recordWordFsrsReview(
            wordKey: 'chapter',
            rating: FsrsRating.good,
            nowUtc: nowUtc,
          );
          await db1.recordWordFsrsReview(
            wordKey: 'deserve',
            rating: FsrsRating.good,
            nowUtc: nowUtc,
          );
          await db1.upsertWordProgress(wordKey: 'claim', isFavorite: true);
          await db1.upsertWordProgress(wordKey: 'potential', isFavorite: true);
          await db1.close();

          // 模拟杀掉应用后重新打开同一个本地 SQLite 文件
          final db2 = UserDatabase.forTesting(NativeDatabase(dbFile));
          final profile = await db2.getOrCreateProfile();
          expect(profile.dailyNewWordGoal, 25);

          final allProgress = await db2.watchAllWordProgress().first;
          expect(allProgress.length, 5);

          final progressMap = {for (final p in allProgress) p.wordKey: p};
          expect(progressMap['claim']!.reviewCount, 1);
          expect(progressMap['claim']!.fsrsState, FsrsState.learning.code);
          expect(progressMap['claim']!.isFavorite, isTrue);
          expect(progressMap['claim']!.nextReviewAt, isNotNull);

          expect(progressMap['invest']!.fsrsState, FsrsState.review.code);
          expect(progressMap['invest']!.fsrsScheduledDays, 2);

          // 2 分钟后「claim」(again=1min) 已进入待复习队列，总已学新词=5，剩 1 词未学
          final overview = computeWordStudyOverview(
            words: words,
            progressMap: progressMap,
            dailyNewGoal: profile.dailyNewWordGoal,
            nowLocal: nowUtc.add(const Duration(minutes: 2)).toLocal(),
          );
          expect(overview.todayNewLearnedCount, 5);
          expect(overview.dueReviewCount, 1);
          expect(overview.dueReviewWords.first.word.word, 'claim');
          expect(overview.notebookCount, 2);
          expect(overview.remainingNewCount, 1);

          await db2.close();
        } finally {
          await tempDir.delete(recursive: true);
        }
      },
    );
  });

  group('Words UI widgets (WordsHomePage, WordStudyPage, WordNotebookPage)', () {
    testWidgets(
      'renders WordsHomePage, WordStudyPage (placeholder example + TTS + FSRS) and WordNotebookPage',
      (tester) async {
        final tts = _RecordingTtsService();
        final sampleWords = [
          _sampleWord(1, 'claim', '/kleim/', 'n. 要求，断言；v. 认领，主张'),
          _sampleWord(2, 'budget', '/ˈbʌdʒit/', 'n. 预算；v. 编预算'),
        ];
        final favProgress = UserWordProgressData(
          syncId: 'claim',
          wordKey: 'claim',
          status: 'learning',
          familiarity: 2,
          reviewCount: 1,
          wrongCount: 0,
          isFavorite: true,
          personalNote: '',
          firstLearnedAt: DateTime.utc(2026, 12, 19, 8).millisecondsSinceEpoch,
          lastReviewedAt: DateTime.utc(2026, 12, 19, 8).millisecondsSinceEpoch,
          nextReviewAt: DateTime.utc(2026, 12, 21, 8).millisecondsSinceEpoch,
          fsrsState: FsrsState.review.code,
          fsrsStability: 2.4,
          fsrsDifficulty: 4.93,
          fsrsElapsedDays: 0,
          fsrsScheduledDays: 2,
          fsrsLapses: 0,
          updatedAt: DateTime.utc(2026, 12, 19, 8).millisecondsSinceEpoch,
          deletedAt: null,
          deviceId: 'test',
        );
        final overview = computeWordStudyOverview(
          words: sampleWords,
          progressMap: {'claim': favProgress},
          dailyNewGoal: 20,
          nowLocal: DateTime(2026, 12, 19, 16, 0),
        );
        const profile = UserProfile(
          syncId: 'default',
          nickname: 'AZ Learner',
          avatarType: 'preset',
          avatarValue: 'owl',
          bio: '',
          dailyGoalMinutes: 20,
          dailyNewWordGoal: 20,
          themeMode: 'light',
          defaultTtsVoice: 'en-US-JennyNeural',
          defaultPlaybackRate: 1.0,
          slowModeRate: 0.70,
          updatedAt: 1000,
          deletedAt: null,
          deviceId: 'test',
        );

        final overrides = [
          wordStudyOverviewProvider.overrideWithValue(
            AsyncValue.data(overview),
          ),
          userProfileProvider.overrideWith((_) => Stream.value(profile)),
          azTtsServiceProvider.overrideWithValue(tts),
          recordStudyDurationProvider.overrideWithValue(({
            required String moduleType,
            required String targetId,
            required int durationSec,
          }) async {}),
        ];

        await tester.binding.setSurfaceSize(const Size(1280, 720));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        // 1. WordsHomePage
        await tester.pumpWidget(
          ProviderScope(
            overrides: overrides,
            child: MaterialApp(
              theme: AzTheme.light(),
              home: const Scaffold(body: WordsHomePage()),
            ),
          ),
        );
        await tester.pump();
        expect(find.text('今日新词'), findsOneWidget);
        expect(find.text('待复习'), findsOneWidget);
        expect(find.text('已掌握'), findsOneWidget);
        expect(find.text('开始学习'), findsOneWidget);
        expect(find.text('生词本'), findsOneWidget);

        // 2. WordStudyPage (one word per screen, Edge TTS button, 「例句待补充」, 3 FSRS ratings)
        await tester.pumpWidget(
          ProviderScope(
            overrides: overrides,
            child: MaterialApp(
              theme: AzTheme.light(),
              home: const Scaffold(body: WordStudyPage(mode: 'new')),
            ),
          ),
        );
        await tester.pump();
        expect(find.text('budget.'), findsOneWidget);
        expect(find.text('/ˈbʌdʒit/'), findsOneWidget);
        expect(find.text('例句待补充'), findsOneWidget);
        expect(find.text('忘了'), findsOneWidget);
        expect(find.text('模糊'), findsOneWidget);
        expect(find.text('记得'), findsOneWidget);
        expect(find.textContaining('加入生词本'), findsOneWidget);

        await tester.tap(find.textContaining('发音'));
        await tester.pump();
        expect(tts.spokenTexts, contains('budget'));

        // 3. WordNotebookPage
        await tester.pumpWidget(
          ProviderScope(
            overrides: overrides,
            child: MaterialApp(
              theme: AzTheme.light(),
              home: const Scaffold(body: WordNotebookPage()),
            ),
          ),
        );
        await tester.pump();
        expect(find.text('生词本'), findsOneWidget);
        expect(find.text('claim'), findsOneWidget);
        expect(find.text('卡片复习'), findsOneWidget);
      },
    );
  });
}
