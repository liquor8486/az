import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../seed/seed_data_loader.dart';
import 'content_db.dart';
import 'user_db.dart';

final contentDbProvider = Provider<ContentDatabase>((ref) {
  final db = ContentDatabase();
  ref.onDispose(db.close);
  return db;
});

final userDbProvider = Provider<UserDatabase>((ref) {
  final db = UserDatabase();
  ref.onDispose(db.close);
  return db;
});

final seedLoaderProvider = Provider<SeedDataLoader>((ref) {
  return SeedDataLoader(ref.watch(contentDbProvider));
});

final contentStatsProvider = FutureProvider<ContentStats>((ref) async {
  final loader = ref.watch(seedLoaderProvider);
  await loader.ensureSeeded();
  final db = ref.watch(contentDbProvider);
  return db.getContentStats();
});

/// 首页「今日精选词卡」数据源（确保种子已初始化后返回全部精选词条）
final featuredWordsProvider = FutureProvider<List<Word>>((ref) async {
  final loader = ref.watch(seedLoaderProvider);
  await loader.ensureSeeded();
  final db = ref.watch(contentDbProvider);
  return db.getAllWords();
});
