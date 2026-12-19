import 'dart:io';

import 'package:az/app/theme/az_theme.dart';
import 'package:az/core/tts/az_tts_service.dart';
import 'package:az/data/db/database_providers.dart';
import 'package:az/data/db/user_db.dart';
import 'package:az/features/learn/data/learning_path_catalog.dart';
import 'package:az/features/learn/models/learn_level.dart';
import 'package:az/features/learn/presentation/learn_level_page.dart';
import 'package:az/features/learn/presentation/learn_path_page.dart';
import 'package:az/features/learn/providers/learn_path_providers.dart';
import 'package:az/features/profile/providers/profile_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _RecordingTtsService implements AzTtsService {
  final List<String> spoken = <String>[];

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
    spoken.add(text);
    return TtsPlayResult(source: TtsSourceKind.offlineSystem, voice: voice);
  }
}

void main() {
  group('Learning path curriculum integrity (10 full levels + 48 IPA + placeholders)', () {
    test('has exact 10 complete levels in required stage order and all 48 unique IPA symbols', () {
      final playable = learningPathCatalog
          .where((l) => !l.isPlaceholder)
          .toList();
      final placeholders = learningPathCatalog
          .where((l) => l.isPlaceholder)
          .toList();

      expect(playable.length, 10);
      expect(placeholders.length, greaterThanOrEqualTo(3));

      // 阶段配比：音标 4 关、拼读 2 关、词性 2 关、句子成分 1 关、时态 1 关
      expect(
        playable.where((l) => l.stage == LearnStage.phonetics).length,
        4,
      );
      expect(playable.where((l) => l.stage == LearnStage.phonics).length, 2);
      expect(playable.where((l) => l.stage == LearnStage.pos).length, 2);
      expect(playable.where((l) => l.stage == LearnStage.sentence).length, 1);
      expect(playable.where((l) => l.stage == LearnStage.tense).length, 1);

      // 完整覆盖 48 个不重复国际音标
      final ipaSymbols = <String>{};
      for (final level in playable.where(
        (l) => l.stage == LearnStage.phonetics,
      )) {
        for (final card in level.phonetics) {
          expect(card.symbol, isNotEmpty);
          expect(card.exampleWord, isNotEmpty);
          expect(card.tip, isNotEmpty);
          expect(ipaSymbols.add(card.symbol), isTrue);
        }
      }
      expect(ipaSymbols.length, 48);

      // 每关均有讲解 + 选择/填空小练习 + 过关测验
      for (final level in playable) {
        expect(level.intro, isNotEmpty);
        expect(level.practiceQuestions.length, greaterThanOrEqualTo(3));
        expect(level.quizQuestions.length, greaterThanOrEqualTo(3));
        expect(
          level.practiceQuestions.any((q) => q.type == LearnQuestionType.choice),
          isTrue,
        );
        expect(
          level.practiceQuestions.any(
            (q) => q.type == LearnQuestionType.fillBlank,
          ),
          isTrue,
        );
      }
    });
  });

  group('Learning path disk SQLite persistence across restart', () {
    test('passing level 1 unlocks level 2 and persists across DB reopen', () async {
      final tempDir = await Directory.systemTemp.createTemp('az_learn_persist_');
      final dbFile = File('${tempDir.path}${Platform.pathSeparator}az_user.db');

      try {
        // 首次启动：仅第 1 关解锁，2–10 关未解锁
        final db1 = UserDatabase.forTesting(NativeDatabase(dbFile));
        final initialStates = await db1.watchAllProgressStates().first;
        final initialOverview = computeLearnPathOverview({
          for (final s in initialStates) s.syncId: s,
        });
        expect(initialOverview.completedCount, 0);
        expect(initialOverview.currentNode.level.order, 1);
        expect(initialOverview.nodes[0].status, LearnLevelStatus.unlocked);
        expect(initialOverview.nodes[1].status, LearnLevelStatus.locked);

        // 通过第 1 关过关测验
        await markLearnLevelCompleted(
          db1,
          level: learningPathCatalog.first,
          correctCount: 3,
          totalCount: 3,
        );
        await db1.close();

        // 模拟杀掉应用后重新打开同一个本地数据库
        final db2 = UserDatabase.forTesting(NativeDatabase(dbFile));
        final reopenedStates = await db2.watchAllProgressStates().first;
        final reopenedOverview = computeLearnPathOverview({
          for (final s in reopenedStates) s.syncId: s,
        });
        expect(reopenedOverview.completedCount, 1);
        expect(reopenedOverview.nodes[0].status, LearnLevelStatus.completed);
        expect(reopenedOverview.nodes[1].status, LearnLevelStatus.unlocked);
        expect(reopenedOverview.nodes[2].status, LearnLevelStatus.locked);
        expect(reopenedOverview.currentNode.level.order, 2);

        await db2.close();
      } finally {
        await tempDir.delete(recursive: true);
      }
    });
  });

  group('LearnPathPage and LearnLevelPage widget flows', () {
    testWidgets(
      'renders path overview, TTS tap-to-read on IPA cards, practice feedback and quiz unlock',
      (tester) async {
        final tts = _RecordingTtsService();
        String? completedLevelId;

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

        await tester.binding.setSurfaceSize(const Size(1280, 900));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final overrides = [
          allProgressStatesMapProvider.overrideWith(
            (_) => Stream.value(const <String, UserProgressState>{}),
          ),
          completeLearnLevelProvider.overrideWithValue(({
            required LearnLevel level,
            required int correctCount,
            required int totalCount,
          }) async {
            completedLevelId = level.id;
          }),
          userProfileProvider.overrideWith((_) => Stream.value(profile)),
          azTtsServiceProvider.overrideWithValue(tts),
          recordStudyDurationProvider.overrideWithValue(({
            required String moduleType,
            required String targetId,
            required int durationSec,
          }) async {}),
        ];

        // 1. 路径总览页
        await tester.pumpWidget(
          ProviderScope(
            overrides: overrides,
            child: MaterialApp(
              theme: AzTheme.light(),
              home: const Scaffold(body: LearnPathPage()),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(find.text('已通关 0 / 10 关'), findsOneWidget);
        expect(find.textContaining('当前关卡'), findsOneWidget);
        expect(find.text('未解锁'), findsWidgets);

        // 2. 进入第 1 关讲解页并点击音标点读
        await tester.pumpWidget(
          ProviderScope(
            overrides: overrides,
            child: MaterialApp(
              theme: AzTheme.light(),
              home: const Scaffold(
                body: LearnLevelPage(levelId: 'level-01-monophthongs'),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(find.text('/iː/'), findsOneWidget);
        await tester.tap(find.text('/iː/'));
        await tester.pump();
        expect(tts.spoken, contains('see'));

        // 3. 切换到过关测验并答对 3 题解锁第 2 关
        await tester.tap(find.text('3. 过关测验'));
        await tester.pump();

        await tester.tap(find.text('把音拉长'));
        await tester.pump();
        await tester.tap(find.text('cat'));
        await tester.pump();
        await tester.enterText(find.byType(TextField).first, 'e');
        await tester.pump();

        await tester.tap(find.textContaining('提交过关测验'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(completedLevelId, 'level-01-monophthongs');
        expect(find.textContaining('恭喜过关'), findsOneWidget);
        expect(find.textContaining('8 个双元音'), findsOneWidget);
      },
    );
  });
}
