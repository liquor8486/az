// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_db.dart';

// ignore_for_file: type=lint
class $SentencesTable extends Sentences
    with TableInfo<$SentencesTable, Sentence> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SentencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sourceTextMeta = const VerificationMeta(
    'sourceText',
  );
  @override
  late final GeneratedColumn<String> sourceText = GeneratedColumn<String>(
    'source_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetTextMeta = const VerificationMeta(
    'targetText',
  );
  @override
  late final GeneratedColumn<String> targetText = GeneratedColumn<String>(
    'target_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceLangMeta = const VerificationMeta(
    'sourceLang',
  );
  @override
  late final GeneratedColumn<String> sourceLang = GeneratedColumn<String>(
    'source_lang',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('auto'),
  );
  static const VerificationMeta _targetLangMeta = const VerificationMeta(
    'targetLang',
  );
  @override
  late final GeneratedColumn<String> targetLang = GeneratedColumn<String>(
    'target_lang',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('en'),
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('translator'),
  );
  static const VerificationMeta _engineMeta = const VerificationMeta('engine');
  @override
  late final GeneratedColumn<String> engine = GeneratedColumn<String>(
    'engine',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('deepseek'),
  );
  static const VerificationMeta _grammarNotesMeta = const VerificationMeta(
    'grammarNotes',
  );
  @override
  late final GeneratedColumn<String> grammarNotes = GeneratedColumn<String>(
    'grammar_notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioCacheKeyMeta = const VerificationMeta(
    'audioCacheKey',
  );
  @override
  late final GeneratedColumn<String> audioCacheKey = GeneratedColumn<String>(
    'audio_cache_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceText,
    targetText,
    sourceLang,
    targetLang,
    sourceType,
    engine,
    grammarNotes,
    audioCacheKey,
    isFavorite,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sentences';
  @override
  VerificationContext validateIntegrity(
    Insertable<Sentence> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source_text')) {
      context.handle(
        _sourceTextMeta,
        sourceText.isAcceptableOrUnknown(data['source_text']!, _sourceTextMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTextMeta);
    }
    if (data.containsKey('target_text')) {
      context.handle(
        _targetTextMeta,
        targetText.isAcceptableOrUnknown(data['target_text']!, _targetTextMeta),
      );
    } else if (isInserting) {
      context.missing(_targetTextMeta);
    }
    if (data.containsKey('source_lang')) {
      context.handle(
        _sourceLangMeta,
        sourceLang.isAcceptableOrUnknown(data['source_lang']!, _sourceLangMeta),
      );
    }
    if (data.containsKey('target_lang')) {
      context.handle(
        _targetLangMeta,
        targetLang.isAcceptableOrUnknown(data['target_lang']!, _targetLangMeta),
      );
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    }
    if (data.containsKey('engine')) {
      context.handle(
        _engineMeta,
        engine.isAcceptableOrUnknown(data['engine']!, _engineMeta),
      );
    }
    if (data.containsKey('grammar_notes')) {
      context.handle(
        _grammarNotesMeta,
        grammarNotes.isAcceptableOrUnknown(
          data['grammar_notes']!,
          _grammarNotesMeta,
        ),
      );
    }
    if (data.containsKey('audio_cache_key')) {
      context.handle(
        _audioCacheKeyMeta,
        audioCacheKey.isAcceptableOrUnknown(
          data['audio_cache_key']!,
          _audioCacheKeyMeta,
        ),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Sentence map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Sentence(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sourceText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_text'],
      )!,
      targetText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_text'],
      )!,
      sourceLang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_lang'],
      )!,
      targetLang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_lang'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      engine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}engine'],
      )!,
      grammarNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grammar_notes'],
      ),
      audioCacheKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_cache_key'],
      ),
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SentencesTable createAlias(String alias) {
    return $SentencesTable(attachedDatabase, alias);
  }
}

class Sentence extends DataClass implements Insertable<Sentence> {
  final int id;
  final String sourceText;
  final String targetText;

  /// 'zh' | 'en' | 'auto'
  final String sourceLang;
  final String targetLang;

  /// 'translator' | 'custom' | 'excerpt'
  final String sourceType;

  /// 'deepseek' | 'manual'
  final String engine;

  /// 可选句型解析与重点词笔记
  final String? grammarNotes;
  final String? audioCacheKey;
  final bool isFavorite;
  final DateTime createdAt;
  const Sentence({
    required this.id,
    required this.sourceText,
    required this.targetText,
    required this.sourceLang,
    required this.targetLang,
    required this.sourceType,
    required this.engine,
    this.grammarNotes,
    this.audioCacheKey,
    required this.isFavorite,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source_text'] = Variable<String>(sourceText);
    map['target_text'] = Variable<String>(targetText);
    map['source_lang'] = Variable<String>(sourceLang);
    map['target_lang'] = Variable<String>(targetLang);
    map['source_type'] = Variable<String>(sourceType);
    map['engine'] = Variable<String>(engine);
    if (!nullToAbsent || grammarNotes != null) {
      map['grammar_notes'] = Variable<String>(grammarNotes);
    }
    if (!nullToAbsent || audioCacheKey != null) {
      map['audio_cache_key'] = Variable<String>(audioCacheKey);
    }
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SentencesCompanion toCompanion(bool nullToAbsent) {
    return SentencesCompanion(
      id: Value(id),
      sourceText: Value(sourceText),
      targetText: Value(targetText),
      sourceLang: Value(sourceLang),
      targetLang: Value(targetLang),
      sourceType: Value(sourceType),
      engine: Value(engine),
      grammarNotes: grammarNotes == null && nullToAbsent
          ? const Value.absent()
          : Value(grammarNotes),
      audioCacheKey: audioCacheKey == null && nullToAbsent
          ? const Value.absent()
          : Value(audioCacheKey),
      isFavorite: Value(isFavorite),
      createdAt: Value(createdAt),
    );
  }

  factory Sentence.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Sentence(
      id: serializer.fromJson<int>(json['id']),
      sourceText: serializer.fromJson<String>(json['sourceText']),
      targetText: serializer.fromJson<String>(json['targetText']),
      sourceLang: serializer.fromJson<String>(json['sourceLang']),
      targetLang: serializer.fromJson<String>(json['targetLang']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      engine: serializer.fromJson<String>(json['engine']),
      grammarNotes: serializer.fromJson<String?>(json['grammarNotes']),
      audioCacheKey: serializer.fromJson<String?>(json['audioCacheKey']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sourceText': serializer.toJson<String>(sourceText),
      'targetText': serializer.toJson<String>(targetText),
      'sourceLang': serializer.toJson<String>(sourceLang),
      'targetLang': serializer.toJson<String>(targetLang),
      'sourceType': serializer.toJson<String>(sourceType),
      'engine': serializer.toJson<String>(engine),
      'grammarNotes': serializer.toJson<String?>(grammarNotes),
      'audioCacheKey': serializer.toJson<String?>(audioCacheKey),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Sentence copyWith({
    int? id,
    String? sourceText,
    String? targetText,
    String? sourceLang,
    String? targetLang,
    String? sourceType,
    String? engine,
    Value<String?> grammarNotes = const Value.absent(),
    Value<String?> audioCacheKey = const Value.absent(),
    bool? isFavorite,
    DateTime? createdAt,
  }) => Sentence(
    id: id ?? this.id,
    sourceText: sourceText ?? this.sourceText,
    targetText: targetText ?? this.targetText,
    sourceLang: sourceLang ?? this.sourceLang,
    targetLang: targetLang ?? this.targetLang,
    sourceType: sourceType ?? this.sourceType,
    engine: engine ?? this.engine,
    grammarNotes: grammarNotes.present ? grammarNotes.value : this.grammarNotes,
    audioCacheKey: audioCacheKey.present
        ? audioCacheKey.value
        : this.audioCacheKey,
    isFavorite: isFavorite ?? this.isFavorite,
    createdAt: createdAt ?? this.createdAt,
  );
  Sentence copyWithCompanion(SentencesCompanion data) {
    return Sentence(
      id: data.id.present ? data.id.value : this.id,
      sourceText: data.sourceText.present
          ? data.sourceText.value
          : this.sourceText,
      targetText: data.targetText.present
          ? data.targetText.value
          : this.targetText,
      sourceLang: data.sourceLang.present
          ? data.sourceLang.value
          : this.sourceLang,
      targetLang: data.targetLang.present
          ? data.targetLang.value
          : this.targetLang,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      engine: data.engine.present ? data.engine.value : this.engine,
      grammarNotes: data.grammarNotes.present
          ? data.grammarNotes.value
          : this.grammarNotes,
      audioCacheKey: data.audioCacheKey.present
          ? data.audioCacheKey.value
          : this.audioCacheKey,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Sentence(')
          ..write('id: $id, ')
          ..write('sourceText: $sourceText, ')
          ..write('targetText: $targetText, ')
          ..write('sourceLang: $sourceLang, ')
          ..write('targetLang: $targetLang, ')
          ..write('sourceType: $sourceType, ')
          ..write('engine: $engine, ')
          ..write('grammarNotes: $grammarNotes, ')
          ..write('audioCacheKey: $audioCacheKey, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourceText,
    targetText,
    sourceLang,
    targetLang,
    sourceType,
    engine,
    grammarNotes,
    audioCacheKey,
    isFavorite,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sentence &&
          other.id == this.id &&
          other.sourceText == this.sourceText &&
          other.targetText == this.targetText &&
          other.sourceLang == this.sourceLang &&
          other.targetLang == this.targetLang &&
          other.sourceType == this.sourceType &&
          other.engine == this.engine &&
          other.grammarNotes == this.grammarNotes &&
          other.audioCacheKey == this.audioCacheKey &&
          other.isFavorite == this.isFavorite &&
          other.createdAt == this.createdAt);
}

class SentencesCompanion extends UpdateCompanion<Sentence> {
  final Value<int> id;
  final Value<String> sourceText;
  final Value<String> targetText;
  final Value<String> sourceLang;
  final Value<String> targetLang;
  final Value<String> sourceType;
  final Value<String> engine;
  final Value<String?> grammarNotes;
  final Value<String?> audioCacheKey;
  final Value<bool> isFavorite;
  final Value<DateTime> createdAt;
  const SentencesCompanion({
    this.id = const Value.absent(),
    this.sourceText = const Value.absent(),
    this.targetText = const Value.absent(),
    this.sourceLang = const Value.absent(),
    this.targetLang = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.engine = const Value.absent(),
    this.grammarNotes = const Value.absent(),
    this.audioCacheKey = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SentencesCompanion.insert({
    this.id = const Value.absent(),
    required String sourceText,
    required String targetText,
    this.sourceLang = const Value.absent(),
    this.targetLang = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.engine = const Value.absent(),
    this.grammarNotes = const Value.absent(),
    this.audioCacheKey = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : sourceText = Value(sourceText),
       targetText = Value(targetText);
  static Insertable<Sentence> custom({
    Expression<int>? id,
    Expression<String>? sourceText,
    Expression<String>? targetText,
    Expression<String>? sourceLang,
    Expression<String>? targetLang,
    Expression<String>? sourceType,
    Expression<String>? engine,
    Expression<String>? grammarNotes,
    Expression<String>? audioCacheKey,
    Expression<bool>? isFavorite,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceText != null) 'source_text': sourceText,
      if (targetText != null) 'target_text': targetText,
      if (sourceLang != null) 'source_lang': sourceLang,
      if (targetLang != null) 'target_lang': targetLang,
      if (sourceType != null) 'source_type': sourceType,
      if (engine != null) 'engine': engine,
      if (grammarNotes != null) 'grammar_notes': grammarNotes,
      if (audioCacheKey != null) 'audio_cache_key': audioCacheKey,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SentencesCompanion copyWith({
    Value<int>? id,
    Value<String>? sourceText,
    Value<String>? targetText,
    Value<String>? sourceLang,
    Value<String>? targetLang,
    Value<String>? sourceType,
    Value<String>? engine,
    Value<String?>? grammarNotes,
    Value<String?>? audioCacheKey,
    Value<bool>? isFavorite,
    Value<DateTime>? createdAt,
  }) {
    return SentencesCompanion(
      id: id ?? this.id,
      sourceText: sourceText ?? this.sourceText,
      targetText: targetText ?? this.targetText,
      sourceLang: sourceLang ?? this.sourceLang,
      targetLang: targetLang ?? this.targetLang,
      sourceType: sourceType ?? this.sourceType,
      engine: engine ?? this.engine,
      grammarNotes: grammarNotes ?? this.grammarNotes,
      audioCacheKey: audioCacheKey ?? this.audioCacheKey,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sourceText.present) {
      map['source_text'] = Variable<String>(sourceText.value);
    }
    if (targetText.present) {
      map['target_text'] = Variable<String>(targetText.value);
    }
    if (sourceLang.present) {
      map['source_lang'] = Variable<String>(sourceLang.value);
    }
    if (targetLang.present) {
      map['target_lang'] = Variable<String>(targetLang.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (engine.present) {
      map['engine'] = Variable<String>(engine.value);
    }
    if (grammarNotes.present) {
      map['grammar_notes'] = Variable<String>(grammarNotes.value);
    }
    if (audioCacheKey.present) {
      map['audio_cache_key'] = Variable<String>(audioCacheKey.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SentencesCompanion(')
          ..write('id: $id, ')
          ..write('sourceText: $sourceText, ')
          ..write('targetText: $targetText, ')
          ..write('sourceLang: $sourceLang, ')
          ..write('targetLang: $targetLang, ')
          ..write('sourceType: $sourceType, ')
          ..write('engine: $engine, ')
          ..write('grammarNotes: $grammarNotes, ')
          ..write('audioCacheKey: $audioCacheKey, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $UserWordProgressTable extends UserWordProgress
    with TableInfo<$UserWordProgressTable, UserWordProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserWordProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<int> wordId = GeneratedColumn<int>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('new'),
  );
  static const VerificationMeta _familiarityMeta = const VerificationMeta(
    'familiarity',
  );
  @override
  late final GeneratedColumn<int> familiarity = GeneratedColumn<int>(
    'familiarity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _reviewCountMeta = const VerificationMeta(
    'reviewCount',
  );
  @override
  late final GeneratedColumn<int> reviewCount = GeneratedColumn<int>(
    'review_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _wrongCountMeta = const VerificationMeta(
    'wrongCount',
  );
  @override
  late final GeneratedColumn<int> wrongCount = GeneratedColumn<int>(
    'wrong_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _personalNoteMeta = const VerificationMeta(
    'personalNote',
  );
  @override
  late final GeneratedColumn<String> personalNote = GeneratedColumn<String>(
    'personal_note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _lastReviewedAtMeta = const VerificationMeta(
    'lastReviewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastReviewedAt =
      GeneratedColumn<DateTime>(
        'last_reviewed_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _nextReviewAtMeta = const VerificationMeta(
    'nextReviewAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextReviewAt = GeneratedColumn<DateTime>(
    'next_review_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    wordId,
    status,
    familiarity,
    reviewCount,
    wrongCount,
    isFavorite,
    personalNote,
    lastReviewedAt,
    nextReviewAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_word_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserWordProgressData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('familiarity')) {
      context.handle(
        _familiarityMeta,
        familiarity.isAcceptableOrUnknown(
          data['familiarity']!,
          _familiarityMeta,
        ),
      );
    }
    if (data.containsKey('review_count')) {
      context.handle(
        _reviewCountMeta,
        reviewCount.isAcceptableOrUnknown(
          data['review_count']!,
          _reviewCountMeta,
        ),
      );
    }
    if (data.containsKey('wrong_count')) {
      context.handle(
        _wrongCountMeta,
        wrongCount.isAcceptableOrUnknown(data['wrong_count']!, _wrongCountMeta),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('personal_note')) {
      context.handle(
        _personalNoteMeta,
        personalNote.isAcceptableOrUnknown(
          data['personal_note']!,
          _personalNoteMeta,
        ),
      );
    }
    if (data.containsKey('last_reviewed_at')) {
      context.handle(
        _lastReviewedAtMeta,
        lastReviewedAt.isAcceptableOrUnknown(
          data['last_reviewed_at']!,
          _lastReviewedAtMeta,
        ),
      );
    }
    if (data.containsKey('next_review_at')) {
      context.handle(
        _nextReviewAtMeta,
        nextReviewAt.isAcceptableOrUnknown(
          data['next_review_at']!,
          _nextReviewAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {wordId};
  @override
  UserWordProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserWordProgressData(
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      familiarity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}familiarity'],
      )!,
      reviewCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}review_count'],
      )!,
      wrongCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wrong_count'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      personalNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}personal_note'],
      )!,
      lastReviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_reviewed_at'],
      ),
      nextReviewAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_review_at'],
      ),
    );
  }

  @override
  $UserWordProgressTable createAlias(String alias) {
    return $UserWordProgressTable(attachedDatabase, alias);
  }
}

class UserWordProgressData extends DataClass
    implements Insertable<UserWordProgressData> {
  final int wordId;

  /// 'new' | 'learning' | 'mastered'
  final String status;

  /// 0 - 5
  final int familiarity;
  final int reviewCount;
  final int wrongCount;
  final bool isFavorite;
  final String personalNote;
  final DateTime? lastReviewedAt;
  final DateTime? nextReviewAt;
  const UserWordProgressData({
    required this.wordId,
    required this.status,
    required this.familiarity,
    required this.reviewCount,
    required this.wrongCount,
    required this.isFavorite,
    required this.personalNote,
    this.lastReviewedAt,
    this.nextReviewAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['word_id'] = Variable<int>(wordId);
    map['status'] = Variable<String>(status);
    map['familiarity'] = Variable<int>(familiarity);
    map['review_count'] = Variable<int>(reviewCount);
    map['wrong_count'] = Variable<int>(wrongCount);
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['personal_note'] = Variable<String>(personalNote);
    if (!nullToAbsent || lastReviewedAt != null) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt);
    }
    if (!nullToAbsent || nextReviewAt != null) {
      map['next_review_at'] = Variable<DateTime>(nextReviewAt);
    }
    return map;
  }

  UserWordProgressCompanion toCompanion(bool nullToAbsent) {
    return UserWordProgressCompanion(
      wordId: Value(wordId),
      status: Value(status),
      familiarity: Value(familiarity),
      reviewCount: Value(reviewCount),
      wrongCount: Value(wrongCount),
      isFavorite: Value(isFavorite),
      personalNote: Value(personalNote),
      lastReviewedAt: lastReviewedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewedAt),
      nextReviewAt: nextReviewAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextReviewAt),
    );
  }

  factory UserWordProgressData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserWordProgressData(
      wordId: serializer.fromJson<int>(json['wordId']),
      status: serializer.fromJson<String>(json['status']),
      familiarity: serializer.fromJson<int>(json['familiarity']),
      reviewCount: serializer.fromJson<int>(json['reviewCount']),
      wrongCount: serializer.fromJson<int>(json['wrongCount']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      personalNote: serializer.fromJson<String>(json['personalNote']),
      lastReviewedAt: serializer.fromJson<DateTime?>(json['lastReviewedAt']),
      nextReviewAt: serializer.fromJson<DateTime?>(json['nextReviewAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'wordId': serializer.toJson<int>(wordId),
      'status': serializer.toJson<String>(status),
      'familiarity': serializer.toJson<int>(familiarity),
      'reviewCount': serializer.toJson<int>(reviewCount),
      'wrongCount': serializer.toJson<int>(wrongCount),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'personalNote': serializer.toJson<String>(personalNote),
      'lastReviewedAt': serializer.toJson<DateTime?>(lastReviewedAt),
      'nextReviewAt': serializer.toJson<DateTime?>(nextReviewAt),
    };
  }

  UserWordProgressData copyWith({
    int? wordId,
    String? status,
    int? familiarity,
    int? reviewCount,
    int? wrongCount,
    bool? isFavorite,
    String? personalNote,
    Value<DateTime?> lastReviewedAt = const Value.absent(),
    Value<DateTime?> nextReviewAt = const Value.absent(),
  }) => UserWordProgressData(
    wordId: wordId ?? this.wordId,
    status: status ?? this.status,
    familiarity: familiarity ?? this.familiarity,
    reviewCount: reviewCount ?? this.reviewCount,
    wrongCount: wrongCount ?? this.wrongCount,
    isFavorite: isFavorite ?? this.isFavorite,
    personalNote: personalNote ?? this.personalNote,
    lastReviewedAt: lastReviewedAt.present
        ? lastReviewedAt.value
        : this.lastReviewedAt,
    nextReviewAt: nextReviewAt.present ? nextReviewAt.value : this.nextReviewAt,
  );
  UserWordProgressData copyWithCompanion(UserWordProgressCompanion data) {
    return UserWordProgressData(
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      status: data.status.present ? data.status.value : this.status,
      familiarity: data.familiarity.present
          ? data.familiarity.value
          : this.familiarity,
      reviewCount: data.reviewCount.present
          ? data.reviewCount.value
          : this.reviewCount,
      wrongCount: data.wrongCount.present
          ? data.wrongCount.value
          : this.wrongCount,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      personalNote: data.personalNote.present
          ? data.personalNote.value
          : this.personalNote,
      lastReviewedAt: data.lastReviewedAt.present
          ? data.lastReviewedAt.value
          : this.lastReviewedAt,
      nextReviewAt: data.nextReviewAt.present
          ? data.nextReviewAt.value
          : this.nextReviewAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserWordProgressData(')
          ..write('wordId: $wordId, ')
          ..write('status: $status, ')
          ..write('familiarity: $familiarity, ')
          ..write('reviewCount: $reviewCount, ')
          ..write('wrongCount: $wrongCount, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('personalNote: $personalNote, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('nextReviewAt: $nextReviewAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    wordId,
    status,
    familiarity,
    reviewCount,
    wrongCount,
    isFavorite,
    personalNote,
    lastReviewedAt,
    nextReviewAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserWordProgressData &&
          other.wordId == this.wordId &&
          other.status == this.status &&
          other.familiarity == this.familiarity &&
          other.reviewCount == this.reviewCount &&
          other.wrongCount == this.wrongCount &&
          other.isFavorite == this.isFavorite &&
          other.personalNote == this.personalNote &&
          other.lastReviewedAt == this.lastReviewedAt &&
          other.nextReviewAt == this.nextReviewAt);
}

class UserWordProgressCompanion extends UpdateCompanion<UserWordProgressData> {
  final Value<int> wordId;
  final Value<String> status;
  final Value<int> familiarity;
  final Value<int> reviewCount;
  final Value<int> wrongCount;
  final Value<bool> isFavorite;
  final Value<String> personalNote;
  final Value<DateTime?> lastReviewedAt;
  final Value<DateTime?> nextReviewAt;
  const UserWordProgressCompanion({
    this.wordId = const Value.absent(),
    this.status = const Value.absent(),
    this.familiarity = const Value.absent(),
    this.reviewCount = const Value.absent(),
    this.wrongCount = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.personalNote = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.nextReviewAt = const Value.absent(),
  });
  UserWordProgressCompanion.insert({
    this.wordId = const Value.absent(),
    this.status = const Value.absent(),
    this.familiarity = const Value.absent(),
    this.reviewCount = const Value.absent(),
    this.wrongCount = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.personalNote = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.nextReviewAt = const Value.absent(),
  });
  static Insertable<UserWordProgressData> custom({
    Expression<int>? wordId,
    Expression<String>? status,
    Expression<int>? familiarity,
    Expression<int>? reviewCount,
    Expression<int>? wrongCount,
    Expression<bool>? isFavorite,
    Expression<String>? personalNote,
    Expression<DateTime>? lastReviewedAt,
    Expression<DateTime>? nextReviewAt,
  }) {
    return RawValuesInsertable({
      if (wordId != null) 'word_id': wordId,
      if (status != null) 'status': status,
      if (familiarity != null) 'familiarity': familiarity,
      if (reviewCount != null) 'review_count': reviewCount,
      if (wrongCount != null) 'wrong_count': wrongCount,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (personalNote != null) 'personal_note': personalNote,
      if (lastReviewedAt != null) 'last_reviewed_at': lastReviewedAt,
      if (nextReviewAt != null) 'next_review_at': nextReviewAt,
    });
  }

  UserWordProgressCompanion copyWith({
    Value<int>? wordId,
    Value<String>? status,
    Value<int>? familiarity,
    Value<int>? reviewCount,
    Value<int>? wrongCount,
    Value<bool>? isFavorite,
    Value<String>? personalNote,
    Value<DateTime?>? lastReviewedAt,
    Value<DateTime?>? nextReviewAt,
  }) {
    return UserWordProgressCompanion(
      wordId: wordId ?? this.wordId,
      status: status ?? this.status,
      familiarity: familiarity ?? this.familiarity,
      reviewCount: reviewCount ?? this.reviewCount,
      wrongCount: wrongCount ?? this.wrongCount,
      isFavorite: isFavorite ?? this.isFavorite,
      personalNote: personalNote ?? this.personalNote,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      nextReviewAt: nextReviewAt ?? this.nextReviewAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (wordId.present) {
      map['word_id'] = Variable<int>(wordId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (familiarity.present) {
      map['familiarity'] = Variable<int>(familiarity.value);
    }
    if (reviewCount.present) {
      map['review_count'] = Variable<int>(reviewCount.value);
    }
    if (wrongCount.present) {
      map['wrong_count'] = Variable<int>(wrongCount.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (personalNote.present) {
      map['personal_note'] = Variable<String>(personalNote.value);
    }
    if (lastReviewedAt.present) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt.value);
    }
    if (nextReviewAt.present) {
      map['next_review_at'] = Variable<DateTime>(nextReviewAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserWordProgressCompanion(')
          ..write('wordId: $wordId, ')
          ..write('status: $status, ')
          ..write('familiarity: $familiarity, ')
          ..write('reviewCount: $reviewCount, ')
          ..write('wrongCount: $wrongCount, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('personalNote: $personalNote, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('nextReviewAt: $nextReviewAt')
          ..write(')'))
        .toString();
  }
}

class $UserLearningLogsTable extends UserLearningLogs
    with TableInfo<$UserLearningLogsTable, UserLearningLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserLearningLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _moduleTypeMeta = const VerificationMeta(
    'moduleType',
  );
  @override
  late final GeneratedColumn<String> moduleType = GeneratedColumn<String>(
    'module_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetIdMeta = const VerificationMeta(
    'targetId',
  );
  @override
  late final GeneratedColumn<String> targetId = GeneratedColumn<String>(
    'target_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecMeta = const VerificationMeta(
    'durationSec',
  );
  @override
  late final GeneratedColumn<int> durationSec = GeneratedColumn<int>(
    'duration_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _playbackRateMeta = const VerificationMeta(
    'playbackRate',
  );
  @override
  late final GeneratedColumn<double> playbackRate = GeneratedColumn<double>(
    'playback_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    moduleType,
    targetId,
    action,
    durationSec,
    playbackRate,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_learning_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserLearningLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('module_type')) {
      context.handle(
        _moduleTypeMeta,
        moduleType.isAcceptableOrUnknown(data['module_type']!, _moduleTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_moduleTypeMeta);
    }
    if (data.containsKey('target_id')) {
      context.handle(
        _targetIdMeta,
        targetId.isAcceptableOrUnknown(data['target_id']!, _targetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_targetIdMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('duration_sec')) {
      context.handle(
        _durationSecMeta,
        durationSec.isAcceptableOrUnknown(
          data['duration_sec']!,
          _durationSecMeta,
        ),
      );
    }
    if (data.containsKey('playback_rate')) {
      context.handle(
        _playbackRateMeta,
        playbackRate.isAcceptableOrUnknown(
          data['playback_rate']!,
          _playbackRateMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserLearningLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserLearningLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      moduleType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}module_type'],
      )!,
      targetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_id'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      durationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_sec'],
      )!,
      playbackRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}playback_rate'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $UserLearningLogsTable createAlias(String alias) {
    return $UserLearningLogsTable(attachedDatabase, alias);
  }
}

class UserLearningLog extends DataClass implements Insertable<UserLearningLog> {
  final int id;

  /// 'phonetics' | 'pos' | 'grammar' | 'word' | 'translator' | 'blog' | 'speech' | 'listening'
  final String moduleType;
  final String targetId;

  /// 'view' | 'listen' | 'complete' | 'review' | 'translate'
  final String action;
  final int durationSec;
  final double playbackRate;
  final DateTime createdAt;
  const UserLearningLog({
    required this.id,
    required this.moduleType,
    required this.targetId,
    required this.action,
    required this.durationSec,
    required this.playbackRate,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['module_type'] = Variable<String>(moduleType);
    map['target_id'] = Variable<String>(targetId);
    map['action'] = Variable<String>(action);
    map['duration_sec'] = Variable<int>(durationSec);
    map['playback_rate'] = Variable<double>(playbackRate);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  UserLearningLogsCompanion toCompanion(bool nullToAbsent) {
    return UserLearningLogsCompanion(
      id: Value(id),
      moduleType: Value(moduleType),
      targetId: Value(targetId),
      action: Value(action),
      durationSec: Value(durationSec),
      playbackRate: Value(playbackRate),
      createdAt: Value(createdAt),
    );
  }

  factory UserLearningLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserLearningLog(
      id: serializer.fromJson<int>(json['id']),
      moduleType: serializer.fromJson<String>(json['moduleType']),
      targetId: serializer.fromJson<String>(json['targetId']),
      action: serializer.fromJson<String>(json['action']),
      durationSec: serializer.fromJson<int>(json['durationSec']),
      playbackRate: serializer.fromJson<double>(json['playbackRate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'moduleType': serializer.toJson<String>(moduleType),
      'targetId': serializer.toJson<String>(targetId),
      'action': serializer.toJson<String>(action),
      'durationSec': serializer.toJson<int>(durationSec),
      'playbackRate': serializer.toJson<double>(playbackRate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  UserLearningLog copyWith({
    int? id,
    String? moduleType,
    String? targetId,
    String? action,
    int? durationSec,
    double? playbackRate,
    DateTime? createdAt,
  }) => UserLearningLog(
    id: id ?? this.id,
    moduleType: moduleType ?? this.moduleType,
    targetId: targetId ?? this.targetId,
    action: action ?? this.action,
    durationSec: durationSec ?? this.durationSec,
    playbackRate: playbackRate ?? this.playbackRate,
    createdAt: createdAt ?? this.createdAt,
  );
  UserLearningLog copyWithCompanion(UserLearningLogsCompanion data) {
    return UserLearningLog(
      id: data.id.present ? data.id.value : this.id,
      moduleType: data.moduleType.present
          ? data.moduleType.value
          : this.moduleType,
      targetId: data.targetId.present ? data.targetId.value : this.targetId,
      action: data.action.present ? data.action.value : this.action,
      durationSec: data.durationSec.present
          ? data.durationSec.value
          : this.durationSec,
      playbackRate: data.playbackRate.present
          ? data.playbackRate.value
          : this.playbackRate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserLearningLog(')
          ..write('id: $id, ')
          ..write('moduleType: $moduleType, ')
          ..write('targetId: $targetId, ')
          ..write('action: $action, ')
          ..write('durationSec: $durationSec, ')
          ..write('playbackRate: $playbackRate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    moduleType,
    targetId,
    action,
    durationSec,
    playbackRate,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserLearningLog &&
          other.id == this.id &&
          other.moduleType == this.moduleType &&
          other.targetId == this.targetId &&
          other.action == this.action &&
          other.durationSec == this.durationSec &&
          other.playbackRate == this.playbackRate &&
          other.createdAt == this.createdAt);
}

class UserLearningLogsCompanion extends UpdateCompanion<UserLearningLog> {
  final Value<int> id;
  final Value<String> moduleType;
  final Value<String> targetId;
  final Value<String> action;
  final Value<int> durationSec;
  final Value<double> playbackRate;
  final Value<DateTime> createdAt;
  const UserLearningLogsCompanion({
    this.id = const Value.absent(),
    this.moduleType = const Value.absent(),
    this.targetId = const Value.absent(),
    this.action = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.playbackRate = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  UserLearningLogsCompanion.insert({
    this.id = const Value.absent(),
    required String moduleType,
    required String targetId,
    required String action,
    this.durationSec = const Value.absent(),
    this.playbackRate = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : moduleType = Value(moduleType),
       targetId = Value(targetId),
       action = Value(action);
  static Insertable<UserLearningLog> custom({
    Expression<int>? id,
    Expression<String>? moduleType,
    Expression<String>? targetId,
    Expression<String>? action,
    Expression<int>? durationSec,
    Expression<double>? playbackRate,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (moduleType != null) 'module_type': moduleType,
      if (targetId != null) 'target_id': targetId,
      if (action != null) 'action': action,
      if (durationSec != null) 'duration_sec': durationSec,
      if (playbackRate != null) 'playback_rate': playbackRate,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  UserLearningLogsCompanion copyWith({
    Value<int>? id,
    Value<String>? moduleType,
    Value<String>? targetId,
    Value<String>? action,
    Value<int>? durationSec,
    Value<double>? playbackRate,
    Value<DateTime>? createdAt,
  }) {
    return UserLearningLogsCompanion(
      id: id ?? this.id,
      moduleType: moduleType ?? this.moduleType,
      targetId: targetId ?? this.targetId,
      action: action ?? this.action,
      durationSec: durationSec ?? this.durationSec,
      playbackRate: playbackRate ?? this.playbackRate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (moduleType.present) {
      map['module_type'] = Variable<String>(moduleType.value);
    }
    if (targetId.present) {
      map['target_id'] = Variable<String>(targetId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (durationSec.present) {
      map['duration_sec'] = Variable<int>(durationSec.value);
    }
    if (playbackRate.present) {
      map['playback_rate'] = Variable<double>(playbackRate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserLearningLogsCompanion(')
          ..write('id: $id, ')
          ..write('moduleType: $moduleType, ')
          ..write('targetId: $targetId, ')
          ..write('action: $action, ')
          ..write('durationSec: $durationSec, ')
          ..write('playbackRate: $playbackRate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $UserProgressStatesTable extends UserProgressStates
    with TableInfo<$UserProgressStatesTable, UserProgressState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProgressStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _moduleTypeMeta = const VerificationMeta(
    'moduleType',
  );
  @override
  late final GeneratedColumn<String> moduleType = GeneratedColumn<String>(
    'module_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetIdMeta = const VerificationMeta(
    'targetId',
  );
  @override
  late final GeneratedColumn<String> targetId = GeneratedColumn<String>(
    'target_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastPositionMsMeta = const VerificationMeta(
    'lastPositionMs',
  );
  @override
  late final GeneratedColumn<int> lastPositionMs = GeneratedColumn<int>(
    'last_position_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastPlaybackRateMeta = const VerificationMeta(
    'lastPlaybackRate',
  );
  @override
  late final GeneratedColumn<double> lastPlaybackRate = GeneratedColumn<double>(
    'last_playback_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _scrollProgressMeta = const VerificationMeta(
    'scrollProgress',
  );
  @override
  late final GeneratedColumn<double> scrollProgress = GeneratedColumn<double>(
    'scroll_progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isBookmarkedMeta = const VerificationMeta(
    'isBookmarked',
  );
  @override
  late final GeneratedColumn<bool> isBookmarked = GeneratedColumn<bool>(
    'is_bookmarked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_bookmarked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    moduleType,
    targetId,
    lastPositionMs,
    lastPlaybackRate,
    scrollProgress,
    isCompleted,
    isBookmarked,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_progress_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserProgressState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('module_type')) {
      context.handle(
        _moduleTypeMeta,
        moduleType.isAcceptableOrUnknown(data['module_type']!, _moduleTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_moduleTypeMeta);
    }
    if (data.containsKey('target_id')) {
      context.handle(
        _targetIdMeta,
        targetId.isAcceptableOrUnknown(data['target_id']!, _targetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_targetIdMeta);
    }
    if (data.containsKey('last_position_ms')) {
      context.handle(
        _lastPositionMsMeta,
        lastPositionMs.isAcceptableOrUnknown(
          data['last_position_ms']!,
          _lastPositionMsMeta,
        ),
      );
    }
    if (data.containsKey('last_playback_rate')) {
      context.handle(
        _lastPlaybackRateMeta,
        lastPlaybackRate.isAcceptableOrUnknown(
          data['last_playback_rate']!,
          _lastPlaybackRateMeta,
        ),
      );
    }
    if (data.containsKey('scroll_progress')) {
      context.handle(
        _scrollProgressMeta,
        scrollProgress.isAcceptableOrUnknown(
          data['scroll_progress']!,
          _scrollProgressMeta,
        ),
      );
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    }
    if (data.containsKey('is_bookmarked')) {
      context.handle(
        _isBookmarkedMeta,
        isBookmarked.isAcceptableOrUnknown(
          data['is_bookmarked']!,
          _isBookmarkedMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {moduleType, targetId};
  @override
  UserProgressState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProgressState(
      moduleType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}module_type'],
      )!,
      targetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_id'],
      )!,
      lastPositionMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_position_ms'],
      )!,
      lastPlaybackRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}last_playback_rate'],
      )!,
      scrollProgress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}scroll_progress'],
      )!,
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
      isBookmarked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_bookmarked'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $UserProgressStatesTable createAlias(String alias) {
    return $UserProgressStatesTable(attachedDatabase, alias);
  }
}

class UserProgressState extends DataClass
    implements Insertable<UserProgressState> {
  final String moduleType;
  final String targetId;
  final int lastPositionMs;
  final double lastPlaybackRate;
  final double scrollProgress;
  final bool isCompleted;
  final bool isBookmarked;
  final DateTime updatedAt;
  const UserProgressState({
    required this.moduleType,
    required this.targetId,
    required this.lastPositionMs,
    required this.lastPlaybackRate,
    required this.scrollProgress,
    required this.isCompleted,
    required this.isBookmarked,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['module_type'] = Variable<String>(moduleType);
    map['target_id'] = Variable<String>(targetId);
    map['last_position_ms'] = Variable<int>(lastPositionMs);
    map['last_playback_rate'] = Variable<double>(lastPlaybackRate);
    map['scroll_progress'] = Variable<double>(scrollProgress);
    map['is_completed'] = Variable<bool>(isCompleted);
    map['is_bookmarked'] = Variable<bool>(isBookmarked);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UserProgressStatesCompanion toCompanion(bool nullToAbsent) {
    return UserProgressStatesCompanion(
      moduleType: Value(moduleType),
      targetId: Value(targetId),
      lastPositionMs: Value(lastPositionMs),
      lastPlaybackRate: Value(lastPlaybackRate),
      scrollProgress: Value(scrollProgress),
      isCompleted: Value(isCompleted),
      isBookmarked: Value(isBookmarked),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserProgressState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProgressState(
      moduleType: serializer.fromJson<String>(json['moduleType']),
      targetId: serializer.fromJson<String>(json['targetId']),
      lastPositionMs: serializer.fromJson<int>(json['lastPositionMs']),
      lastPlaybackRate: serializer.fromJson<double>(json['lastPlaybackRate']),
      scrollProgress: serializer.fromJson<double>(json['scrollProgress']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      isBookmarked: serializer.fromJson<bool>(json['isBookmarked']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'moduleType': serializer.toJson<String>(moduleType),
      'targetId': serializer.toJson<String>(targetId),
      'lastPositionMs': serializer.toJson<int>(lastPositionMs),
      'lastPlaybackRate': serializer.toJson<double>(lastPlaybackRate),
      'scrollProgress': serializer.toJson<double>(scrollProgress),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'isBookmarked': serializer.toJson<bool>(isBookmarked),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserProgressState copyWith({
    String? moduleType,
    String? targetId,
    int? lastPositionMs,
    double? lastPlaybackRate,
    double? scrollProgress,
    bool? isCompleted,
    bool? isBookmarked,
    DateTime? updatedAt,
  }) => UserProgressState(
    moduleType: moduleType ?? this.moduleType,
    targetId: targetId ?? this.targetId,
    lastPositionMs: lastPositionMs ?? this.lastPositionMs,
    lastPlaybackRate: lastPlaybackRate ?? this.lastPlaybackRate,
    scrollProgress: scrollProgress ?? this.scrollProgress,
    isCompleted: isCompleted ?? this.isCompleted,
    isBookmarked: isBookmarked ?? this.isBookmarked,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  UserProgressState copyWithCompanion(UserProgressStatesCompanion data) {
    return UserProgressState(
      moduleType: data.moduleType.present
          ? data.moduleType.value
          : this.moduleType,
      targetId: data.targetId.present ? data.targetId.value : this.targetId,
      lastPositionMs: data.lastPositionMs.present
          ? data.lastPositionMs.value
          : this.lastPositionMs,
      lastPlaybackRate: data.lastPlaybackRate.present
          ? data.lastPlaybackRate.value
          : this.lastPlaybackRate,
      scrollProgress: data.scrollProgress.present
          ? data.scrollProgress.value
          : this.scrollProgress,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      isBookmarked: data.isBookmarked.present
          ? data.isBookmarked.value
          : this.isBookmarked,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProgressState(')
          ..write('moduleType: $moduleType, ')
          ..write('targetId: $targetId, ')
          ..write('lastPositionMs: $lastPositionMs, ')
          ..write('lastPlaybackRate: $lastPlaybackRate, ')
          ..write('scrollProgress: $scrollProgress, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('isBookmarked: $isBookmarked, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    moduleType,
    targetId,
    lastPositionMs,
    lastPlaybackRate,
    scrollProgress,
    isCompleted,
    isBookmarked,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProgressState &&
          other.moduleType == this.moduleType &&
          other.targetId == this.targetId &&
          other.lastPositionMs == this.lastPositionMs &&
          other.lastPlaybackRate == this.lastPlaybackRate &&
          other.scrollProgress == this.scrollProgress &&
          other.isCompleted == this.isCompleted &&
          other.isBookmarked == this.isBookmarked &&
          other.updatedAt == this.updatedAt);
}

class UserProgressStatesCompanion extends UpdateCompanion<UserProgressState> {
  final Value<String> moduleType;
  final Value<String> targetId;
  final Value<int> lastPositionMs;
  final Value<double> lastPlaybackRate;
  final Value<double> scrollProgress;
  final Value<bool> isCompleted;
  final Value<bool> isBookmarked;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const UserProgressStatesCompanion({
    this.moduleType = const Value.absent(),
    this.targetId = const Value.absent(),
    this.lastPositionMs = const Value.absent(),
    this.lastPlaybackRate = const Value.absent(),
    this.scrollProgress = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.isBookmarked = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserProgressStatesCompanion.insert({
    required String moduleType,
    required String targetId,
    this.lastPositionMs = const Value.absent(),
    this.lastPlaybackRate = const Value.absent(),
    this.scrollProgress = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.isBookmarked = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : moduleType = Value(moduleType),
       targetId = Value(targetId);
  static Insertable<UserProgressState> custom({
    Expression<String>? moduleType,
    Expression<String>? targetId,
    Expression<int>? lastPositionMs,
    Expression<double>? lastPlaybackRate,
    Expression<double>? scrollProgress,
    Expression<bool>? isCompleted,
    Expression<bool>? isBookmarked,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (moduleType != null) 'module_type': moduleType,
      if (targetId != null) 'target_id': targetId,
      if (lastPositionMs != null) 'last_position_ms': lastPositionMs,
      if (lastPlaybackRate != null) 'last_playback_rate': lastPlaybackRate,
      if (scrollProgress != null) 'scroll_progress': scrollProgress,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (isBookmarked != null) 'is_bookmarked': isBookmarked,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserProgressStatesCompanion copyWith({
    Value<String>? moduleType,
    Value<String>? targetId,
    Value<int>? lastPositionMs,
    Value<double>? lastPlaybackRate,
    Value<double>? scrollProgress,
    Value<bool>? isCompleted,
    Value<bool>? isBookmarked,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return UserProgressStatesCompanion(
      moduleType: moduleType ?? this.moduleType,
      targetId: targetId ?? this.targetId,
      lastPositionMs: lastPositionMs ?? this.lastPositionMs,
      lastPlaybackRate: lastPlaybackRate ?? this.lastPlaybackRate,
      scrollProgress: scrollProgress ?? this.scrollProgress,
      isCompleted: isCompleted ?? this.isCompleted,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (moduleType.present) {
      map['module_type'] = Variable<String>(moduleType.value);
    }
    if (targetId.present) {
      map['target_id'] = Variable<String>(targetId.value);
    }
    if (lastPositionMs.present) {
      map['last_position_ms'] = Variable<int>(lastPositionMs.value);
    }
    if (lastPlaybackRate.present) {
      map['last_playback_rate'] = Variable<double>(lastPlaybackRate.value);
    }
    if (scrollProgress.present) {
      map['scroll_progress'] = Variable<double>(scrollProgress.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (isBookmarked.present) {
      map['is_bookmarked'] = Variable<bool>(isBookmarked.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProgressStatesCompanion(')
          ..write('moduleType: $moduleType, ')
          ..write('targetId: $targetId, ')
          ..write('lastPositionMs: $lastPositionMs, ')
          ..write('lastPlaybackRate: $lastPlaybackRate, ')
          ..write('scrollProgress: $scrollProgress, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('isBookmarked: $isBookmarked, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AudioCacheEntriesTable extends AudioCacheEntries
    with TableInfo<$AudioCacheEntriesTable, AudioCacheEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AudioCacheEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cacheKeyMeta = const VerificationMeta(
    'cacheKey',
  );
  @override
  late final GeneratedColumn<String> cacheKey = GeneratedColumn<String>(
    'cache_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceTextHashMeta = const VerificationMeta(
    'sourceTextHash',
  );
  @override
  late final GeneratedColumn<String> sourceTextHash = GeneratedColumn<String>(
    'source_text_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _voiceIdMeta = const VerificationMeta(
    'voiceId',
  );
  @override
  late final GeneratedColumn<String> voiceId = GeneratedColumn<String>(
    'voice_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileSizeBytesMeta = const VerificationMeta(
    'fileSizeBytes',
  );
  @override
  late final GeneratedColumn<int> fileSizeBytes = GeneratedColumn<int>(
    'file_size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastAccessedAtMeta = const VerificationMeta(
    'lastAccessedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastAccessedAt =
      GeneratedColumn<DateTime>(
        'last_accessed_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        defaultValue: currentDateAndTime,
      );
  @override
  List<GeneratedColumn> get $columns => [
    cacheKey,
    sourceTextHash,
    voiceId,
    localPath,
    fileSizeBytes,
    lastAccessedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audio_cache_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<AudioCacheEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cache_key')) {
      context.handle(
        _cacheKeyMeta,
        cacheKey.isAcceptableOrUnknown(data['cache_key']!, _cacheKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_cacheKeyMeta);
    }
    if (data.containsKey('source_text_hash')) {
      context.handle(
        _sourceTextHashMeta,
        sourceTextHash.isAcceptableOrUnknown(
          data['source_text_hash']!,
          _sourceTextHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceTextHashMeta);
    }
    if (data.containsKey('voice_id')) {
      context.handle(
        _voiceIdMeta,
        voiceId.isAcceptableOrUnknown(data['voice_id']!, _voiceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_voiceIdMeta);
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    } else if (isInserting) {
      context.missing(_localPathMeta);
    }
    if (data.containsKey('file_size_bytes')) {
      context.handle(
        _fileSizeBytesMeta,
        fileSizeBytes.isAcceptableOrUnknown(
          data['file_size_bytes']!,
          _fileSizeBytesMeta,
        ),
      );
    }
    if (data.containsKey('last_accessed_at')) {
      context.handle(
        _lastAccessedAtMeta,
        lastAccessedAt.isAcceptableOrUnknown(
          data['last_accessed_at']!,
          _lastAccessedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cacheKey};
  @override
  AudioCacheEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AudioCacheEntry(
      cacheKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cache_key'],
      )!,
      sourceTextHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_text_hash'],
      )!,
      voiceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}voice_id'],
      )!,
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      )!,
      fileSizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size_bytes'],
      )!,
      lastAccessedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_accessed_at'],
      )!,
    );
  }

  @override
  $AudioCacheEntriesTable createAlias(String alias) {
    return $AudioCacheEntriesTable(attachedDatabase, alias);
  }
}

class AudioCacheEntry extends DataClass implements Insertable<AudioCacheEntry> {
  final String cacheKey;
  final String sourceTextHash;
  final String voiceId;
  final String localPath;
  final int fileSizeBytes;
  final DateTime lastAccessedAt;
  const AudioCacheEntry({
    required this.cacheKey,
    required this.sourceTextHash,
    required this.voiceId,
    required this.localPath,
    required this.fileSizeBytes,
    required this.lastAccessedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cache_key'] = Variable<String>(cacheKey);
    map['source_text_hash'] = Variable<String>(sourceTextHash);
    map['voice_id'] = Variable<String>(voiceId);
    map['local_path'] = Variable<String>(localPath);
    map['file_size_bytes'] = Variable<int>(fileSizeBytes);
    map['last_accessed_at'] = Variable<DateTime>(lastAccessedAt);
    return map;
  }

  AudioCacheEntriesCompanion toCompanion(bool nullToAbsent) {
    return AudioCacheEntriesCompanion(
      cacheKey: Value(cacheKey),
      sourceTextHash: Value(sourceTextHash),
      voiceId: Value(voiceId),
      localPath: Value(localPath),
      fileSizeBytes: Value(fileSizeBytes),
      lastAccessedAt: Value(lastAccessedAt),
    );
  }

  factory AudioCacheEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AudioCacheEntry(
      cacheKey: serializer.fromJson<String>(json['cacheKey']),
      sourceTextHash: serializer.fromJson<String>(json['sourceTextHash']),
      voiceId: serializer.fromJson<String>(json['voiceId']),
      localPath: serializer.fromJson<String>(json['localPath']),
      fileSizeBytes: serializer.fromJson<int>(json['fileSizeBytes']),
      lastAccessedAt: serializer.fromJson<DateTime>(json['lastAccessedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cacheKey': serializer.toJson<String>(cacheKey),
      'sourceTextHash': serializer.toJson<String>(sourceTextHash),
      'voiceId': serializer.toJson<String>(voiceId),
      'localPath': serializer.toJson<String>(localPath),
      'fileSizeBytes': serializer.toJson<int>(fileSizeBytes),
      'lastAccessedAt': serializer.toJson<DateTime>(lastAccessedAt),
    };
  }

  AudioCacheEntry copyWith({
    String? cacheKey,
    String? sourceTextHash,
    String? voiceId,
    String? localPath,
    int? fileSizeBytes,
    DateTime? lastAccessedAt,
  }) => AudioCacheEntry(
    cacheKey: cacheKey ?? this.cacheKey,
    sourceTextHash: sourceTextHash ?? this.sourceTextHash,
    voiceId: voiceId ?? this.voiceId,
    localPath: localPath ?? this.localPath,
    fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
    lastAccessedAt: lastAccessedAt ?? this.lastAccessedAt,
  );
  AudioCacheEntry copyWithCompanion(AudioCacheEntriesCompanion data) {
    return AudioCacheEntry(
      cacheKey: data.cacheKey.present ? data.cacheKey.value : this.cacheKey,
      sourceTextHash: data.sourceTextHash.present
          ? data.sourceTextHash.value
          : this.sourceTextHash,
      voiceId: data.voiceId.present ? data.voiceId.value : this.voiceId,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      fileSizeBytes: data.fileSizeBytes.present
          ? data.fileSizeBytes.value
          : this.fileSizeBytes,
      lastAccessedAt: data.lastAccessedAt.present
          ? data.lastAccessedAt.value
          : this.lastAccessedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AudioCacheEntry(')
          ..write('cacheKey: $cacheKey, ')
          ..write('sourceTextHash: $sourceTextHash, ')
          ..write('voiceId: $voiceId, ')
          ..write('localPath: $localPath, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('lastAccessedAt: $lastAccessedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    cacheKey,
    sourceTextHash,
    voiceId,
    localPath,
    fileSizeBytes,
    lastAccessedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AudioCacheEntry &&
          other.cacheKey == this.cacheKey &&
          other.sourceTextHash == this.sourceTextHash &&
          other.voiceId == this.voiceId &&
          other.localPath == this.localPath &&
          other.fileSizeBytes == this.fileSizeBytes &&
          other.lastAccessedAt == this.lastAccessedAt);
}

class AudioCacheEntriesCompanion extends UpdateCompanion<AudioCacheEntry> {
  final Value<String> cacheKey;
  final Value<String> sourceTextHash;
  final Value<String> voiceId;
  final Value<String> localPath;
  final Value<int> fileSizeBytes;
  final Value<DateTime> lastAccessedAt;
  final Value<int> rowid;
  const AudioCacheEntriesCompanion({
    this.cacheKey = const Value.absent(),
    this.sourceTextHash = const Value.absent(),
    this.voiceId = const Value.absent(),
    this.localPath = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    this.lastAccessedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AudioCacheEntriesCompanion.insert({
    required String cacheKey,
    required String sourceTextHash,
    required String voiceId,
    required String localPath,
    this.fileSizeBytes = const Value.absent(),
    this.lastAccessedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : cacheKey = Value(cacheKey),
       sourceTextHash = Value(sourceTextHash),
       voiceId = Value(voiceId),
       localPath = Value(localPath);
  static Insertable<AudioCacheEntry> custom({
    Expression<String>? cacheKey,
    Expression<String>? sourceTextHash,
    Expression<String>? voiceId,
    Expression<String>? localPath,
    Expression<int>? fileSizeBytes,
    Expression<DateTime>? lastAccessedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cacheKey != null) 'cache_key': cacheKey,
      if (sourceTextHash != null) 'source_text_hash': sourceTextHash,
      if (voiceId != null) 'voice_id': voiceId,
      if (localPath != null) 'local_path': localPath,
      if (fileSizeBytes != null) 'file_size_bytes': fileSizeBytes,
      if (lastAccessedAt != null) 'last_accessed_at': lastAccessedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AudioCacheEntriesCompanion copyWith({
    Value<String>? cacheKey,
    Value<String>? sourceTextHash,
    Value<String>? voiceId,
    Value<String>? localPath,
    Value<int>? fileSizeBytes,
    Value<DateTime>? lastAccessedAt,
    Value<int>? rowid,
  }) {
    return AudioCacheEntriesCompanion(
      cacheKey: cacheKey ?? this.cacheKey,
      sourceTextHash: sourceTextHash ?? this.sourceTextHash,
      voiceId: voiceId ?? this.voiceId,
      localPath: localPath ?? this.localPath,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      lastAccessedAt: lastAccessedAt ?? this.lastAccessedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cacheKey.present) {
      map['cache_key'] = Variable<String>(cacheKey.value);
    }
    if (sourceTextHash.present) {
      map['source_text_hash'] = Variable<String>(sourceTextHash.value);
    }
    if (voiceId.present) {
      map['voice_id'] = Variable<String>(voiceId.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (fileSizeBytes.present) {
      map['file_size_bytes'] = Variable<int>(fileSizeBytes.value);
    }
    if (lastAccessedAt.present) {
      map['last_accessed_at'] = Variable<DateTime>(lastAccessedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AudioCacheEntriesCompanion(')
          ..write('cacheKey: $cacheKey, ')
          ..write('sourceTextHash: $sourceTextHash, ')
          ..write('voiceId: $voiceId, ')
          ..write('localPath: $localPath, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('lastAccessedAt: $lastAccessedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$UserDatabase extends GeneratedDatabase {
  _$UserDatabase(QueryExecutor e) : super(e);
  $UserDatabaseManager get managers => $UserDatabaseManager(this);
  late final $SentencesTable sentences = $SentencesTable(this);
  late final $UserWordProgressTable userWordProgress = $UserWordProgressTable(
    this,
  );
  late final $UserLearningLogsTable userLearningLogs = $UserLearningLogsTable(
    this,
  );
  late final $UserProgressStatesTable userProgressStates =
      $UserProgressStatesTable(this);
  late final $AudioCacheEntriesTable audioCacheEntries =
      $AudioCacheEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    sentences,
    userWordProgress,
    userLearningLogs,
    userProgressStates,
    audioCacheEntries,
  ];
}

typedef $$SentencesTableCreateCompanionBuilder = SentencesCompanion Function({
  Value<int> id,
  required String sourceText,
  required String targetText,
  Value<String> sourceLang,
  Value<String> targetLang,
  Value<String> sourceType,
  Value<String> engine,
  Value<String?> grammarNotes,
  Value<String?> audioCacheKey,
  Value<bool> isFavorite,
  Value<DateTime> createdAt,
});
typedef $$SentencesTableUpdateCompanionBuilder = SentencesCompanion Function({
  Value<int> id,
  Value<String> sourceText,
  Value<String> targetText,
  Value<String> sourceLang,
  Value<String> targetLang,
  Value<String> sourceType,
  Value<String> engine,
  Value<String?> grammarNotes,
  Value<String?> audioCacheKey,
  Value<bool> isFavorite,
  Value<DateTime> createdAt,
});

class $$SentencesTableFilterComposer
    extends Composer<_$UserDatabase, $SentencesTable> {
  $$SentencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceText => $composableBuilder(
    column: $table.sourceText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetText => $composableBuilder(
    column: $table.targetText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceLang => $composableBuilder(
    column: $table.sourceLang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetLang => $composableBuilder(
    column: $table.targetLang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get engine => $composableBuilder(
    column: $table.engine,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grammarNotes => $composableBuilder(
    column: $table.grammarNotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioCacheKey => $composableBuilder(
    column: $table.audioCacheKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SentencesTableOrderingComposer
    extends Composer<_$UserDatabase, $SentencesTable> {
  $$SentencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceText => $composableBuilder(
    column: $table.sourceText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetText => $composableBuilder(
    column: $table.targetText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceLang => $composableBuilder(
    column: $table.sourceLang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetLang => $composableBuilder(
    column: $table.targetLang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get engine => $composableBuilder(
    column: $table.engine,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grammarNotes => $composableBuilder(
    column: $table.grammarNotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioCacheKey => $composableBuilder(
    column: $table.audioCacheKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SentencesTableAnnotationComposer
    extends Composer<_$UserDatabase, $SentencesTable> {
  $$SentencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceText => $composableBuilder(
    column: $table.sourceText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetText => $composableBuilder(
    column: $table.targetText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceLang => $composableBuilder(
    column: $table.sourceLang,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetLang => $composableBuilder(
    column: $table.targetLang,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get engine =>
      $composableBuilder(column: $table.engine, builder: (column) => column);

  GeneratedColumn<String> get grammarNotes => $composableBuilder(
    column: $table.grammarNotes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioCacheKey => $composableBuilder(
    column: $table.audioCacheKey,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SentencesTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $SentencesTable,
          Sentence,
          $$SentencesTableFilterComposer,
          $$SentencesTableOrderingComposer,
          $$SentencesTableAnnotationComposer,
          $$SentencesTableCreateCompanionBuilder,
          $$SentencesTableUpdateCompanionBuilder,
          (Sentence, BaseReferences<_$UserDatabase, $SentencesTable, Sentence>),
          Sentence,
          PrefetchHooks Function()
        > {
  $$SentencesTableTableManager(_$UserDatabase db, $SentencesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SentencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SentencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SentencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> sourceText = const Value.absent(),
                Value<String> targetText = const Value.absent(),
                Value<String> sourceLang = const Value.absent(),
                Value<String> targetLang = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String> engine = const Value.absent(),
                Value<String?> grammarNotes = const Value.absent(),
                Value<String?> audioCacheKey = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SentencesCompanion(
                id: id,
                sourceText: sourceText,
                targetText: targetText,
                sourceLang: sourceLang,
                targetLang: targetLang,
                sourceType: sourceType,
                engine: engine,
                grammarNotes: grammarNotes,
                audioCacheKey: audioCacheKey,
                isFavorite: isFavorite,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String sourceText,
                required String targetText,
                Value<String> sourceLang = const Value.absent(),
                Value<String> targetLang = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String> engine = const Value.absent(),
                Value<String?> grammarNotes = const Value.absent(),
                Value<String?> audioCacheKey = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SentencesCompanion.insert(
                id: id,
                sourceText: sourceText,
                targetText: targetText,
                sourceLang: sourceLang,
                targetLang: targetLang,
                sourceType: sourceType,
                engine: engine,
                grammarNotes: grammarNotes,
                audioCacheKey: audioCacheKey,
                isFavorite: isFavorite,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SentencesTable, Sentence>(table),
                  BaseReferences<_$UserDatabase, $SentencesTable, Sentence>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SentencesTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $SentencesTable,
      Sentence,
      $$SentencesTableFilterComposer,
      $$SentencesTableOrderingComposer,
      $$SentencesTableAnnotationComposer,
      $$SentencesTableCreateCompanionBuilder,
      $$SentencesTableUpdateCompanionBuilder,
      (Sentence, BaseReferences<_$UserDatabase, $SentencesTable, Sentence>),
      Sentence,
      PrefetchHooks Function()
    >;
typedef $$UserWordProgressTableCreateCompanionBuilder =
    UserWordProgressCompanion Function({
      Value<int> wordId,
      Value<String> status,
      Value<int> familiarity,
      Value<int> reviewCount,
      Value<int> wrongCount,
      Value<bool> isFavorite,
      Value<String> personalNote,
      Value<DateTime?> lastReviewedAt,
      Value<DateTime?> nextReviewAt,
    });
typedef $$UserWordProgressTableUpdateCompanionBuilder =
    UserWordProgressCompanion Function({
      Value<int> wordId,
      Value<String> status,
      Value<int> familiarity,
      Value<int> reviewCount,
      Value<int> wrongCount,
      Value<bool> isFavorite,
      Value<String> personalNote,
      Value<DateTime?> lastReviewedAt,
      Value<DateTime?> nextReviewAt,
    });

class $$UserWordProgressTableFilterComposer
    extends Composer<_$UserDatabase, $UserWordProgressTable> {
  $$UserWordProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get familiarity => $composableBuilder(
    column: $table.familiarity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reviewCount => $composableBuilder(
    column: $table.reviewCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wrongCount => $composableBuilder(
    column: $table.wrongCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personalNote => $composableBuilder(
    column: $table.personalNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextReviewAt => $composableBuilder(
    column: $table.nextReviewAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserWordProgressTableOrderingComposer
    extends Composer<_$UserDatabase, $UserWordProgressTable> {
  $$UserWordProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get familiarity => $composableBuilder(
    column: $table.familiarity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reviewCount => $composableBuilder(
    column: $table.reviewCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wrongCount => $composableBuilder(
    column: $table.wrongCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personalNote => $composableBuilder(
    column: $table.personalNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextReviewAt => $composableBuilder(
    column: $table.nextReviewAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserWordProgressTableAnnotationComposer
    extends Composer<_$UserDatabase, $UserWordProgressTable> {
  $$UserWordProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get wordId =>
      $composableBuilder(column: $table.wordId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get familiarity => $composableBuilder(
    column: $table.familiarity,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reviewCount => $composableBuilder(
    column: $table.reviewCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wrongCount => $composableBuilder(
    column: $table.wrongCount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<String> get personalNote => $composableBuilder(
    column: $table.personalNote,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextReviewAt => $composableBuilder(
    column: $table.nextReviewAt,
    builder: (column) => column,
  );
}

class $$UserWordProgressTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $UserWordProgressTable,
          UserWordProgressData,
          $$UserWordProgressTableFilterComposer,
          $$UserWordProgressTableOrderingComposer,
          $$UserWordProgressTableAnnotationComposer,
          $$UserWordProgressTableCreateCompanionBuilder,
          $$UserWordProgressTableUpdateCompanionBuilder,
          (
            UserWordProgressData,
            BaseReferences<
              _$UserDatabase,
              $UserWordProgressTable,
              UserWordProgressData
            >,
          ),
          UserWordProgressData,
          PrefetchHooks Function()
        > {
  $$UserWordProgressTableTableManager(
    _$UserDatabase db,
    $UserWordProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserWordProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserWordProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserWordProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> wordId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> familiarity = const Value.absent(),
                Value<int> reviewCount = const Value.absent(),
                Value<int> wrongCount = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<String> personalNote = const Value.absent(),
                Value<DateTime?> lastReviewedAt = const Value.absent(),
                Value<DateTime?> nextReviewAt = const Value.absent(),
              }) => UserWordProgressCompanion(
                wordId: wordId,
                status: status,
                familiarity: familiarity,
                reviewCount: reviewCount,
                wrongCount: wrongCount,
                isFavorite: isFavorite,
                personalNote: personalNote,
                lastReviewedAt: lastReviewedAt,
                nextReviewAt: nextReviewAt,
              ),
          createCompanionCallback:
              ({
                Value<int> wordId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> familiarity = const Value.absent(),
                Value<int> reviewCount = const Value.absent(),
                Value<int> wrongCount = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<String> personalNote = const Value.absent(),
                Value<DateTime?> lastReviewedAt = const Value.absent(),
                Value<DateTime?> nextReviewAt = const Value.absent(),
              }) => UserWordProgressCompanion.insert(
                wordId: wordId,
                status: status,
                familiarity: familiarity,
                reviewCount: reviewCount,
                wrongCount: wrongCount,
                isFavorite: isFavorite,
                personalNote: personalNote,
                lastReviewedAt: lastReviewedAt,
                nextReviewAt: nextReviewAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserWordProgressTable, UserWordProgressData>(
                    table,
                  ),
                  BaseReferences<
                    _$UserDatabase,
                    $UserWordProgressTable,
                    UserWordProgressData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserWordProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $UserWordProgressTable,
      UserWordProgressData,
      $$UserWordProgressTableFilterComposer,
      $$UserWordProgressTableOrderingComposer,
      $$UserWordProgressTableAnnotationComposer,
      $$UserWordProgressTableCreateCompanionBuilder,
      $$UserWordProgressTableUpdateCompanionBuilder,
      (
        UserWordProgressData,
        BaseReferences<
          _$UserDatabase,
          $UserWordProgressTable,
          UserWordProgressData
        >,
      ),
      UserWordProgressData,
      PrefetchHooks Function()
    >;
typedef $$UserLearningLogsTableCreateCompanionBuilder =
    UserLearningLogsCompanion Function({
      Value<int> id,
      required String moduleType,
      required String targetId,
      required String action,
      Value<int> durationSec,
      Value<double> playbackRate,
      Value<DateTime> createdAt,
    });
typedef $$UserLearningLogsTableUpdateCompanionBuilder =
    UserLearningLogsCompanion Function({
      Value<int> id,
      Value<String> moduleType,
      Value<String> targetId,
      Value<String> action,
      Value<int> durationSec,
      Value<double> playbackRate,
      Value<DateTime> createdAt,
    });

class $$UserLearningLogsTableFilterComposer
    extends Composer<_$UserDatabase, $UserLearningLogsTable> {
  $$UserLearningLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moduleType => $composableBuilder(
    column: $table.moduleType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get playbackRate => $composableBuilder(
    column: $table.playbackRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserLearningLogsTableOrderingComposer
    extends Composer<_$UserDatabase, $UserLearningLogsTable> {
  $$UserLearningLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moduleType => $composableBuilder(
    column: $table.moduleType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get playbackRate => $composableBuilder(
    column: $table.playbackRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserLearningLogsTableAnnotationComposer
    extends Composer<_$UserDatabase, $UserLearningLogsTable> {
  $$UserLearningLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get moduleType => $composableBuilder(
    column: $table.moduleType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetId =>
      $composableBuilder(column: $table.targetId, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => column,
  );

  GeneratedColumn<double> get playbackRate => $composableBuilder(
    column: $table.playbackRate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$UserLearningLogsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $UserLearningLogsTable,
          UserLearningLog,
          $$UserLearningLogsTableFilterComposer,
          $$UserLearningLogsTableOrderingComposer,
          $$UserLearningLogsTableAnnotationComposer,
          $$UserLearningLogsTableCreateCompanionBuilder,
          $$UserLearningLogsTableUpdateCompanionBuilder,
          (
            UserLearningLog,
            BaseReferences<
              _$UserDatabase,
              $UserLearningLogsTable,
              UserLearningLog
            >,
          ),
          UserLearningLog,
          PrefetchHooks Function()
        > {
  $$UserLearningLogsTableTableManager(
    _$UserDatabase db,
    $UserLearningLogsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserLearningLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserLearningLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserLearningLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> moduleType = const Value.absent(),
                Value<String> targetId = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<int> durationSec = const Value.absent(),
                Value<double> playbackRate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => UserLearningLogsCompanion(
                id: id,
                moduleType: moduleType,
                targetId: targetId,
                action: action,
                durationSec: durationSec,
                playbackRate: playbackRate,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String moduleType,
                required String targetId,
                required String action,
                Value<int> durationSec = const Value.absent(),
                Value<double> playbackRate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => UserLearningLogsCompanion.insert(
                id: id,
                moduleType: moduleType,
                targetId: targetId,
                action: action,
                durationSec: durationSec,
                playbackRate: playbackRate,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserLearningLogsTable, UserLearningLog>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $UserLearningLogsTable,
                    UserLearningLog
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserLearningLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $UserLearningLogsTable,
      UserLearningLog,
      $$UserLearningLogsTableFilterComposer,
      $$UserLearningLogsTableOrderingComposer,
      $$UserLearningLogsTableAnnotationComposer,
      $$UserLearningLogsTableCreateCompanionBuilder,
      $$UserLearningLogsTableUpdateCompanionBuilder,
      (
        UserLearningLog,
        BaseReferences<_$UserDatabase, $UserLearningLogsTable, UserLearningLog>,
      ),
      UserLearningLog,
      PrefetchHooks Function()
    >;
typedef $$UserProgressStatesTableCreateCompanionBuilder =
    UserProgressStatesCompanion Function({
      required String moduleType,
      required String targetId,
      Value<int> lastPositionMs,
      Value<double> lastPlaybackRate,
      Value<double> scrollProgress,
      Value<bool> isCompleted,
      Value<bool> isBookmarked,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$UserProgressStatesTableUpdateCompanionBuilder =
    UserProgressStatesCompanion Function({
      Value<String> moduleType,
      Value<String> targetId,
      Value<int> lastPositionMs,
      Value<double> lastPlaybackRate,
      Value<double> scrollProgress,
      Value<bool> isCompleted,
      Value<bool> isBookmarked,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$UserProgressStatesTableFilterComposer
    extends Composer<_$UserDatabase, $UserProgressStatesTable> {
  $$UserProgressStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get moduleType => $composableBuilder(
    column: $table.moduleType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastPositionMs => $composableBuilder(
    column: $table.lastPositionMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lastPlaybackRate => $composableBuilder(
    column: $table.lastPlaybackRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get scrollProgress => $composableBuilder(
    column: $table.scrollProgress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBookmarked => $composableBuilder(
    column: $table.isBookmarked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserProgressStatesTableOrderingComposer
    extends Composer<_$UserDatabase, $UserProgressStatesTable> {
  $$UserProgressStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get moduleType => $composableBuilder(
    column: $table.moduleType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastPositionMs => $composableBuilder(
    column: $table.lastPositionMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lastPlaybackRate => $composableBuilder(
    column: $table.lastPlaybackRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get scrollProgress => $composableBuilder(
    column: $table.scrollProgress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBookmarked => $composableBuilder(
    column: $table.isBookmarked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserProgressStatesTableAnnotationComposer
    extends Composer<_$UserDatabase, $UserProgressStatesTable> {
  $$UserProgressStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get moduleType => $composableBuilder(
    column: $table.moduleType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetId =>
      $composableBuilder(column: $table.targetId, builder: (column) => column);

  GeneratedColumn<int> get lastPositionMs => $composableBuilder(
    column: $table.lastPositionMs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get lastPlaybackRate => $composableBuilder(
    column: $table.lastPlaybackRate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get scrollProgress => $composableBuilder(
    column: $table.scrollProgress,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isBookmarked => $composableBuilder(
    column: $table.isBookmarked,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserProgressStatesTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $UserProgressStatesTable,
          UserProgressState,
          $$UserProgressStatesTableFilterComposer,
          $$UserProgressStatesTableOrderingComposer,
          $$UserProgressStatesTableAnnotationComposer,
          $$UserProgressStatesTableCreateCompanionBuilder,
          $$UserProgressStatesTableUpdateCompanionBuilder,
          (
            UserProgressState,
            BaseReferences<
              _$UserDatabase,
              $UserProgressStatesTable,
              UserProgressState
            >,
          ),
          UserProgressState,
          PrefetchHooks Function()
        > {
  $$UserProgressStatesTableTableManager(
    _$UserDatabase db,
    $UserProgressStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProgressStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProgressStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserProgressStatesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> moduleType = const Value.absent(),
                Value<String> targetId = const Value.absent(),
                Value<int> lastPositionMs = const Value.absent(),
                Value<double> lastPlaybackRate = const Value.absent(),
                Value<double> scrollProgress = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<bool> isBookmarked = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserProgressStatesCompanion(
                moduleType: moduleType,
                targetId: targetId,
                lastPositionMs: lastPositionMs,
                lastPlaybackRate: lastPlaybackRate,
                scrollProgress: scrollProgress,
                isCompleted: isCompleted,
                isBookmarked: isBookmarked,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String moduleType,
                required String targetId,
                Value<int> lastPositionMs = const Value.absent(),
                Value<double> lastPlaybackRate = const Value.absent(),
                Value<double> scrollProgress = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<bool> isBookmarked = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserProgressStatesCompanion.insert(
                moduleType: moduleType,
                targetId: targetId,
                lastPositionMs: lastPositionMs,
                lastPlaybackRate: lastPlaybackRate,
                scrollProgress: scrollProgress,
                isCompleted: isCompleted,
                isBookmarked: isBookmarked,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserProgressStatesTable, UserProgressState>(
                    table,
                  ),
                  BaseReferences<
                    _$UserDatabase,
                    $UserProgressStatesTable,
                    UserProgressState
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserProgressStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $UserProgressStatesTable,
      UserProgressState,
      $$UserProgressStatesTableFilterComposer,
      $$UserProgressStatesTableOrderingComposer,
      $$UserProgressStatesTableAnnotationComposer,
      $$UserProgressStatesTableCreateCompanionBuilder,
      $$UserProgressStatesTableUpdateCompanionBuilder,
      (
        UserProgressState,
        BaseReferences<
          _$UserDatabase,
          $UserProgressStatesTable,
          UserProgressState
        >,
      ),
      UserProgressState,
      PrefetchHooks Function()
    >;
typedef $$AudioCacheEntriesTableCreateCompanionBuilder =
    AudioCacheEntriesCompanion Function({
      required String cacheKey,
      required String sourceTextHash,
      required String voiceId,
      required String localPath,
      Value<int> fileSizeBytes,
      Value<DateTime> lastAccessedAt,
      Value<int> rowid,
    });
typedef $$AudioCacheEntriesTableUpdateCompanionBuilder =
    AudioCacheEntriesCompanion Function({
      Value<String> cacheKey,
      Value<String> sourceTextHash,
      Value<String> voiceId,
      Value<String> localPath,
      Value<int> fileSizeBytes,
      Value<DateTime> lastAccessedAt,
      Value<int> rowid,
    });

class $$AudioCacheEntriesTableFilterComposer
    extends Composer<_$UserDatabase, $AudioCacheEntriesTable> {
  $$AudioCacheEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceTextHash => $composableBuilder(
    column: $table.sourceTextHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voiceId => $composableBuilder(
    column: $table.voiceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastAccessedAt => $composableBuilder(
    column: $table.lastAccessedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AudioCacheEntriesTableOrderingComposer
    extends Composer<_$UserDatabase, $AudioCacheEntriesTable> {
  $$AudioCacheEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceTextHash => $composableBuilder(
    column: $table.sourceTextHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voiceId => $composableBuilder(
    column: $table.voiceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastAccessedAt => $composableBuilder(
    column: $table.lastAccessedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AudioCacheEntriesTableAnnotationComposer
    extends Composer<_$UserDatabase, $AudioCacheEntriesTable> {
  $$AudioCacheEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cacheKey =>
      $composableBuilder(column: $table.cacheKey, builder: (column) => column);

  GeneratedColumn<String> get sourceTextHash => $composableBuilder(
    column: $table.sourceTextHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get voiceId =>
      $composableBuilder(column: $table.voiceId, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastAccessedAt => $composableBuilder(
    column: $table.lastAccessedAt,
    builder: (column) => column,
  );
}

class $$AudioCacheEntriesTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $AudioCacheEntriesTable,
          AudioCacheEntry,
          $$AudioCacheEntriesTableFilterComposer,
          $$AudioCacheEntriesTableOrderingComposer,
          $$AudioCacheEntriesTableAnnotationComposer,
          $$AudioCacheEntriesTableCreateCompanionBuilder,
          $$AudioCacheEntriesTableUpdateCompanionBuilder,
          (
            AudioCacheEntry,
            BaseReferences<
              _$UserDatabase,
              $AudioCacheEntriesTable,
              AudioCacheEntry
            >,
          ),
          AudioCacheEntry,
          PrefetchHooks Function()
        > {
  $$AudioCacheEntriesTableTableManager(
    _$UserDatabase db,
    $AudioCacheEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AudioCacheEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AudioCacheEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AudioCacheEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> cacheKey = const Value.absent(),
                Value<String> sourceTextHash = const Value.absent(),
                Value<String> voiceId = const Value.absent(),
                Value<String> localPath = const Value.absent(),
                Value<int> fileSizeBytes = const Value.absent(),
                Value<DateTime> lastAccessedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AudioCacheEntriesCompanion(
                cacheKey: cacheKey,
                sourceTextHash: sourceTextHash,
                voiceId: voiceId,
                localPath: localPath,
                fileSizeBytes: fileSizeBytes,
                lastAccessedAt: lastAccessedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cacheKey,
                required String sourceTextHash,
                required String voiceId,
                required String localPath,
                Value<int> fileSizeBytes = const Value.absent(),
                Value<DateTime> lastAccessedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AudioCacheEntriesCompanion.insert(
                cacheKey: cacheKey,
                sourceTextHash: sourceTextHash,
                voiceId: voiceId,
                localPath: localPath,
                fileSizeBytes: fileSizeBytes,
                lastAccessedAt: lastAccessedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AudioCacheEntriesTable, AudioCacheEntry>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $AudioCacheEntriesTable,
                    AudioCacheEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AudioCacheEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $AudioCacheEntriesTable,
      AudioCacheEntry,
      $$AudioCacheEntriesTableFilterComposer,
      $$AudioCacheEntriesTableOrderingComposer,
      $$AudioCacheEntriesTableAnnotationComposer,
      $$AudioCacheEntriesTableCreateCompanionBuilder,
      $$AudioCacheEntriesTableUpdateCompanionBuilder,
      (
        AudioCacheEntry,
        BaseReferences<
          _$UserDatabase,
          $AudioCacheEntriesTable,
          AudioCacheEntry
        >,
      ),
      AudioCacheEntry,
      PrefetchHooks Function()
    >;

class $UserDatabaseManager {
  final _$UserDatabase _db;
  $UserDatabaseManager(this._db);
  $$SentencesTableTableManager get sentences =>
      $$SentencesTableTableManager(_db, _db.sentences);
  $$UserWordProgressTableTableManager get userWordProgress =>
      $$UserWordProgressTableTableManager(_db, _db.userWordProgress);
  $$UserLearningLogsTableTableManager get userLearningLogs =>
      $$UserLearningLogsTableTableManager(_db, _db.userLearningLogs);
  $$UserProgressStatesTableTableManager get userProgressStates =>
      $$UserProgressStatesTableTableManager(_db, _db.userProgressStates);
  $$AudioCacheEntriesTableTableManager get audioCacheEntries =>
      $$AudioCacheEntriesTableTableManager(_db, _db.audioCacheEntries);
}
