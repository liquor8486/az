import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/db/database_providers.dart';
import '../../../data/db/user_db.dart';

class PresetAvatarOption {
  const PresetAvatarOption({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color color;
}

const List<PresetAvatarOption> azPresetAvatars = [
  PresetAvatarOption(
    id: 'owl',
    label: '学霸猫头鹰',
    icon: Icons.school_rounded,
    color: Color(0xFF2B59C3),
  ),
  PresetAvatarOption(
    id: 'headphones',
    label: '精听达人',
    icon: Icons.headphones_rounded,
    color: Color(0xFF0D9488),
  ),
  PresetAvatarOption(
    id: 'rocket',
    label: '词海火箭',
    icon: Icons.rocket_launch_rounded,
    color: Color(0xFF7C3AED),
  ),
  PresetAvatarOption(
    id: 'book',
    label: '阅读旅人',
    icon: Icons.auto_stories_rounded,
    color: Color(0xFFD97706),
  ),
  PresetAvatarOption(
    id: 'mic',
    label: '演讲之星',
    icon: Icons.mic_rounded,
    color: Color(0xFFDC2626),
  ),
  PresetAvatarOption(
    id: 'spark',
    label: '灵感火花',
    icon: Icons.auto_awesome_rounded,
    color: Color(0xFF0284C7),
  ),
  PresetAvatarOption(
    id: 'globe',
    label: '环球视野',
    icon: Icons.public_rounded,
    color: Color(0xFF059669),
  ),
  PresetAvatarOption(
    id: 'coffee',
    label: '晨读咖啡',
    icon: Icons.local_cafe_rounded,
    color: Color(0xFF92400E),
  ),
];

PresetAvatarOption resolvePresetAvatar(String id) {
  return azPresetAvatars.firstWhere(
    (a) => a.id == id,
    orElse: () => azPresetAvatars.first,
  );
}

class LocalSyncMetaInfo {
  const LocalSyncMetaInfo({
    required this.deviceId,
    this.lastExportAtMs,
    this.lastImportAtMs,
  });

  final String deviceId;
  final int? lastExportAtMs;
  final int? lastImportAtMs;
}

final userProfileProvider = StreamProvider<UserProfile>((ref) {
  return ref.watch(userDbProvider).watchProfile();
});

final userLearningStatsProvider = StreamProvider<UserLearningStats>((ref) {
  return ref.watch(userDbProvider).watchUserStats();
});

final favoriteWordsProvider = StreamProvider<List<UserWordProgressData>>((ref) {
  return ref.watch(userDbProvider).watchFavoriteWords();
});

final favoriteSentencesProvider = StreamProvider<List<Sentence>>((ref) {
  return ref
      .watch(userDbProvider)
      .watchRecentSentences(limit: 100, favoritesOnly: true);
});

final bookmarkedStatesProvider = StreamProvider<List<UserProgressState>>((ref) {
  return ref.watch(userDbProvider).watchBookmarkedStates();
});

final recentLearningLogsProvider = StreamProvider<List<UserLearningLog>>((ref) {
  return ref.watch(userDbProvider).watchRecentLearningLogs(limit: 50);
});

final localSyncMetaProvider = FutureProvider<LocalSyncMetaInfo>((ref) async {
  final db = ref.watch(userDbProvider);
  final deviceId = await db.getOrCreateDeviceId();
  final lastExport = int.tryParse((await db.getLocalMeta('last_export_at')) ?? '');
  final lastImport = int.tryParse((await db.getLocalMeta('last_import_at')) ?? '');
  return LocalSyncMetaInfo(
    deviceId: deviceId,
    lastExportAtMs: lastExport,
    lastImportAtMs: lastImport,
  );
});
