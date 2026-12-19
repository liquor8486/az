import '../models/learn_level.dart';
import 'core_rules_levels_data.dart';
import 'phonetics_levels_data.dart';

/// 完整学习闯关目录（1–10 关完整可用，11–14 关目录占位标注「待更新」）
final List<LearnLevel> learningPathCatalog = List<LearnLevel>.unmodifiable([
  ...phoneticsLevelsData,
  ...coreRulesLevelsData,
]);

LearnLevel? findLearnLevelById(String id) {
  for (final level in learningPathCatalog) {
    if (level.id == id) return level;
  }
  return null;
}
