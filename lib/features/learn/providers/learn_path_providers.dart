import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database_providers.dart';
import '../../../data/db/user_db.dart';
import '../data/learning_path_catalog.dart';
import '../models/learn_level.dart';

const String learnLevelModuleType = 'learn_level';

enum LearnLevelStatus {
  /// 已通过过关测验
  completed,

  /// 已解锁（当前可学）
  unlocked,

  /// 尚未解锁（需先通过上一关测验，界面灰显）
  locked,

  /// 后续目录占位（标注「待更新」）
  comingSoon,
}

class LearnLevelNode {
  const LearnLevelNode({
    required this.level,
    required this.status,
    this.bestScoreRatio = 0.0,
  });

  final LearnLevel level;
  final LearnLevelStatus status;
  final double bestScoreRatio;

  bool get isPlayable =>
      status == LearnLevelStatus.completed ||
      status == LearnLevelStatus.unlocked;
}

class LearnPathOverview {
  const LearnPathOverview({
    required this.nodes,
    required this.completedCount,
    required this.playableTotalCount,
    required this.currentNode,
  });

  final List<LearnLevelNode> nodes;
  final int completedCount;
  final int playableTotalCount;
  final LearnLevelNode currentNode;

  LearnLevelNode? nodeById(String id) {
    for (final n in nodes) {
      if (n.level.id == id) return n;
    }
    return null;
  }

  LearnLevelNode? nextPlayableAfter(String levelId) {
    final idx = nodes.indexWhere((n) => n.level.id == levelId);
    if (idx < 0 || idx + 1 >= nodes.length) return null;
    final next = nodes[idx + 1];
    if (next.level.isPlaceholder) return null;
    return next;
  }
}

LearnPathOverview computeLearnPathOverview(
  Map<String, UserProgressState> progressStates,
) {
  final nodes = <LearnLevelNode>[];
  var completedCount = 0;
  var playableTotal = 0;
  var previousCompleted = true;

  for (final level in learningPathCatalog) {
    if (level.isPlaceholder) {
      nodes.add(
        LearnLevelNode(level: level, status: LearnLevelStatus.comingSoon),
      );
      continue;
    }

    playableTotal++;
    final state = progressStates['$learnLevelModuleType:${level.id}'];
    final isCompleted = state?.isCompleted ?? false;
    final bestScore = state?.scrollProgress ?? 0.0;

    final LearnLevelStatus status;
    if (isCompleted) {
      status = LearnLevelStatus.completed;
      completedCount++;
    } else if (previousCompleted) {
      status = LearnLevelStatus.unlocked;
    } else {
      status = LearnLevelStatus.locked;
    }

    nodes.add(
      LearnLevelNode(
        level: level,
        status: status,
        bestScoreRatio: bestScore,
      ),
    );
    previousCompleted = isCompleted;
  }

  final currentNode = nodes.firstWhere(
    (n) => n.status == LearnLevelStatus.unlocked,
    orElse: () => nodes.lastWhere(
      (n) => !n.level.isPlaceholder,
      orElse: () => nodes.first,
    ),
  );

  return LearnPathOverview(
    nodes: nodes,
    completedCount: completedCount,
    playableTotalCount: playableTotal,
    currentNode: currentNode,
  );
}

final learnPathOverviewProvider = Provider<LearnPathOverview>((ref) {
  final statesMap =
      ref.watch(allProgressStatesMapProvider).asData?.value ??
      const <String, UserProgressState>{};
  return computeLearnPathOverview(statesMap);
});

typedef CompleteLearnLevelFn =
    Future<void> Function({
      required LearnLevel level,
      required int correctCount,
      required int totalCount,
    });

final completeLearnLevelProvider = Provider<CompleteLearnLevelFn>((ref) {
  return ({
    required LearnLevel level,
    required int correctCount,
    required int totalCount,
  }) {
    return markLearnLevelCompleted(
      ref.read(userDbProvider),
      level: level,
      correctCount: correctCount,
      totalCount: totalCount,
    );
  };
});

/// 过关测验通过后写入本地 az_user.db（自动支持跨端备份同步），解锁下一关并自动触发当日打卡
/// 注：真实学习时长由 LearnLevelPage 的前台计时器退出时统一结算，此处 durationSec 默认为 0 避免重复计算。
Future<void> markLearnLevelCompleted(
  UserDatabase userDb, {
  required LearnLevel level,
  required int correctCount,
  required int totalCount,
  int durationSec = 0,
}) async {
  final scoreRatio = totalCount > 0
      ? (correctCount / totalCount).clamp(0.0, 1.0)
      : 1.0;
  await userDb.saveProgressState(
    moduleType: learnLevelModuleType,
    targetId: level.id,
    scrollProgress: scoreRatio,
    isCompleted: true,
  );
  await userDb.logLearningEvent(
    moduleType: learnLevelModuleType,
    targetId: level.id,
    action: 'complete',
    durationSec: durationSec,
  );
}
