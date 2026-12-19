import 'package:az/app/theme/az_theme.dart';
import 'package:az/core/srs/fsrs.dart';
import 'package:az/core/study/study_session_timer.dart';
import 'package:az/core/sync/user_sync_engine.dart';
import 'package:az/data/db/user_db.dart';
import 'package:az/features/profile/presentation/widgets/monthly_checkin_calendar.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('ForegroundStudyTimer (foreground only, settles on exit)', () {
    test('counts only foreground time, pauses in background, settles once', () async {
      var now = DateTime(2026, 12, 19, 10, 0, 0);
      final settledLog = <int>[];

      final timer = ForegroundStudyTimer(
        moduleType: 'vocabulary',
        targetId: 'word_study_new',
        clock: () => now,
        observeLifecycle: false,
        onSettle: (sec) async => settledLog.add(sec),
      );

      timer.start();
      // 前台学习 40 秒
      now = now.add(const Duration(seconds: 40));
      expect(timer.elapsedSeconds, 40);

      // 切到后台 10 分钟（绝不后台计时）
      timer.didChangeAppLifecycleState(AppLifecycleState.paused);
      now = now.add(const Duration(minutes: 10));
      expect(timer.elapsedSeconds, 40);

      // 回到前台再学 25 秒
      timer.didChangeAppLifecycleState(AppLifecycleState.resumed);
      now = now.add(const Duration(seconds: 25));
      expect(timer.elapsedSeconds, 65);

      // 退出场景结算：仅 65 秒，重复 settle 不重记
      final first = await timer.settle();
      final second = await timer.settle();
      expect(first, 65);
      expect(second, 0);
      expect(settledLog, [65]);
    });
  });

  group('Automatic check-in, monthly calendar & backup merge deduplication', () {
    test(
      'auto check-in deduplicates multi-task same day, computes monthly calendar, and backup export/import never loses or double-counts days',
      () async {
        final pcDb = UserDatabase.forTesting(NativeDatabase.memory());
        final androidDb = UserDatabase.forTesting(NativeDatabase.memory());
        addTearDown(() async {
          await pcDb.close();
          await androidDb.close();
        });

        final nowLocal = DateTime(2026, 12, 19, 17, 30);
        int localMs(int day, int hour) =>
            DateTime(2026, 12, day, hour, 0).toUtc().millisecondsSinceEpoch;

        // 12月10日：精听一篇 + 计时 180 秒
        await pcDb.logLearningEvent(
          moduleType: 'speeches',
          targetId: 'jobs-stanford-2005',
          action: 'complete',
          durationSec: 0,
          timestampMs: localMs(10, 9),
        );
        await pcDb.logLearningEvent(
          moduleType: 'speeches',
          targetId: 'speeches_studio',
          action: 'study_time',
          durationSec: 180,
          timestampMs: localMs(10, 9),
        );

        // 12月17日：过一关 + 计时 120 秒
        await pcDb.logLearningEvent(
          moduleType: 'learn_level',
          targetId: 'level-01-monophthongs',
          action: 'complete',
          durationSec: 0,
          timestampMs: localMs(17, 10),
        );
        await pcDb.logLearningEvent(
          moduleType: 'learn_level',
          targetId: 'level-01-monophthongs',
          action: 'study_time',
          durationSec: 120,
          timestampMs: localMs(17, 10),
        );

        // 12月18日：学 2 个词 + 计时 150 秒
        for (final w in ['state', 'might']) {
          await pcDb.recordWordFsrsReview(
            wordKey: w,
            rating: FsrsRating.good,
            nowUtc: DateTime(2026, 12, 18, 11, 0).toUtc(),
          );
        }
        await pcDb.logLearningEvent(
          moduleType: 'vocabulary',
          targetId: 'word_study_new',
          action: 'study_time',
          durationSec: 150,
          timestampMs: localMs(18, 11),
        );

        // 12月19日（今天）：学 3 个词 + 过一关 + 精听（多任务同日只算 1 天打卡）+ 计时 240 秒
        for (final w in ['part', 'against', 'system']) {
          await pcDb.recordWordFsrsReview(
            wordKey: w,
            rating: FsrsRating.good,
            nowUtc: DateTime(2026, 12, 19, 16, 0).toUtc(),
          );
        }
        await pcDb.logLearningEvent(
          moduleType: 'learn_level',
          targetId: 'level-02-diphthongs',
          action: 'complete',
          durationSec: 0,
          timestampMs: localMs(19, 16),
        );
        await pcDb.logLearningEvent(
          moduleType: 'vocabulary',
          targetId: 'word_study_new',
          action: 'study_time',
          durationSec: 240,
          timestampMs: localMs(19, 16),
        );

        final statsBefore = await pcDb.getUserStats(nowLocal: nowLocal);
        expect(statsBefore.currentStreakDays, 3); // 17, 18, 19
        expect(statsBefore.totalCheckInDays, 4); // 10, 17, 18, 19
        expect(statsBefore.currentMonthCheckedInDays, {10, 17, 18, 19});
        expect(statsBefore.currentMonthCheckedInCount, 4);
        expect(statsBefore.currentMonthMissedCount, 15); // 19 - 4
        expect(statsBefore.todayWordCount, 3);
        expect(statsBefore.totalLearnedWordCount, 5);
        expect(statsBefore.todayStudySeconds, 240);
        expect(statsBefore.totalStudySeconds, 690);
        expect(statsBefore.todayCheckedIn, isTrue);

        // 导出备份 JSON
        final pcSync = UserSyncEngine(pcDb);
        final androidSync = UserSyncEngine(androidDb);
        final backupJson = await pcSync.exportBackupJson();

        // 1) 重导入同一端：零重复、数据完全一致
        final reimportReport = await pcSync.applyImport(backupJson);
        expect(reimportReport.totalInserted, 0);
        final statsAfterReimport = await pcDb.getUserStats(nowLocal: nowLocal);
        expect(statsAfterReimport.currentStreakDays, 3);
        expect(statsAfterReimport.totalCheckInDays, 4);
        expect(statsAfterReimport.totalLearnedWordCount, 5);
        expect(statsAfterReimport.totalStudySeconds, 690);

        // 2) 导入全新另一端：零丢失、数据 100% 还原
        await androidSync.applyImport(backupJson);
        final androidStats = await androidDb.getUserStats(nowLocal: nowLocal);
        expect(androidStats.currentStreakDays, 3);
        expect(androidStats.totalCheckInDays, 4);
        expect(androidStats.currentMonthCheckedInDays, {10, 17, 18, 19});
        expect(androidStats.currentMonthMissedCount, 15);
        expect(androidStats.totalLearnedWordCount, 5);
        expect(androidStats.totalStudySeconds, 690);

        // 3) 另一端在同一天（12月19日）又新学 1 词 + 120 秒，再合并回 PC：
        //    12月19日仍只算 1 天打卡，绝不把天数算重！
        await androidDb.recordWordFsrsReview(
          wordKey: 'budget',
          rating: FsrsRating.good,
          nowUtc: DateTime(2026, 12, 19, 17, 0).toUtc(),
        );
        await androidDb.logLearningEvent(
          moduleType: 'vocabulary',
          targetId: 'word_study_new',
          action: 'study_time',
          durationSec: 120,
          timestampMs: localMs(19, 17),
        );
        final androidBackup = await androidSync.exportBackupJson();
        await pcSync.applyImport(androidBackup);

        final mergedStats = await pcDb.getUserStats(nowLocal: nowLocal);
        expect(mergedStats.currentStreakDays, 3); // 仍为 3 天，不算重！
        expect(mergedStats.totalCheckInDays, 4); // 仍为 4 天，不算重！
        expect(mergedStats.currentMonthCheckedInCount, 4);
        expect(mergedStats.currentMonthMissedCount, 15);
        expect(mergedStats.totalLearnedWordCount, 6);
        expect(mergedStats.totalStudySeconds, 810); // 690 + 120
      },
    );
  });

  group('MonthlyCheckInCalendar widget', () {
    testWidgets('renders current month only, monthly summary, and zero manual check-in button', (
      tester,
    ) async {
      const stats = UserLearningStats(
        currentStreakDays: 3,
        totalCheckInDays: 4,
        totalStudySeconds: 690,
        todayStudySeconds: 240,
        todayWordCount: 3,
        totalLearnedWordCount: 5,
        todayCheckedIn: true,
        todayListeningCompleted: true,
        currentMonthYear: 2026,
        currentMonth: 12,
        currentDayOfMonth: 19,
        currentMonthTotalDays: 31,
        currentMonthCheckedInDays: {10, 17, 18, 19},
        masteredWordCount: 0,
        learningWordCount: 5,
        favoriteWordCount: 2,
        favoriteSentenceCount: 0,
        bookmarkedContentCount: 0,
        totalLogCount: 8,
        last7Days: <DailyStudyPoint>[],
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AzTheme.light(),
          home: const Scaffold(
            body: Center(
              child: SizedBox(
                width: 560,
                child: MonthlyCheckInCalendar(stats: stats),
              ),
            ),
          ),
        ),
      );

      expect(find.text('学习日历 · 2026 年 12 月'), findsOneWidget);
      expect(find.text('本月已打卡 4 天 · 未打卡 15 天'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('31'), findsOneWidget);
      expect(find.textContaining('补卡'), findsNothing);
    });
  });
}
