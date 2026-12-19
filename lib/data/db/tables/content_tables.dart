import 'package:drift/drift.dart';

/// 字母与国际音标（26 字母 + 48 国际音标）
class PhoneticItems extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// 'letter' | 'vowel' | 'consonant'
  TextColumn get category => text()();

  /// 如 'A', '/iː/', '/æ/'
  TextColumn get symbol => text().unique()();

  /// 名称或分组说明，如 '长元音' / '清辅音' / '元音字母'
  TextColumn get name => text()();

  /// 音标或读音标注，如 '/eɪ/'
  TextColumn get ipaGuide => text().withDefault(const Constant(''))();

  /// 口型与发音要领
  TextColumn get articulationTip => text().withDefault(const Constant(''))();

  /// 静态音频路径（为空时走 Edge Neural TTS）
  TextColumn get audioAsset => text().nullable()();

  /// JSON 数组: [{"word":"apple","ipa":"/ˈæp.əl/","cn":"苹果"}]
  TextColumn get examplesJson => text().withDefault(const Constant('[]'))();

  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

/// 词性（名词、动词、be动词、形容词、副词、代词、介词、连词、冠词等）
class PartsOfSpeech extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// 如 'noun', 'verb', 'be_verb', 'adjective'
  TextColumn get code => text().unique()();

  TextColumn get nameEn => text()();
  TextColumn get nameCn => text()();
  TextColumn get summary => text()();
  TextColumn get rulesMd => text()();

  /// JSON 数组: [{"en":"...","cn":"...","note":"..."}]
  TextColumn get examplesJson => text().withDefault(const Constant('[]'))();

  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

/// 语法主题与章节（支持两级目录 parentId）
class GrammarChapters extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get slug => text().unique()();
  IntColumn get parentId => integer().nullable()();
  TextColumn get title => text()();

  /// 'A1' | 'A2' | 'B1' | 'B2' | 'C1'
  TextColumn get level => text().withDefault(const Constant('A1'))();
  TextColumn get summary => text()();
  TextColumn get contentMd => text()();

  /// JSON 数组: [{"en":"...","cn":"...","highlight":"..."}]
  TextColumn get examplesJson => text().withDefault(const Constant('[]'))();

  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

/// 单词主表（离线词库内容，随词库版本升级；用户学习进度独立存于 az_user.db）
class Words extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get word => text().unique()();

  /// 标准音标（如 /ɪɡˈzɑːmpl/）
  TextColumn get phonetic => text().withDefault(const Constant(''))();
  TextColumn get phoneticUs => text().withDefault(const Constant(''))();
  TextColumn get phoneticUk => text().withDefault(const Constant(''))();

  /// 词性展示串（如 "n. / v."）
  TextColumn get partOfSpeech => text().withDefault(const Constant(''))();

  /// JSON 数组: ["n.", "v."]
  TextColumn get posTagsJson => text().withDefault(const Constant('[]'))();

  /// 英文释义（可选）
  TextColumn get enDefinition => text().withDefault(const Constant(''))();

  /// 中文释义
  TextColumn get cnDefinition => text()();

  /// 四六级/考试标记，如 'CET4' | 'CET6' | 'CET4/CET6'
  TextColumn get examTags => text().withDefault(const Constant(''))();

  /// 例句英文（第 2 步留空，第 3 步补充）
  TextColumn get exampleEn => text().withDefault(const Constant(''))();

  /// 例句中文（第 2 步留空，第 3 步补充）
  TextColumn get exampleZh => text().withDefault(const Constant(''))();

  /// 趣味记忆法（第 2 步留空，第 3 步补充）
  TextColumn get funMnemonic => text().withDefault(const Constant(''))();

  /// 记忆技巧（第 2 步留空，第 3 步补充）
  TextColumn get memoryTips => text().withDefault(const Constant(''))();

  /// 难度/词书标签（兼容既有读取方，与 examTags 保持同步）
  TextColumn get level => text().withDefault(const Constant('CET4'))();
  IntColumn get frequencyRank => integer().withDefault(const Constant(9999))();

  /// 所属词库版本号（如 '2026.12.1'）
  TextColumn get lexiconVersion => text().withDefault(const Constant(''))();

  TextColumn get audioUsUrl => text().nullable()();
  TextColumn get audioUkUrl => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// 单词例句表
class WordExamples extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get wordId =>
      integer().references(Words, #id, onDelete: KeyAction.cascade)();
  TextColumn get enSentence => text()();
  TextColumn get cnTranslation => text()();
  TextColumn get audioUrl => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

/// 著名英语演讲主表
@DataClassName('Speech')
class Speeches extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get slug => text().unique()();
  TextColumn get titleEn => text()();
  TextColumn get titleCn => text()();
  TextColumn get speaker => text()();
  IntColumn get speechYear => integer().nullable()();
  TextColumn get difficulty => text().withDefault(const Constant('B1'))();
  TextColumn get summaryCn => text()();
  TextColumn get coverAsset => text().nullable()();
  TextColumn get audioUrl => text().nullable()();
  TextColumn get localAudioPath => text().nullable()();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

/// 演讲逐句时间轴表（支持原文/译文对照、高亮跟随、点击跳转、慢速单句循环）
class SpeechSegments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get speechId =>
      integer().references(Speeches, #id, onDelete: KeyAction.cascade)();
  IntColumn get seqNo => integer()();
  IntColumn get startMs => integer().withDefault(const Constant(0))();
  IntColumn get endMs => integer().withDefault(const Constant(0))();
  TextColumn get enText => text()();
  TextColumn get cnText => text()();
}

/// 英语学习博客文章表
class BlogPosts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get slug => text().unique()();
  TextColumn get title => text()();
  TextColumn get subtitle => text().withDefault(const Constant(''))();
  TextColumn get category => text().withDefault(const Constant('学习方法'))();
  TextColumn get difficulty => text().withDefault(const Constant('B1'))();

  /// JSON 数组: ["听力", "发音"]
  TextColumn get tagsJson => text().withDefault(const Constant('[]'))();
  TextColumn get coverAsset => text().nullable()();
  TextColumn get contentMd => text()();
  IntColumn get wordCount => integer().withDefault(const Constant(0))();
  IntColumn get readingMinutes => integer().withDefault(const Constant(3))();
  TextColumn get audioUrl => text().nullable()();
  DateTimeColumn get publishedAt =>
      dateTime().withDefault(currentDateAndTime)();
}

/// 内容库元数据（记录种子版本与导入包版本）
class ContentMeta extends Table {
  TextColumn get metaKey => text()();
  TextColumn get metaValue => text()();

  @override
  Set<Column<Object>> get primaryKey => {metaKey};
}
