import 'package:drift/drift.dart';

/// 用户个人资料与可同步偏好设置表（严格不包含 DeepSeek API Key 等本机私密凭据）
@DataClassName('UserProfile')
class UserProfiles extends Table {
  /// 固定单用户同步键 'default'
  TextColumn get syncId => text()();

  TextColumn get nickname => text().withDefault(const Constant('AZ Learner'))();

  /// 'preset' | 'base64'
  TextColumn get avatarType => text().withDefault(const Constant('preset'))();

  /// 内置头像 ID（如 'owl', 'fox', 'rocket'）或缩略图 Base64
  TextColumn get avatarValue => text().withDefault(const Constant('owl'))();

  TextColumn get bio =>
      text().withDefault(const Constant('从 A 到 Z，每天进步一点点。'))();

  IntColumn get dailyGoalMinutes => integer().withDefault(const Constant(20))();

  /// 每日新词目标量（默认 20，可在「我的 → 设置 → 学习」修改）
  IntColumn get dailyNewWordGoal => integer().withDefault(const Constant(20))();

  /// 'system' | 'light' | 'dark'
  TextColumn get themeMode => text().withDefault(const Constant('system'))();

  /// 默认 Edge Neural TTS 音色
  TextColumn get defaultTtsVoice =>
      text().withDefault(const Constant('en-US-JennyNeural'))();

  /// 常规播放默认倍速（0.5 - 2.0）
  RealColumn get defaultPlaybackRate =>
      real().withDefault(const Constant(1.0))();

  /// 缓慢听力默认倍速（0.50 - 0.85）
  RealColumn get slowModeRate => real().withDefault(const Constant(0.70))();

  /// UTC 毫秒时间戳（LWW 冲突裁决依据）
  IntColumn get updatedAt => integer()();

  /// 软删除时间戳（NULL 表示有效）
  IntColumn get deletedAt => integer().nullable()();

  /// 最后修改来源设备 ID
  TextColumn get deviceId => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {syncId};
}

/// 句子与翻译记录表（可同步，UUID v4 主键 + UTC 时间戳 + 软删除）
@DataClassName('Sentence')
class Sentences extends Table {
  TextColumn get syncId => text()();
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
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();

  /// UTC 毫秒时间戳
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get deviceId => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {syncId};
}

/// 单词学习进度与间隔复习表（使用确定性自然键 wordKey，摆脱内容库自增 ID 依赖）
@DataClassName('UserWordProgressData')
class UserWordProgress extends Table {
  /// 确定性同步主键（wordKey 小写，如 'resilient'）
  TextColumn get syncId => text()();
  TextColumn get wordKey => text()();

  /// 'new' | 'learning' | 'mastered'
  TextColumn get status => text().withDefault(const Constant('new'))();

  /// 0 - 5
  IntColumn get familiarity => integer().withDefault(const Constant(0))();
  IntColumn get reviewCount => integer().withDefault(const Constant(0))();
  IntColumn get wrongCount => integer().withDefault(const Constant(0))();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  TextColumn get personalNote => text().withDefault(const Constant(''))();

  /// UTC 毫秒时间戳
  IntColumn get firstLearnedAt => integer().nullable()();
  IntColumn get lastReviewedAt => integer().nullable()();
  IntColumn get nextReviewAt => integer().nullable()();

  /// FSRS-4.5 间隔重复状态（0=new, 1=learning, 2=review, 3=relearning）
  IntColumn get fsrsState => integer().withDefault(const Constant(0))();
  RealColumn get fsrsStability => real().withDefault(const Constant(0.0))();
  RealColumn get fsrsDifficulty => real().withDefault(const Constant(0.0))();
  IntColumn get fsrsElapsedDays => integer().withDefault(const Constant(0))();
  IntColumn get fsrsScheduledDays => integer().withDefault(const Constant(0))();
  IntColumn get fsrsLapses => integer().withDefault(const Constant(0))();

  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get deviceId => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {syncId};
}

/// 通用学习行为流水（可同步，UUID v4 主键天然幂等去重）
@DataClassName('UserLearningLog')
class UserLearningLogs extends Table {
  TextColumn get syncId => text()();

  /// 'phonetics' | 'pos' | 'grammar' | 'word' | 'translator' | 'blog' | 'speech' | 'listening'
  TextColumn get moduleType => text()();
  TextColumn get targetId => text()();

  /// 'view' | 'listen' | 'complete' | 'review' | 'translate' | 'checkin'
  TextColumn get action => text()();
  IntColumn get durationSec => integer().withDefault(const Constant(0))();
  RealColumn get playbackRate => real().withDefault(const Constant(1.0))();

  /// UTC 毫秒时间戳
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get deviceId => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {syncId};
}

/// 统一断点续听 / 阅读进度 / 章节完成与收藏状态（确定性键 '$moduleType:$targetId'）
@DataClassName('UserProgressState')
class UserProgressStates extends Table {
  TextColumn get syncId => text()();
  TextColumn get moduleType => text()();
  TextColumn get targetId => text()();
  IntColumn get lastPositionMs => integer().withDefault(const Constant(0))();
  RealColumn get lastPlaybackRate => real().withDefault(const Constant(1.0))();
  RealColumn get scrollProgress => real().withDefault(const Constant(0.0))();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  BoolColumn get isBookmarked => boolean().withDefault(const Constant(false))();

  /// UTC 毫秒时间戳
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get deviceId => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {syncId};
}

/// 拍照识词合集记录表（照片文件仅存本机私有目录，.azbackup.json 仅同步单词与时间）
@DataClassName('PhotoWordRecord')
class PhotoWords extends Table {
  TextColumn get syncId => text()();
  TextColumn get word => text()();
  TextColumn get phonetic => text().withDefault(const Constant(''))();
  TextColumn get meaningZh => text().withDefault(const Constant(''))();

  /// 本机图片文件名（仅存本机，不进入 .azbackup.json；导入记录为 null 显示占位图）
  TextColumn get localPhotoFileName => text().nullable()();

  /// UTC 毫秒时间戳
  IntColumn get capturedAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get deviceId => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {syncId};
}

/// 本机同步元数据（仅存本机，绝不导出、绝不同步）
class LocalSyncMeta extends Table {
  TextColumn get metaKey => text()();
  TextColumn get metaValue => text()();

  @override
  Set<Column<Object>> get primaryKey => {metaKey};
}

/// TTS 与在线音频本地缓存索引（仅存本机，绝不导出、绝不同步）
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
