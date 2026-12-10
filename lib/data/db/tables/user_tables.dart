import 'package:drift/drift.dart';

/// 句子与翻译记录表（用户中英互译历史、收藏句与摘抄）
class Sentences extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get sourceText => text()();
  TextColumn get targetText => text()();

  /// 'zh' | 'en' | 'auto'
  TextColumn get sourceLang => text().withDefault(const Constant('auto'))();
  TextColumn get targetLang => text().withDefault(const Constant('en'))();

  /// 'translator' | 'custom' | 'excerpt'
  TextColumn get sourceType => text().withDefault(const Constant('translator'))();

  /// 'deepseek' | 'manual'
  TextColumn get engine => text().withDefault(const Constant('deepseek'))();

  /// 可选句型解析与重点词笔记
  TextColumn get grammarNotes => text().nullable()();
  TextColumn get audioCacheKey => text().nullable()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// 单词学习进度与间隔复习表
class UserWordProgress extends Table {
  IntColumn get wordId => integer()();

  /// 'new' | 'learning' | 'mastered'
  TextColumn get status => text().withDefault(const Constant('new'))();

  /// 0 - 5
  IntColumn get familiarity => integer().withDefault(const Constant(0))();
  IntColumn get reviewCount => integer().withDefault(const Constant(0))();
  IntColumn get wrongCount => integer().withDefault(const Constant(0))();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  TextColumn get personalNote => text().withDefault(const Constant(''))();
  DateTimeColumn get lastReviewedAt => dateTime().nullable()();
  DateTimeColumn get nextReviewAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {wordId};
}

/// 通用学习行为流水（支撑打卡天数、学习时长、慢听训练统计）
class UserLearningLogs extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// 'phonetics' | 'pos' | 'grammar' | 'word' | 'translator' | 'blog' | 'speech' | 'listening'
  TextColumn get moduleType => text()();
  TextColumn get targetId => text()();

  /// 'view' | 'listen' | 'complete' | 'review' | 'translate'
  TextColumn get action => text()();
  IntColumn get durationSec => integer().withDefault(const Constant(0))();
  RealColumn get playbackRate => real().withDefault(const Constant(1.0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// 统一断点续听 / 阅读进度 / 章节完成与收藏状态
class UserProgressStates extends Table {
  TextColumn get moduleType => text()();
  TextColumn get targetId => text()();
  IntColumn get lastPositionMs => integer().withDefault(const Constant(0))();
  RealColumn get lastPlaybackRate => real().withDefault(const Constant(1.0))();
  RealColumn get scrollProgress => real().withDefault(const Constant(0.0))();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  BoolColumn get isBookmarked => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {moduleType, targetId};
}

/// TTS 与在线音频本地缓存索引
class AudioCacheEntries extends Table {
  TextColumn get cacheKey => text()();
  TextColumn get sourceTextHash => text()();
  TextColumn get voiceId => text()();
  TextColumn get localPath => text()();
  IntColumn get fileSizeBytes => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastAccessedAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {cacheKey};
}
