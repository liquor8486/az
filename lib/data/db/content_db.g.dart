// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content_db.dart';

// ignore_for_file: type=lint
class $PhoneticItemsTable extends PhoneticItems
    with TableInfo<$PhoneticItemsTable, PhoneticItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PhoneticItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _symbolMeta = const VerificationMeta('symbol');
  @override
  late final GeneratedColumn<String> symbol = GeneratedColumn<String>(
    'symbol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ipaGuideMeta = const VerificationMeta(
    'ipaGuide',
  );
  @override
  late final GeneratedColumn<String> ipaGuide = GeneratedColumn<String>(
    'ipa_guide',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _articulationTipMeta = const VerificationMeta(
    'articulationTip',
  );
  @override
  late final GeneratedColumn<String> articulationTip = GeneratedColumn<String>(
    'articulation_tip',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _audioAssetMeta = const VerificationMeta(
    'audioAsset',
  );
  @override
  late final GeneratedColumn<String> audioAsset = GeneratedColumn<String>(
    'audio_asset',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _examplesJsonMeta = const VerificationMeta(
    'examplesJson',
  );
  @override
  late final GeneratedColumn<String> examplesJson = GeneratedColumn<String>(
    'examples_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    category,
    symbol,
    name,
    ipaGuide,
    articulationTip,
    audioAsset,
    examplesJson,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'phonetic_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<PhoneticItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('symbol')) {
      context.handle(
        _symbolMeta,
        symbol.isAcceptableOrUnknown(data['symbol']!, _symbolMeta),
      );
    } else if (isInserting) {
      context.missing(_symbolMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('ipa_guide')) {
      context.handle(
        _ipaGuideMeta,
        ipaGuide.isAcceptableOrUnknown(data['ipa_guide']!, _ipaGuideMeta),
      );
    }
    if (data.containsKey('articulation_tip')) {
      context.handle(
        _articulationTipMeta,
        articulationTip.isAcceptableOrUnknown(
          data['articulation_tip']!,
          _articulationTipMeta,
        ),
      );
    }
    if (data.containsKey('audio_asset')) {
      context.handle(
        _audioAssetMeta,
        audioAsset.isAcceptableOrUnknown(data['audio_asset']!, _audioAssetMeta),
      );
    }
    if (data.containsKey('examples_json')) {
      context.handle(
        _examplesJsonMeta,
        examplesJson.isAcceptableOrUnknown(
          data['examples_json']!,
          _examplesJsonMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PhoneticItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PhoneticItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      symbol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}symbol'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      ipaGuide: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ipa_guide'],
      )!,
      articulationTip: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}articulation_tip'],
      )!,
      audioAsset: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_asset'],
      ),
      examplesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}examples_json'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $PhoneticItemsTable createAlias(String alias) {
    return $PhoneticItemsTable(attachedDatabase, alias);
  }
}

class PhoneticItem extends DataClass implements Insertable<PhoneticItem> {
  final int id;

  /// 'letter' | 'vowel' | 'consonant'
  final String category;

  /// 如 'A', '/iː/', '/æ/'
  final String symbol;

  /// 名称或分组说明，如 '长元音' / '清辅音' / '元音字母'
  final String name;

  /// 音标或读音标注，如 '/eɪ/'
  final String ipaGuide;

  /// 口型与发音要领
  final String articulationTip;

  /// 静态音频路径（为空时走 Edge Neural TTS）
  final String? audioAsset;

  /// JSON 数组: [{"word":"apple","ipa":"/ˈæp.əl/","cn":"苹果"}]
  final String examplesJson;
  final int sortOrder;
  const PhoneticItem({
    required this.id,
    required this.category,
    required this.symbol,
    required this.name,
    required this.ipaGuide,
    required this.articulationTip,
    this.audioAsset,
    required this.examplesJson,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['category'] = Variable<String>(category);
    map['symbol'] = Variable<String>(symbol);
    map['name'] = Variable<String>(name);
    map['ipa_guide'] = Variable<String>(ipaGuide);
    map['articulation_tip'] = Variable<String>(articulationTip);
    if (!nullToAbsent || audioAsset != null) {
      map['audio_asset'] = Variable<String>(audioAsset);
    }
    map['examples_json'] = Variable<String>(examplesJson);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  PhoneticItemsCompanion toCompanion(bool nullToAbsent) {
    return PhoneticItemsCompanion(
      id: Value(id),
      category: Value(category),
      symbol: Value(symbol),
      name: Value(name),
      ipaGuide: Value(ipaGuide),
      articulationTip: Value(articulationTip),
      audioAsset: audioAsset == null && nullToAbsent
          ? const Value.absent()
          : Value(audioAsset),
      examplesJson: Value(examplesJson),
      sortOrder: Value(sortOrder),
    );
  }

  factory PhoneticItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PhoneticItem(
      id: serializer.fromJson<int>(json['id']),
      category: serializer.fromJson<String>(json['category']),
      symbol: serializer.fromJson<String>(json['symbol']),
      name: serializer.fromJson<String>(json['name']),
      ipaGuide: serializer.fromJson<String>(json['ipaGuide']),
      articulationTip: serializer.fromJson<String>(json['articulationTip']),
      audioAsset: serializer.fromJson<String?>(json['audioAsset']),
      examplesJson: serializer.fromJson<String>(json['examplesJson']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'category': serializer.toJson<String>(category),
      'symbol': serializer.toJson<String>(symbol),
      'name': serializer.toJson<String>(name),
      'ipaGuide': serializer.toJson<String>(ipaGuide),
      'articulationTip': serializer.toJson<String>(articulationTip),
      'audioAsset': serializer.toJson<String?>(audioAsset),
      'examplesJson': serializer.toJson<String>(examplesJson),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  PhoneticItem copyWith({
    int? id,
    String? category,
    String? symbol,
    String? name,
    String? ipaGuide,
    String? articulationTip,
    Value<String?> audioAsset = const Value.absent(),
    String? examplesJson,
    int? sortOrder,
  }) => PhoneticItem(
    id: id ?? this.id,
    category: category ?? this.category,
    symbol: symbol ?? this.symbol,
    name: name ?? this.name,
    ipaGuide: ipaGuide ?? this.ipaGuide,
    articulationTip: articulationTip ?? this.articulationTip,
    audioAsset: audioAsset.present ? audioAsset.value : this.audioAsset,
    examplesJson: examplesJson ?? this.examplesJson,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  PhoneticItem copyWithCompanion(PhoneticItemsCompanion data) {
    return PhoneticItem(
      id: data.id.present ? data.id.value : this.id,
      category: data.category.present ? data.category.value : this.category,
      symbol: data.symbol.present ? data.symbol.value : this.symbol,
      name: data.name.present ? data.name.value : this.name,
      ipaGuide: data.ipaGuide.present ? data.ipaGuide.value : this.ipaGuide,
      articulationTip: data.articulationTip.present
          ? data.articulationTip.value
          : this.articulationTip,
      audioAsset: data.audioAsset.present
          ? data.audioAsset.value
          : this.audioAsset,
      examplesJson: data.examplesJson.present
          ? data.examplesJson.value
          : this.examplesJson,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PhoneticItem(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('symbol: $symbol, ')
          ..write('name: $name, ')
          ..write('ipaGuide: $ipaGuide, ')
          ..write('articulationTip: $articulationTip, ')
          ..write('audioAsset: $audioAsset, ')
          ..write('examplesJson: $examplesJson, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    category,
    symbol,
    name,
    ipaGuide,
    articulationTip,
    audioAsset,
    examplesJson,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PhoneticItem &&
          other.id == this.id &&
          other.category == this.category &&
          other.symbol == this.symbol &&
          other.name == this.name &&
          other.ipaGuide == this.ipaGuide &&
          other.articulationTip == this.articulationTip &&
          other.audioAsset == this.audioAsset &&
          other.examplesJson == this.examplesJson &&
          other.sortOrder == this.sortOrder);
}

class PhoneticItemsCompanion extends UpdateCompanion<PhoneticItem> {
  final Value<int> id;
  final Value<String> category;
  final Value<String> symbol;
  final Value<String> name;
  final Value<String> ipaGuide;
  final Value<String> articulationTip;
  final Value<String?> audioAsset;
  final Value<String> examplesJson;
  final Value<int> sortOrder;
  const PhoneticItemsCompanion({
    this.id = const Value.absent(),
    this.category = const Value.absent(),
    this.symbol = const Value.absent(),
    this.name = const Value.absent(),
    this.ipaGuide = const Value.absent(),
    this.articulationTip = const Value.absent(),
    this.audioAsset = const Value.absent(),
    this.examplesJson = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  PhoneticItemsCompanion.insert({
    this.id = const Value.absent(),
    required String category,
    required String symbol,
    required String name,
    this.ipaGuide = const Value.absent(),
    this.articulationTip = const Value.absent(),
    this.audioAsset = const Value.absent(),
    this.examplesJson = const Value.absent(),
    this.sortOrder = const Value.absent(),
  }) : category = Value(category),
       symbol = Value(symbol),
       name = Value(name);
  static Insertable<PhoneticItem> custom({
    Expression<int>? id,
    Expression<String>? category,
    Expression<String>? symbol,
    Expression<String>? name,
    Expression<String>? ipaGuide,
    Expression<String>? articulationTip,
    Expression<String>? audioAsset,
    Expression<String>? examplesJson,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (category != null) 'category': category,
      if (symbol != null) 'symbol': symbol,
      if (name != null) 'name': name,
      if (ipaGuide != null) 'ipa_guide': ipaGuide,
      if (articulationTip != null) 'articulation_tip': articulationTip,
      if (audioAsset != null) 'audio_asset': audioAsset,
      if (examplesJson != null) 'examples_json': examplesJson,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  PhoneticItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? category,
    Value<String>? symbol,
    Value<String>? name,
    Value<String>? ipaGuide,
    Value<String>? articulationTip,
    Value<String?>? audioAsset,
    Value<String>? examplesJson,
    Value<int>? sortOrder,
  }) {
    return PhoneticItemsCompanion(
      id: id ?? this.id,
      category: category ?? this.category,
      symbol: symbol ?? this.symbol,
      name: name ?? this.name,
      ipaGuide: ipaGuide ?? this.ipaGuide,
      articulationTip: articulationTip ?? this.articulationTip,
      audioAsset: audioAsset ?? this.audioAsset,
      examplesJson: examplesJson ?? this.examplesJson,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (symbol.present) {
      map['symbol'] = Variable<String>(symbol.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (ipaGuide.present) {
      map['ipa_guide'] = Variable<String>(ipaGuide.value);
    }
    if (articulationTip.present) {
      map['articulation_tip'] = Variable<String>(articulationTip.value);
    }
    if (audioAsset.present) {
      map['audio_asset'] = Variable<String>(audioAsset.value);
    }
    if (examplesJson.present) {
      map['examples_json'] = Variable<String>(examplesJson.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PhoneticItemsCompanion(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('symbol: $symbol, ')
          ..write('name: $name, ')
          ..write('ipaGuide: $ipaGuide, ')
          ..write('articulationTip: $articulationTip, ')
          ..write('audioAsset: $audioAsset, ')
          ..write('examplesJson: $examplesJson, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $PartsOfSpeechTable extends PartsOfSpeech
    with TableInfo<$PartsOfSpeechTable, PartsOfSpeechData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PartsOfSpeechTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameCnMeta = const VerificationMeta('nameCn');
  @override
  late final GeneratedColumn<String> nameCn = GeneratedColumn<String>(
    'name_cn',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rulesMdMeta = const VerificationMeta(
    'rulesMd',
  );
  @override
  late final GeneratedColumn<String> rulesMd = GeneratedColumn<String>(
    'rules_md',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _examplesJsonMeta = const VerificationMeta(
    'examplesJson',
  );
  @override
  late final GeneratedColumn<String> examplesJson = GeneratedColumn<String>(
    'examples_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    nameEn,
    nameCn,
    summary,
    rulesMd,
    examplesJson,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'parts_of_speech';
  @override
  VerificationContext validateIntegrity(
    Insertable<PartsOfSpeechData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('name_cn')) {
      context.handle(
        _nameCnMeta,
        nameCn.isAcceptableOrUnknown(data['name_cn']!, _nameCnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameCnMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('rules_md')) {
      context.handle(
        _rulesMdMeta,
        rulesMd.isAcceptableOrUnknown(data['rules_md']!, _rulesMdMeta),
      );
    } else if (isInserting) {
      context.missing(_rulesMdMeta);
    }
    if (data.containsKey('examples_json')) {
      context.handle(
        _examplesJsonMeta,
        examplesJson.isAcceptableOrUnknown(
          data['examples_json']!,
          _examplesJsonMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PartsOfSpeechData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PartsOfSpeechData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      nameCn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_cn'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      rulesMd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rules_md'],
      )!,
      examplesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}examples_json'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $PartsOfSpeechTable createAlias(String alias) {
    return $PartsOfSpeechTable(attachedDatabase, alias);
  }
}

class PartsOfSpeechData extends DataClass
    implements Insertable<PartsOfSpeechData> {
  final int id;

  /// 如 'noun', 'verb', 'be_verb', 'adjective'
  final String code;
  final String nameEn;
  final String nameCn;
  final String summary;
  final String rulesMd;

  /// JSON 数组: [{"en":"...","cn":"...","note":"..."}]
  final String examplesJson;
  final int sortOrder;
  const PartsOfSpeechData({
    required this.id,
    required this.code,
    required this.nameEn,
    required this.nameCn,
    required this.summary,
    required this.rulesMd,
    required this.examplesJson,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['code'] = Variable<String>(code);
    map['name_en'] = Variable<String>(nameEn);
    map['name_cn'] = Variable<String>(nameCn);
    map['summary'] = Variable<String>(summary);
    map['rules_md'] = Variable<String>(rulesMd);
    map['examples_json'] = Variable<String>(examplesJson);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  PartsOfSpeechCompanion toCompanion(bool nullToAbsent) {
    return PartsOfSpeechCompanion(
      id: Value(id),
      code: Value(code),
      nameEn: Value(nameEn),
      nameCn: Value(nameCn),
      summary: Value(summary),
      rulesMd: Value(rulesMd),
      examplesJson: Value(examplesJson),
      sortOrder: Value(sortOrder),
    );
  }

  factory PartsOfSpeechData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PartsOfSpeechData(
      id: serializer.fromJson<int>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
      nameCn: serializer.fromJson<String>(json['nameCn']),
      summary: serializer.fromJson<String>(json['summary']),
      rulesMd: serializer.fromJson<String>(json['rulesMd']),
      examplesJson: serializer.fromJson<String>(json['examplesJson']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'code': serializer.toJson<String>(code),
      'nameEn': serializer.toJson<String>(nameEn),
      'nameCn': serializer.toJson<String>(nameCn),
      'summary': serializer.toJson<String>(summary),
      'rulesMd': serializer.toJson<String>(rulesMd),
      'examplesJson': serializer.toJson<String>(examplesJson),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  PartsOfSpeechData copyWith({
    int? id,
    String? code,
    String? nameEn,
    String? nameCn,
    String? summary,
    String? rulesMd,
    String? examplesJson,
    int? sortOrder,
  }) => PartsOfSpeechData(
    id: id ?? this.id,
    code: code ?? this.code,
    nameEn: nameEn ?? this.nameEn,
    nameCn: nameCn ?? this.nameCn,
    summary: summary ?? this.summary,
    rulesMd: rulesMd ?? this.rulesMd,
    examplesJson: examplesJson ?? this.examplesJson,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  PartsOfSpeechData copyWithCompanion(PartsOfSpeechCompanion data) {
    return PartsOfSpeechData(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      nameCn: data.nameCn.present ? data.nameCn.value : this.nameCn,
      summary: data.summary.present ? data.summary.value : this.summary,
      rulesMd: data.rulesMd.present ? data.rulesMd.value : this.rulesMd,
      examplesJson: data.examplesJson.present
          ? data.examplesJson.value
          : this.examplesJson,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PartsOfSpeechData(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameCn: $nameCn, ')
          ..write('summary: $summary, ')
          ..write('rulesMd: $rulesMd, ')
          ..write('examplesJson: $examplesJson, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    code,
    nameEn,
    nameCn,
    summary,
    rulesMd,
    examplesJson,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PartsOfSpeechData &&
          other.id == this.id &&
          other.code == this.code &&
          other.nameEn == this.nameEn &&
          other.nameCn == this.nameCn &&
          other.summary == this.summary &&
          other.rulesMd == this.rulesMd &&
          other.examplesJson == this.examplesJson &&
          other.sortOrder == this.sortOrder);
}

class PartsOfSpeechCompanion extends UpdateCompanion<PartsOfSpeechData> {
  final Value<int> id;
  final Value<String> code;
  final Value<String> nameEn;
  final Value<String> nameCn;
  final Value<String> summary;
  final Value<String> rulesMd;
  final Value<String> examplesJson;
  final Value<int> sortOrder;
  const PartsOfSpeechCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.nameCn = const Value.absent(),
    this.summary = const Value.absent(),
    this.rulesMd = const Value.absent(),
    this.examplesJson = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  PartsOfSpeechCompanion.insert({
    this.id = const Value.absent(),
    required String code,
    required String nameEn,
    required String nameCn,
    required String summary,
    required String rulesMd,
    this.examplesJson = const Value.absent(),
    this.sortOrder = const Value.absent(),
  }) : code = Value(code),
       nameEn = Value(nameEn),
       nameCn = Value(nameCn),
       summary = Value(summary),
       rulesMd = Value(rulesMd);
  static Insertable<PartsOfSpeechData> custom({
    Expression<int>? id,
    Expression<String>? code,
    Expression<String>? nameEn,
    Expression<String>? nameCn,
    Expression<String>? summary,
    Expression<String>? rulesMd,
    Expression<String>? examplesJson,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (nameEn != null) 'name_en': nameEn,
      if (nameCn != null) 'name_cn': nameCn,
      if (summary != null) 'summary': summary,
      if (rulesMd != null) 'rules_md': rulesMd,
      if (examplesJson != null) 'examples_json': examplesJson,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  PartsOfSpeechCompanion copyWith({
    Value<int>? id,
    Value<String>? code,
    Value<String>? nameEn,
    Value<String>? nameCn,
    Value<String>? summary,
    Value<String>? rulesMd,
    Value<String>? examplesJson,
    Value<int>? sortOrder,
  }) {
    return PartsOfSpeechCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      nameEn: nameEn ?? this.nameEn,
      nameCn: nameCn ?? this.nameCn,
      summary: summary ?? this.summary,
      rulesMd: rulesMd ?? this.rulesMd,
      examplesJson: examplesJson ?? this.examplesJson,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (nameCn.present) {
      map['name_cn'] = Variable<String>(nameCn.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (rulesMd.present) {
      map['rules_md'] = Variable<String>(rulesMd.value);
    }
    if (examplesJson.present) {
      map['examples_json'] = Variable<String>(examplesJson.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PartsOfSpeechCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameCn: $nameCn, ')
          ..write('summary: $summary, ')
          ..write('rulesMd: $rulesMd, ')
          ..write('examplesJson: $examplesJson, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $GrammarChaptersTable extends GrammarChapters
    with TableInfo<$GrammarChaptersTable, GrammarChapter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GrammarChaptersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<int> parentId = GeneratedColumn<int>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('A1'),
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMdMeta = const VerificationMeta(
    'contentMd',
  );
  @override
  late final GeneratedColumn<String> contentMd = GeneratedColumn<String>(
    'content_md',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _examplesJsonMeta = const VerificationMeta(
    'examplesJson',
  );
  @override
  late final GeneratedColumn<String> examplesJson = GeneratedColumn<String>(
    'examples_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    slug,
    parentId,
    title,
    level,
    summary,
    contentMd,
    examplesJson,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'grammar_chapters';
  @override
  VerificationContext validateIntegrity(
    Insertable<GrammarChapter> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('content_md')) {
      context.handle(
        _contentMdMeta,
        contentMd.isAcceptableOrUnknown(data['content_md']!, _contentMdMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMdMeta);
    }
    if (data.containsKey('examples_json')) {
      context.handle(
        _examplesJsonMeta,
        examplesJson.isAcceptableOrUnknown(
          data['examples_json']!,
          _examplesJsonMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GrammarChapter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GrammarChapter(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parent_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      contentMd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_md'],
      )!,
      examplesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}examples_json'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $GrammarChaptersTable createAlias(String alias) {
    return $GrammarChaptersTable(attachedDatabase, alias);
  }
}

class GrammarChapter extends DataClass implements Insertable<GrammarChapter> {
  final int id;
  final String slug;
  final int? parentId;
  final String title;

  /// 'A1' | 'A2' | 'B1' | 'B2' | 'C1'
  final String level;
  final String summary;
  final String contentMd;

  /// JSON 数组: [{"en":"...","cn":"...","highlight":"..."}]
  final String examplesJson;
  final int sortOrder;
  const GrammarChapter({
    required this.id,
    required this.slug,
    this.parentId,
    required this.title,
    required this.level,
    required this.summary,
    required this.contentMd,
    required this.examplesJson,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['slug'] = Variable<String>(slug);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<int>(parentId);
    }
    map['title'] = Variable<String>(title);
    map['level'] = Variable<String>(level);
    map['summary'] = Variable<String>(summary);
    map['content_md'] = Variable<String>(contentMd);
    map['examples_json'] = Variable<String>(examplesJson);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  GrammarChaptersCompanion toCompanion(bool nullToAbsent) {
    return GrammarChaptersCompanion(
      id: Value(id),
      slug: Value(slug),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      title: Value(title),
      level: Value(level),
      summary: Value(summary),
      contentMd: Value(contentMd),
      examplesJson: Value(examplesJson),
      sortOrder: Value(sortOrder),
    );
  }

  factory GrammarChapter.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GrammarChapter(
      id: serializer.fromJson<int>(json['id']),
      slug: serializer.fromJson<String>(json['slug']),
      parentId: serializer.fromJson<int?>(json['parentId']),
      title: serializer.fromJson<String>(json['title']),
      level: serializer.fromJson<String>(json['level']),
      summary: serializer.fromJson<String>(json['summary']),
      contentMd: serializer.fromJson<String>(json['contentMd']),
      examplesJson: serializer.fromJson<String>(json['examplesJson']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'slug': serializer.toJson<String>(slug),
      'parentId': serializer.toJson<int?>(parentId),
      'title': serializer.toJson<String>(title),
      'level': serializer.toJson<String>(level),
      'summary': serializer.toJson<String>(summary),
      'contentMd': serializer.toJson<String>(contentMd),
      'examplesJson': serializer.toJson<String>(examplesJson),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  GrammarChapter copyWith({
    int? id,
    String? slug,
    Value<int?> parentId = const Value.absent(),
    String? title,
    String? level,
    String? summary,
    String? contentMd,
    String? examplesJson,
    int? sortOrder,
  }) => GrammarChapter(
    id: id ?? this.id,
    slug: slug ?? this.slug,
    parentId: parentId.present ? parentId.value : this.parentId,
    title: title ?? this.title,
    level: level ?? this.level,
    summary: summary ?? this.summary,
    contentMd: contentMd ?? this.contentMd,
    examplesJson: examplesJson ?? this.examplesJson,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  GrammarChapter copyWithCompanion(GrammarChaptersCompanion data) {
    return GrammarChapter(
      id: data.id.present ? data.id.value : this.id,
      slug: data.slug.present ? data.slug.value : this.slug,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      title: data.title.present ? data.title.value : this.title,
      level: data.level.present ? data.level.value : this.level,
      summary: data.summary.present ? data.summary.value : this.summary,
      contentMd: data.contentMd.present ? data.contentMd.value : this.contentMd,
      examplesJson: data.examplesJson.present
          ? data.examplesJson.value
          : this.examplesJson,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GrammarChapter(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('parentId: $parentId, ')
          ..write('title: $title, ')
          ..write('level: $level, ')
          ..write('summary: $summary, ')
          ..write('contentMd: $contentMd, ')
          ..write('examplesJson: $examplesJson, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    slug,
    parentId,
    title,
    level,
    summary,
    contentMd,
    examplesJson,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GrammarChapter &&
          other.id == this.id &&
          other.slug == this.slug &&
          other.parentId == this.parentId &&
          other.title == this.title &&
          other.level == this.level &&
          other.summary == this.summary &&
          other.contentMd == this.contentMd &&
          other.examplesJson == this.examplesJson &&
          other.sortOrder == this.sortOrder);
}

class GrammarChaptersCompanion extends UpdateCompanion<GrammarChapter> {
  final Value<int> id;
  final Value<String> slug;
  final Value<int?> parentId;
  final Value<String> title;
  final Value<String> level;
  final Value<String> summary;
  final Value<String> contentMd;
  final Value<String> examplesJson;
  final Value<int> sortOrder;
  const GrammarChaptersCompanion({
    this.id = const Value.absent(),
    this.slug = const Value.absent(),
    this.parentId = const Value.absent(),
    this.title = const Value.absent(),
    this.level = const Value.absent(),
    this.summary = const Value.absent(),
    this.contentMd = const Value.absent(),
    this.examplesJson = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  GrammarChaptersCompanion.insert({
    this.id = const Value.absent(),
    required String slug,
    this.parentId = const Value.absent(),
    required String title,
    this.level = const Value.absent(),
    required String summary,
    required String contentMd,
    this.examplesJson = const Value.absent(),
    this.sortOrder = const Value.absent(),
  }) : slug = Value(slug),
       title = Value(title),
       summary = Value(summary),
       contentMd = Value(contentMd);
  static Insertable<GrammarChapter> custom({
    Expression<int>? id,
    Expression<String>? slug,
    Expression<int>? parentId,
    Expression<String>? title,
    Expression<String>? level,
    Expression<String>? summary,
    Expression<String>? contentMd,
    Expression<String>? examplesJson,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (slug != null) 'slug': slug,
      if (parentId != null) 'parent_id': parentId,
      if (title != null) 'title': title,
      if (level != null) 'level': level,
      if (summary != null) 'summary': summary,
      if (contentMd != null) 'content_md': contentMd,
      if (examplesJson != null) 'examples_json': examplesJson,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  GrammarChaptersCompanion copyWith({
    Value<int>? id,
    Value<String>? slug,
    Value<int?>? parentId,
    Value<String>? title,
    Value<String>? level,
    Value<String>? summary,
    Value<String>? contentMd,
    Value<String>? examplesJson,
    Value<int>? sortOrder,
  }) {
    return GrammarChaptersCompanion(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      parentId: parentId ?? this.parentId,
      title: title ?? this.title,
      level: level ?? this.level,
      summary: summary ?? this.summary,
      contentMd: contentMd ?? this.contentMd,
      examplesJson: examplesJson ?? this.examplesJson,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<int>(parentId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (contentMd.present) {
      map['content_md'] = Variable<String>(contentMd.value);
    }
    if (examplesJson.present) {
      map['examples_json'] = Variable<String>(examplesJson.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GrammarChaptersCompanion(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('parentId: $parentId, ')
          ..write('title: $title, ')
          ..write('level: $level, ')
          ..write('summary: $summary, ')
          ..write('contentMd: $contentMd, ')
          ..write('examplesJson: $examplesJson, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $WordsTable extends Words with TableInfo<$WordsTable, Word> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _wordMeta = const VerificationMeta('word');
  @override
  late final GeneratedColumn<String> word = GeneratedColumn<String>(
    'word',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _phoneticMeta = const VerificationMeta(
    'phonetic',
  );
  @override
  late final GeneratedColumn<String> phonetic = GeneratedColumn<String>(
    'phonetic',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _phoneticUsMeta = const VerificationMeta(
    'phoneticUs',
  );
  @override
  late final GeneratedColumn<String> phoneticUs = GeneratedColumn<String>(
    'phonetic_us',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _phoneticUkMeta = const VerificationMeta(
    'phoneticUk',
  );
  @override
  late final GeneratedColumn<String> phoneticUk = GeneratedColumn<String>(
    'phonetic_uk',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _partOfSpeechMeta = const VerificationMeta(
    'partOfSpeech',
  );
  @override
  late final GeneratedColumn<String> partOfSpeech = GeneratedColumn<String>(
    'part_of_speech',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _posTagsJsonMeta = const VerificationMeta(
    'posTagsJson',
  );
  @override
  late final GeneratedColumn<String> posTagsJson = GeneratedColumn<String>(
    'pos_tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _enDefinitionMeta = const VerificationMeta(
    'enDefinition',
  );
  @override
  late final GeneratedColumn<String> enDefinition = GeneratedColumn<String>(
    'en_definition',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _cnDefinitionMeta = const VerificationMeta(
    'cnDefinition',
  );
  @override
  late final GeneratedColumn<String> cnDefinition = GeneratedColumn<String>(
    'cn_definition',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _examTagsMeta = const VerificationMeta(
    'examTags',
  );
  @override
  late final GeneratedColumn<String> examTags = GeneratedColumn<String>(
    'exam_tags',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _exampleEnMeta = const VerificationMeta(
    'exampleEn',
  );
  @override
  late final GeneratedColumn<String> exampleEn = GeneratedColumn<String>(
    'example_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _exampleZhMeta = const VerificationMeta(
    'exampleZh',
  );
  @override
  late final GeneratedColumn<String> exampleZh = GeneratedColumn<String>(
    'example_zh',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _funMnemonicMeta = const VerificationMeta(
    'funMnemonic',
  );
  @override
  late final GeneratedColumn<String> funMnemonic = GeneratedColumn<String>(
    'fun_mnemonic',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _memoryTipsMeta = const VerificationMeta(
    'memoryTips',
  );
  @override
  late final GeneratedColumn<String> memoryTips = GeneratedColumn<String>(
    'memory_tips',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('CET4'),
  );
  static const VerificationMeta _frequencyRankMeta = const VerificationMeta(
    'frequencyRank',
  );
  @override
  late final GeneratedColumn<int> frequencyRank = GeneratedColumn<int>(
    'frequency_rank',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(9999),
  );
  static const VerificationMeta _lexiconVersionMeta = const VerificationMeta(
    'lexiconVersion',
  );
  @override
  late final GeneratedColumn<String> lexiconVersion = GeneratedColumn<String>(
    'lexicon_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _audioUsUrlMeta = const VerificationMeta(
    'audioUsUrl',
  );
  @override
  late final GeneratedColumn<String> audioUsUrl = GeneratedColumn<String>(
    'audio_us_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioUkUrlMeta = const VerificationMeta(
    'audioUkUrl',
  );
  @override
  late final GeneratedColumn<String> audioUkUrl = GeneratedColumn<String>(
    'audio_uk_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    word,
    phonetic,
    phoneticUs,
    phoneticUk,
    partOfSpeech,
    posTagsJson,
    enDefinition,
    cnDefinition,
    examTags,
    exampleEn,
    exampleZh,
    funMnemonic,
    memoryTips,
    level,
    frequencyRank,
    lexiconVersion,
    audioUsUrl,
    audioUkUrl,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'words';
  @override
  VerificationContext validateIntegrity(
    Insertable<Word> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('word')) {
      context.handle(
        _wordMeta,
        word.isAcceptableOrUnknown(data['word']!, _wordMeta),
      );
    } else if (isInserting) {
      context.missing(_wordMeta);
    }
    if (data.containsKey('phonetic')) {
      context.handle(
        _phoneticMeta,
        phonetic.isAcceptableOrUnknown(data['phonetic']!, _phoneticMeta),
      );
    }
    if (data.containsKey('phonetic_us')) {
      context.handle(
        _phoneticUsMeta,
        phoneticUs.isAcceptableOrUnknown(data['phonetic_us']!, _phoneticUsMeta),
      );
    }
    if (data.containsKey('phonetic_uk')) {
      context.handle(
        _phoneticUkMeta,
        phoneticUk.isAcceptableOrUnknown(data['phonetic_uk']!, _phoneticUkMeta),
      );
    }
    if (data.containsKey('part_of_speech')) {
      context.handle(
        _partOfSpeechMeta,
        partOfSpeech.isAcceptableOrUnknown(
          data['part_of_speech']!,
          _partOfSpeechMeta,
        ),
      );
    }
    if (data.containsKey('pos_tags_json')) {
      context.handle(
        _posTagsJsonMeta,
        posTagsJson.isAcceptableOrUnknown(
          data['pos_tags_json']!,
          _posTagsJsonMeta,
        ),
      );
    }
    if (data.containsKey('en_definition')) {
      context.handle(
        _enDefinitionMeta,
        enDefinition.isAcceptableOrUnknown(
          data['en_definition']!,
          _enDefinitionMeta,
        ),
      );
    }
    if (data.containsKey('cn_definition')) {
      context.handle(
        _cnDefinitionMeta,
        cnDefinition.isAcceptableOrUnknown(
          data['cn_definition']!,
          _cnDefinitionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cnDefinitionMeta);
    }
    if (data.containsKey('exam_tags')) {
      context.handle(
        _examTagsMeta,
        examTags.isAcceptableOrUnknown(data['exam_tags']!, _examTagsMeta),
      );
    }
    if (data.containsKey('example_en')) {
      context.handle(
        _exampleEnMeta,
        exampleEn.isAcceptableOrUnknown(data['example_en']!, _exampleEnMeta),
      );
    }
    if (data.containsKey('example_zh')) {
      context.handle(
        _exampleZhMeta,
        exampleZh.isAcceptableOrUnknown(data['example_zh']!, _exampleZhMeta),
      );
    }
    if (data.containsKey('fun_mnemonic')) {
      context.handle(
        _funMnemonicMeta,
        funMnemonic.isAcceptableOrUnknown(
          data['fun_mnemonic']!,
          _funMnemonicMeta,
        ),
      );
    }
    if (data.containsKey('memory_tips')) {
      context.handle(
        _memoryTipsMeta,
        memoryTips.isAcceptableOrUnknown(data['memory_tips']!, _memoryTipsMeta),
      );
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    }
    if (data.containsKey('frequency_rank')) {
      context.handle(
        _frequencyRankMeta,
        frequencyRank.isAcceptableOrUnknown(
          data['frequency_rank']!,
          _frequencyRankMeta,
        ),
      );
    }
    if (data.containsKey('lexicon_version')) {
      context.handle(
        _lexiconVersionMeta,
        lexiconVersion.isAcceptableOrUnknown(
          data['lexicon_version']!,
          _lexiconVersionMeta,
        ),
      );
    }
    if (data.containsKey('audio_us_url')) {
      context.handle(
        _audioUsUrlMeta,
        audioUsUrl.isAcceptableOrUnknown(
          data['audio_us_url']!,
          _audioUsUrlMeta,
        ),
      );
    }
    if (data.containsKey('audio_uk_url')) {
      context.handle(
        _audioUkUrlMeta,
        audioUkUrl.isAcceptableOrUnknown(
          data['audio_uk_url']!,
          _audioUkUrlMeta,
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
  Word map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Word(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      word: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word'],
      )!,
      phonetic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phonetic'],
      )!,
      phoneticUs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phonetic_us'],
      )!,
      phoneticUk: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phonetic_uk'],
      )!,
      partOfSpeech: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}part_of_speech'],
      )!,
      posTagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pos_tags_json'],
      )!,
      enDefinition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}en_definition'],
      )!,
      cnDefinition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cn_definition'],
      )!,
      examTags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam_tags'],
      )!,
      exampleEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_en'],
      )!,
      exampleZh: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_zh'],
      )!,
      funMnemonic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fun_mnemonic'],
      )!,
      memoryTips: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memory_tips'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      frequencyRank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}frequency_rank'],
      )!,
      lexiconVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lexicon_version'],
      )!,
      audioUsUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_us_url'],
      ),
      audioUkUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_uk_url'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $WordsTable createAlias(String alias) {
    return $WordsTable(attachedDatabase, alias);
  }
}

class Word extends DataClass implements Insertable<Word> {
  final int id;
  final String word;

  /// 标准音标（如 /ɪɡˈzɑːmpl/）
  final String phonetic;
  final String phoneticUs;
  final String phoneticUk;

  /// 词性展示串（如 "n. / v."）
  final String partOfSpeech;

  /// JSON 数组: ["n.", "v."]
  final String posTagsJson;

  /// 英文释义（可选）
  final String enDefinition;

  /// 中文释义
  final String cnDefinition;

  /// 四六级/考试标记，如 'CET4' | 'CET6' | 'CET4/CET6'
  final String examTags;

  /// 例句英文（第 2 步留空，第 3 步补充）
  final String exampleEn;

  /// 例句中文（第 2 步留空，第 3 步补充）
  final String exampleZh;

  /// 趣味记忆法（第 2 步留空，第 3 步补充）
  final String funMnemonic;

  /// 记忆技巧（第 2 步留空，第 3 步补充）
  final String memoryTips;

  /// 难度/词书标签（兼容既有读取方，与 examTags 保持同步）
  final String level;
  final int frequencyRank;

  /// 所属词库版本号（如 '2026.12.1'）
  final String lexiconVersion;
  final String? audioUsUrl;
  final String? audioUkUrl;
  final DateTime createdAt;
  const Word({
    required this.id,
    required this.word,
    required this.phonetic,
    required this.phoneticUs,
    required this.phoneticUk,
    required this.partOfSpeech,
    required this.posTagsJson,
    required this.enDefinition,
    required this.cnDefinition,
    required this.examTags,
    required this.exampleEn,
    required this.exampleZh,
    required this.funMnemonic,
    required this.memoryTips,
    required this.level,
    required this.frequencyRank,
    required this.lexiconVersion,
    this.audioUsUrl,
    this.audioUkUrl,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['word'] = Variable<String>(word);
    map['phonetic'] = Variable<String>(phonetic);
    map['phonetic_us'] = Variable<String>(phoneticUs);
    map['phonetic_uk'] = Variable<String>(phoneticUk);
    map['part_of_speech'] = Variable<String>(partOfSpeech);
    map['pos_tags_json'] = Variable<String>(posTagsJson);
    map['en_definition'] = Variable<String>(enDefinition);
    map['cn_definition'] = Variable<String>(cnDefinition);
    map['exam_tags'] = Variable<String>(examTags);
    map['example_en'] = Variable<String>(exampleEn);
    map['example_zh'] = Variable<String>(exampleZh);
    map['fun_mnemonic'] = Variable<String>(funMnemonic);
    map['memory_tips'] = Variable<String>(memoryTips);
    map['level'] = Variable<String>(level);
    map['frequency_rank'] = Variable<int>(frequencyRank);
    map['lexicon_version'] = Variable<String>(lexiconVersion);
    if (!nullToAbsent || audioUsUrl != null) {
      map['audio_us_url'] = Variable<String>(audioUsUrl);
    }
    if (!nullToAbsent || audioUkUrl != null) {
      map['audio_uk_url'] = Variable<String>(audioUkUrl);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  WordsCompanion toCompanion(bool nullToAbsent) {
    return WordsCompanion(
      id: Value(id),
      word: Value(word),
      phonetic: Value(phonetic),
      phoneticUs: Value(phoneticUs),
      phoneticUk: Value(phoneticUk),
      partOfSpeech: Value(partOfSpeech),
      posTagsJson: Value(posTagsJson),
      enDefinition: Value(enDefinition),
      cnDefinition: Value(cnDefinition),
      examTags: Value(examTags),
      exampleEn: Value(exampleEn),
      exampleZh: Value(exampleZh),
      funMnemonic: Value(funMnemonic),
      memoryTips: Value(memoryTips),
      level: Value(level),
      frequencyRank: Value(frequencyRank),
      lexiconVersion: Value(lexiconVersion),
      audioUsUrl: audioUsUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(audioUsUrl),
      audioUkUrl: audioUkUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(audioUkUrl),
      createdAt: Value(createdAt),
    );
  }

  factory Word.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Word(
      id: serializer.fromJson<int>(json['id']),
      word: serializer.fromJson<String>(json['word']),
      phonetic: serializer.fromJson<String>(json['phonetic']),
      phoneticUs: serializer.fromJson<String>(json['phoneticUs']),
      phoneticUk: serializer.fromJson<String>(json['phoneticUk']),
      partOfSpeech: serializer.fromJson<String>(json['partOfSpeech']),
      posTagsJson: serializer.fromJson<String>(json['posTagsJson']),
      enDefinition: serializer.fromJson<String>(json['enDefinition']),
      cnDefinition: serializer.fromJson<String>(json['cnDefinition']),
      examTags: serializer.fromJson<String>(json['examTags']),
      exampleEn: serializer.fromJson<String>(json['exampleEn']),
      exampleZh: serializer.fromJson<String>(json['exampleZh']),
      funMnemonic: serializer.fromJson<String>(json['funMnemonic']),
      memoryTips: serializer.fromJson<String>(json['memoryTips']),
      level: serializer.fromJson<String>(json['level']),
      frequencyRank: serializer.fromJson<int>(json['frequencyRank']),
      lexiconVersion: serializer.fromJson<String>(json['lexiconVersion']),
      audioUsUrl: serializer.fromJson<String?>(json['audioUsUrl']),
      audioUkUrl: serializer.fromJson<String?>(json['audioUkUrl']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'word': serializer.toJson<String>(word),
      'phonetic': serializer.toJson<String>(phonetic),
      'phoneticUs': serializer.toJson<String>(phoneticUs),
      'phoneticUk': serializer.toJson<String>(phoneticUk),
      'partOfSpeech': serializer.toJson<String>(partOfSpeech),
      'posTagsJson': serializer.toJson<String>(posTagsJson),
      'enDefinition': serializer.toJson<String>(enDefinition),
      'cnDefinition': serializer.toJson<String>(cnDefinition),
      'examTags': serializer.toJson<String>(examTags),
      'exampleEn': serializer.toJson<String>(exampleEn),
      'exampleZh': serializer.toJson<String>(exampleZh),
      'funMnemonic': serializer.toJson<String>(funMnemonic),
      'memoryTips': serializer.toJson<String>(memoryTips),
      'level': serializer.toJson<String>(level),
      'frequencyRank': serializer.toJson<int>(frequencyRank),
      'lexiconVersion': serializer.toJson<String>(lexiconVersion),
      'audioUsUrl': serializer.toJson<String?>(audioUsUrl),
      'audioUkUrl': serializer.toJson<String?>(audioUkUrl),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Word copyWith({
    int? id,
    String? word,
    String? phonetic,
    String? phoneticUs,
    String? phoneticUk,
    String? partOfSpeech,
    String? posTagsJson,
    String? enDefinition,
    String? cnDefinition,
    String? examTags,
    String? exampleEn,
    String? exampleZh,
    String? funMnemonic,
    String? memoryTips,
    String? level,
    int? frequencyRank,
    String? lexiconVersion,
    Value<String?> audioUsUrl = const Value.absent(),
    Value<String?> audioUkUrl = const Value.absent(),
    DateTime? createdAt,
  }) => Word(
    id: id ?? this.id,
    word: word ?? this.word,
    phonetic: phonetic ?? this.phonetic,
    phoneticUs: phoneticUs ?? this.phoneticUs,
    phoneticUk: phoneticUk ?? this.phoneticUk,
    partOfSpeech: partOfSpeech ?? this.partOfSpeech,
    posTagsJson: posTagsJson ?? this.posTagsJson,
    enDefinition: enDefinition ?? this.enDefinition,
    cnDefinition: cnDefinition ?? this.cnDefinition,
    examTags: examTags ?? this.examTags,
    exampleEn: exampleEn ?? this.exampleEn,
    exampleZh: exampleZh ?? this.exampleZh,
    funMnemonic: funMnemonic ?? this.funMnemonic,
    memoryTips: memoryTips ?? this.memoryTips,
    level: level ?? this.level,
    frequencyRank: frequencyRank ?? this.frequencyRank,
    lexiconVersion: lexiconVersion ?? this.lexiconVersion,
    audioUsUrl: audioUsUrl.present ? audioUsUrl.value : this.audioUsUrl,
    audioUkUrl: audioUkUrl.present ? audioUkUrl.value : this.audioUkUrl,
    createdAt: createdAt ?? this.createdAt,
  );
  Word copyWithCompanion(WordsCompanion data) {
    return Word(
      id: data.id.present ? data.id.value : this.id,
      word: data.word.present ? data.word.value : this.word,
      phonetic: data.phonetic.present ? data.phonetic.value : this.phonetic,
      phoneticUs: data.phoneticUs.present
          ? data.phoneticUs.value
          : this.phoneticUs,
      phoneticUk: data.phoneticUk.present
          ? data.phoneticUk.value
          : this.phoneticUk,
      partOfSpeech: data.partOfSpeech.present
          ? data.partOfSpeech.value
          : this.partOfSpeech,
      posTagsJson: data.posTagsJson.present
          ? data.posTagsJson.value
          : this.posTagsJson,
      enDefinition: data.enDefinition.present
          ? data.enDefinition.value
          : this.enDefinition,
      cnDefinition: data.cnDefinition.present
          ? data.cnDefinition.value
          : this.cnDefinition,
      examTags: data.examTags.present ? data.examTags.value : this.examTags,
      exampleEn: data.exampleEn.present ? data.exampleEn.value : this.exampleEn,
      exampleZh: data.exampleZh.present ? data.exampleZh.value : this.exampleZh,
      funMnemonic: data.funMnemonic.present
          ? data.funMnemonic.value
          : this.funMnemonic,
      memoryTips: data.memoryTips.present
          ? data.memoryTips.value
          : this.memoryTips,
      level: data.level.present ? data.level.value : this.level,
      frequencyRank: data.frequencyRank.present
          ? data.frequencyRank.value
          : this.frequencyRank,
      lexiconVersion: data.lexiconVersion.present
          ? data.lexiconVersion.value
          : this.lexiconVersion,
      audioUsUrl: data.audioUsUrl.present
          ? data.audioUsUrl.value
          : this.audioUsUrl,
      audioUkUrl: data.audioUkUrl.present
          ? data.audioUkUrl.value
          : this.audioUkUrl,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Word(')
          ..write('id: $id, ')
          ..write('word: $word, ')
          ..write('phonetic: $phonetic, ')
          ..write('phoneticUs: $phoneticUs, ')
          ..write('phoneticUk: $phoneticUk, ')
          ..write('partOfSpeech: $partOfSpeech, ')
          ..write('posTagsJson: $posTagsJson, ')
          ..write('enDefinition: $enDefinition, ')
          ..write('cnDefinition: $cnDefinition, ')
          ..write('examTags: $examTags, ')
          ..write('exampleEn: $exampleEn, ')
          ..write('exampleZh: $exampleZh, ')
          ..write('funMnemonic: $funMnemonic, ')
          ..write('memoryTips: $memoryTips, ')
          ..write('level: $level, ')
          ..write('frequencyRank: $frequencyRank, ')
          ..write('lexiconVersion: $lexiconVersion, ')
          ..write('audioUsUrl: $audioUsUrl, ')
          ..write('audioUkUrl: $audioUkUrl, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    word,
    phonetic,
    phoneticUs,
    phoneticUk,
    partOfSpeech,
    posTagsJson,
    enDefinition,
    cnDefinition,
    examTags,
    exampleEn,
    exampleZh,
    funMnemonic,
    memoryTips,
    level,
    frequencyRank,
    lexiconVersion,
    audioUsUrl,
    audioUkUrl,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Word &&
          other.id == this.id &&
          other.word == this.word &&
          other.phonetic == this.phonetic &&
          other.phoneticUs == this.phoneticUs &&
          other.phoneticUk == this.phoneticUk &&
          other.partOfSpeech == this.partOfSpeech &&
          other.posTagsJson == this.posTagsJson &&
          other.enDefinition == this.enDefinition &&
          other.cnDefinition == this.cnDefinition &&
          other.examTags == this.examTags &&
          other.exampleEn == this.exampleEn &&
          other.exampleZh == this.exampleZh &&
          other.funMnemonic == this.funMnemonic &&
          other.memoryTips == this.memoryTips &&
          other.level == this.level &&
          other.frequencyRank == this.frequencyRank &&
          other.lexiconVersion == this.lexiconVersion &&
          other.audioUsUrl == this.audioUsUrl &&
          other.audioUkUrl == this.audioUkUrl &&
          other.createdAt == this.createdAt);
}

class WordsCompanion extends UpdateCompanion<Word> {
  final Value<int> id;
  final Value<String> word;
  final Value<String> phonetic;
  final Value<String> phoneticUs;
  final Value<String> phoneticUk;
  final Value<String> partOfSpeech;
  final Value<String> posTagsJson;
  final Value<String> enDefinition;
  final Value<String> cnDefinition;
  final Value<String> examTags;
  final Value<String> exampleEn;
  final Value<String> exampleZh;
  final Value<String> funMnemonic;
  final Value<String> memoryTips;
  final Value<String> level;
  final Value<int> frequencyRank;
  final Value<String> lexiconVersion;
  final Value<String?> audioUsUrl;
  final Value<String?> audioUkUrl;
  final Value<DateTime> createdAt;
  const WordsCompanion({
    this.id = const Value.absent(),
    this.word = const Value.absent(),
    this.phonetic = const Value.absent(),
    this.phoneticUs = const Value.absent(),
    this.phoneticUk = const Value.absent(),
    this.partOfSpeech = const Value.absent(),
    this.posTagsJson = const Value.absent(),
    this.enDefinition = const Value.absent(),
    this.cnDefinition = const Value.absent(),
    this.examTags = const Value.absent(),
    this.exampleEn = const Value.absent(),
    this.exampleZh = const Value.absent(),
    this.funMnemonic = const Value.absent(),
    this.memoryTips = const Value.absent(),
    this.level = const Value.absent(),
    this.frequencyRank = const Value.absent(),
    this.lexiconVersion = const Value.absent(),
    this.audioUsUrl = const Value.absent(),
    this.audioUkUrl = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  WordsCompanion.insert({
    this.id = const Value.absent(),
    required String word,
    this.phonetic = const Value.absent(),
    this.phoneticUs = const Value.absent(),
    this.phoneticUk = const Value.absent(),
    this.partOfSpeech = const Value.absent(),
    this.posTagsJson = const Value.absent(),
    this.enDefinition = const Value.absent(),
    required String cnDefinition,
    this.examTags = const Value.absent(),
    this.exampleEn = const Value.absent(),
    this.exampleZh = const Value.absent(),
    this.funMnemonic = const Value.absent(),
    this.memoryTips = const Value.absent(),
    this.level = const Value.absent(),
    this.frequencyRank = const Value.absent(),
    this.lexiconVersion = const Value.absent(),
    this.audioUsUrl = const Value.absent(),
    this.audioUkUrl = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : word = Value(word),
       cnDefinition = Value(cnDefinition);
  static Insertable<Word> custom({
    Expression<int>? id,
    Expression<String>? word,
    Expression<String>? phonetic,
    Expression<String>? phoneticUs,
    Expression<String>? phoneticUk,
    Expression<String>? partOfSpeech,
    Expression<String>? posTagsJson,
    Expression<String>? enDefinition,
    Expression<String>? cnDefinition,
    Expression<String>? examTags,
    Expression<String>? exampleEn,
    Expression<String>? exampleZh,
    Expression<String>? funMnemonic,
    Expression<String>? memoryTips,
    Expression<String>? level,
    Expression<int>? frequencyRank,
    Expression<String>? lexiconVersion,
    Expression<String>? audioUsUrl,
    Expression<String>? audioUkUrl,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (word != null) 'word': word,
      if (phonetic != null) 'phonetic': phonetic,
      if (phoneticUs != null) 'phonetic_us': phoneticUs,
      if (phoneticUk != null) 'phonetic_uk': phoneticUk,
      if (partOfSpeech != null) 'part_of_speech': partOfSpeech,
      if (posTagsJson != null) 'pos_tags_json': posTagsJson,
      if (enDefinition != null) 'en_definition': enDefinition,
      if (cnDefinition != null) 'cn_definition': cnDefinition,
      if (examTags != null) 'exam_tags': examTags,
      if (exampleEn != null) 'example_en': exampleEn,
      if (exampleZh != null) 'example_zh': exampleZh,
      if (funMnemonic != null) 'fun_mnemonic': funMnemonic,
      if (memoryTips != null) 'memory_tips': memoryTips,
      if (level != null) 'level': level,
      if (frequencyRank != null) 'frequency_rank': frequencyRank,
      if (lexiconVersion != null) 'lexicon_version': lexiconVersion,
      if (audioUsUrl != null) 'audio_us_url': audioUsUrl,
      if (audioUkUrl != null) 'audio_uk_url': audioUkUrl,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  WordsCompanion copyWith({
    Value<int>? id,
    Value<String>? word,
    Value<String>? phonetic,
    Value<String>? phoneticUs,
    Value<String>? phoneticUk,
    Value<String>? partOfSpeech,
    Value<String>? posTagsJson,
    Value<String>? enDefinition,
    Value<String>? cnDefinition,
    Value<String>? examTags,
    Value<String>? exampleEn,
    Value<String>? exampleZh,
    Value<String>? funMnemonic,
    Value<String>? memoryTips,
    Value<String>? level,
    Value<int>? frequencyRank,
    Value<String>? lexiconVersion,
    Value<String?>? audioUsUrl,
    Value<String?>? audioUkUrl,
    Value<DateTime>? createdAt,
  }) {
    return WordsCompanion(
      id: id ?? this.id,
      word: word ?? this.word,
      phonetic: phonetic ?? this.phonetic,
      phoneticUs: phoneticUs ?? this.phoneticUs,
      phoneticUk: phoneticUk ?? this.phoneticUk,
      partOfSpeech: partOfSpeech ?? this.partOfSpeech,
      posTagsJson: posTagsJson ?? this.posTagsJson,
      enDefinition: enDefinition ?? this.enDefinition,
      cnDefinition: cnDefinition ?? this.cnDefinition,
      examTags: examTags ?? this.examTags,
      exampleEn: exampleEn ?? this.exampleEn,
      exampleZh: exampleZh ?? this.exampleZh,
      funMnemonic: funMnemonic ?? this.funMnemonic,
      memoryTips: memoryTips ?? this.memoryTips,
      level: level ?? this.level,
      frequencyRank: frequencyRank ?? this.frequencyRank,
      lexiconVersion: lexiconVersion ?? this.lexiconVersion,
      audioUsUrl: audioUsUrl ?? this.audioUsUrl,
      audioUkUrl: audioUkUrl ?? this.audioUkUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (word.present) {
      map['word'] = Variable<String>(word.value);
    }
    if (phonetic.present) {
      map['phonetic'] = Variable<String>(phonetic.value);
    }
    if (phoneticUs.present) {
      map['phonetic_us'] = Variable<String>(phoneticUs.value);
    }
    if (phoneticUk.present) {
      map['phonetic_uk'] = Variable<String>(phoneticUk.value);
    }
    if (partOfSpeech.present) {
      map['part_of_speech'] = Variable<String>(partOfSpeech.value);
    }
    if (posTagsJson.present) {
      map['pos_tags_json'] = Variable<String>(posTagsJson.value);
    }
    if (enDefinition.present) {
      map['en_definition'] = Variable<String>(enDefinition.value);
    }
    if (cnDefinition.present) {
      map['cn_definition'] = Variable<String>(cnDefinition.value);
    }
    if (examTags.present) {
      map['exam_tags'] = Variable<String>(examTags.value);
    }
    if (exampleEn.present) {
      map['example_en'] = Variable<String>(exampleEn.value);
    }
    if (exampleZh.present) {
      map['example_zh'] = Variable<String>(exampleZh.value);
    }
    if (funMnemonic.present) {
      map['fun_mnemonic'] = Variable<String>(funMnemonic.value);
    }
    if (memoryTips.present) {
      map['memory_tips'] = Variable<String>(memoryTips.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (frequencyRank.present) {
      map['frequency_rank'] = Variable<int>(frequencyRank.value);
    }
    if (lexiconVersion.present) {
      map['lexicon_version'] = Variable<String>(lexiconVersion.value);
    }
    if (audioUsUrl.present) {
      map['audio_us_url'] = Variable<String>(audioUsUrl.value);
    }
    if (audioUkUrl.present) {
      map['audio_uk_url'] = Variable<String>(audioUkUrl.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordsCompanion(')
          ..write('id: $id, ')
          ..write('word: $word, ')
          ..write('phonetic: $phonetic, ')
          ..write('phoneticUs: $phoneticUs, ')
          ..write('phoneticUk: $phoneticUk, ')
          ..write('partOfSpeech: $partOfSpeech, ')
          ..write('posTagsJson: $posTagsJson, ')
          ..write('enDefinition: $enDefinition, ')
          ..write('cnDefinition: $cnDefinition, ')
          ..write('examTags: $examTags, ')
          ..write('exampleEn: $exampleEn, ')
          ..write('exampleZh: $exampleZh, ')
          ..write('funMnemonic: $funMnemonic, ')
          ..write('memoryTips: $memoryTips, ')
          ..write('level: $level, ')
          ..write('frequencyRank: $frequencyRank, ')
          ..write('lexiconVersion: $lexiconVersion, ')
          ..write('audioUsUrl: $audioUsUrl, ')
          ..write('audioUkUrl: $audioUkUrl, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $WordExamplesTable extends WordExamples
    with TableInfo<$WordExamplesTable, WordExample> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordExamplesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<int> wordId = GeneratedColumn<int>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES words (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _enSentenceMeta = const VerificationMeta(
    'enSentence',
  );
  @override
  late final GeneratedColumn<String> enSentence = GeneratedColumn<String>(
    'en_sentence',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cnTranslationMeta = const VerificationMeta(
    'cnTranslation',
  );
  @override
  late final GeneratedColumn<String> cnTranslation = GeneratedColumn<String>(
    'cn_translation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _audioUrlMeta = const VerificationMeta(
    'audioUrl',
  );
  @override
  late final GeneratedColumn<String> audioUrl = GeneratedColumn<String>(
    'audio_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    wordId,
    enSentence,
    cnTranslation,
    audioUrl,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'word_examples';
  @override
  VerificationContext validateIntegrity(
    Insertable<WordExample> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    if (data.containsKey('en_sentence')) {
      context.handle(
        _enSentenceMeta,
        enSentence.isAcceptableOrUnknown(data['en_sentence']!, _enSentenceMeta),
      );
    } else if (isInserting) {
      context.missing(_enSentenceMeta);
    }
    if (data.containsKey('cn_translation')) {
      context.handle(
        _cnTranslationMeta,
        cnTranslation.isAcceptableOrUnknown(
          data['cn_translation']!,
          _cnTranslationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cnTranslationMeta);
    }
    if (data.containsKey('audio_url')) {
      context.handle(
        _audioUrlMeta,
        audioUrl.isAcceptableOrUnknown(data['audio_url']!, _audioUrlMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WordExample map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordExample(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_id'],
      )!,
      enSentence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}en_sentence'],
      )!,
      cnTranslation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cn_translation'],
      )!,
      audioUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_url'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $WordExamplesTable createAlias(String alias) {
    return $WordExamplesTable(attachedDatabase, alias);
  }
}

class WordExample extends DataClass implements Insertable<WordExample> {
  final int id;
  final int wordId;
  final String enSentence;
  final String cnTranslation;
  final String? audioUrl;
  final int sortOrder;
  const WordExample({
    required this.id,
    required this.wordId,
    required this.enSentence,
    required this.cnTranslation,
    this.audioUrl,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['word_id'] = Variable<int>(wordId);
    map['en_sentence'] = Variable<String>(enSentence);
    map['cn_translation'] = Variable<String>(cnTranslation);
    if (!nullToAbsent || audioUrl != null) {
      map['audio_url'] = Variable<String>(audioUrl);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  WordExamplesCompanion toCompanion(bool nullToAbsent) {
    return WordExamplesCompanion(
      id: Value(id),
      wordId: Value(wordId),
      enSentence: Value(enSentence),
      cnTranslation: Value(cnTranslation),
      audioUrl: audioUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(audioUrl),
      sortOrder: Value(sortOrder),
    );
  }

  factory WordExample.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordExample(
      id: serializer.fromJson<int>(json['id']),
      wordId: serializer.fromJson<int>(json['wordId']),
      enSentence: serializer.fromJson<String>(json['enSentence']),
      cnTranslation: serializer.fromJson<String>(json['cnTranslation']),
      audioUrl: serializer.fromJson<String?>(json['audioUrl']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'wordId': serializer.toJson<int>(wordId),
      'enSentence': serializer.toJson<String>(enSentence),
      'cnTranslation': serializer.toJson<String>(cnTranslation),
      'audioUrl': serializer.toJson<String?>(audioUrl),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  WordExample copyWith({
    int? id,
    int? wordId,
    String? enSentence,
    String? cnTranslation,
    Value<String?> audioUrl = const Value.absent(),
    int? sortOrder,
  }) => WordExample(
    id: id ?? this.id,
    wordId: wordId ?? this.wordId,
    enSentence: enSentence ?? this.enSentence,
    cnTranslation: cnTranslation ?? this.cnTranslation,
    audioUrl: audioUrl.present ? audioUrl.value : this.audioUrl,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  WordExample copyWithCompanion(WordExamplesCompanion data) {
    return WordExample(
      id: data.id.present ? data.id.value : this.id,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      enSentence: data.enSentence.present
          ? data.enSentence.value
          : this.enSentence,
      cnTranslation: data.cnTranslation.present
          ? data.cnTranslation.value
          : this.cnTranslation,
      audioUrl: data.audioUrl.present ? data.audioUrl.value : this.audioUrl,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordExample(')
          ..write('id: $id, ')
          ..write('wordId: $wordId, ')
          ..write('enSentence: $enSentence, ')
          ..write('cnTranslation: $cnTranslation, ')
          ..write('audioUrl: $audioUrl, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, wordId, enSentence, cnTranslation, audioUrl, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordExample &&
          other.id == this.id &&
          other.wordId == this.wordId &&
          other.enSentence == this.enSentence &&
          other.cnTranslation == this.cnTranslation &&
          other.audioUrl == this.audioUrl &&
          other.sortOrder == this.sortOrder);
}

class WordExamplesCompanion extends UpdateCompanion<WordExample> {
  final Value<int> id;
  final Value<int> wordId;
  final Value<String> enSentence;
  final Value<String> cnTranslation;
  final Value<String?> audioUrl;
  final Value<int> sortOrder;
  const WordExamplesCompanion({
    this.id = const Value.absent(),
    this.wordId = const Value.absent(),
    this.enSentence = const Value.absent(),
    this.cnTranslation = const Value.absent(),
    this.audioUrl = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  WordExamplesCompanion.insert({
    this.id = const Value.absent(),
    required int wordId,
    required String enSentence,
    required String cnTranslation,
    this.audioUrl = const Value.absent(),
    this.sortOrder = const Value.absent(),
  }) : wordId = Value(wordId),
       enSentence = Value(enSentence),
       cnTranslation = Value(cnTranslation);
  static Insertable<WordExample> custom({
    Expression<int>? id,
    Expression<int>? wordId,
    Expression<String>? enSentence,
    Expression<String>? cnTranslation,
    Expression<String>? audioUrl,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (wordId != null) 'word_id': wordId,
      if (enSentence != null) 'en_sentence': enSentence,
      if (cnTranslation != null) 'cn_translation': cnTranslation,
      if (audioUrl != null) 'audio_url': audioUrl,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  WordExamplesCompanion copyWith({
    Value<int>? id,
    Value<int>? wordId,
    Value<String>? enSentence,
    Value<String>? cnTranslation,
    Value<String?>? audioUrl,
    Value<int>? sortOrder,
  }) {
    return WordExamplesCompanion(
      id: id ?? this.id,
      wordId: wordId ?? this.wordId,
      enSentence: enSentence ?? this.enSentence,
      cnTranslation: cnTranslation ?? this.cnTranslation,
      audioUrl: audioUrl ?? this.audioUrl,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (wordId.present) {
      map['word_id'] = Variable<int>(wordId.value);
    }
    if (enSentence.present) {
      map['en_sentence'] = Variable<String>(enSentence.value);
    }
    if (cnTranslation.present) {
      map['cn_translation'] = Variable<String>(cnTranslation.value);
    }
    if (audioUrl.present) {
      map['audio_url'] = Variable<String>(audioUrl.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordExamplesCompanion(')
          ..write('id: $id, ')
          ..write('wordId: $wordId, ')
          ..write('enSentence: $enSentence, ')
          ..write('cnTranslation: $cnTranslation, ')
          ..write('audioUrl: $audioUrl, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $SpeechesTable extends Speeches with TableInfo<$SpeechesTable, Speech> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SpeechesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _titleEnMeta = const VerificationMeta(
    'titleEn',
  );
  @override
  late final GeneratedColumn<String> titleEn = GeneratedColumn<String>(
    'title_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleCnMeta = const VerificationMeta(
    'titleCn',
  );
  @override
  late final GeneratedColumn<String> titleCn = GeneratedColumn<String>(
    'title_cn',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _speakerMeta = const VerificationMeta(
    'speaker',
  );
  @override
  late final GeneratedColumn<String> speaker = GeneratedColumn<String>(
    'speaker',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _speechYearMeta = const VerificationMeta(
    'speechYear',
  );
  @override
  late final GeneratedColumn<int> speechYear = GeneratedColumn<int>(
    'speech_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<String> difficulty = GeneratedColumn<String>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('B1'),
  );
  static const VerificationMeta _summaryCnMeta = const VerificationMeta(
    'summaryCn',
  );
  @override
  late final GeneratedColumn<String> summaryCn = GeneratedColumn<String>(
    'summary_cn',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _coverAssetMeta = const VerificationMeta(
    'coverAsset',
  );
  @override
  late final GeneratedColumn<String> coverAsset = GeneratedColumn<String>(
    'cover_asset',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioUrlMeta = const VerificationMeta(
    'audioUrl',
  );
  @override
  late final GeneratedColumn<String> audioUrl = GeneratedColumn<String>(
    'audio_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localAudioPathMeta = const VerificationMeta(
    'localAudioPath',
  );
  @override
  late final GeneratedColumn<String> localAudioPath = GeneratedColumn<String>(
    'local_audio_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    slug,
    titleEn,
    titleCn,
    speaker,
    speechYear,
    difficulty,
    summaryCn,
    coverAsset,
    audioUrl,
    localAudioPath,
    durationMs,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'speeches';
  @override
  VerificationContext validateIntegrity(
    Insertable<Speech> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('title_en')) {
      context.handle(
        _titleEnMeta,
        titleEn.isAcceptableOrUnknown(data['title_en']!, _titleEnMeta),
      );
    } else if (isInserting) {
      context.missing(_titleEnMeta);
    }
    if (data.containsKey('title_cn')) {
      context.handle(
        _titleCnMeta,
        titleCn.isAcceptableOrUnknown(data['title_cn']!, _titleCnMeta),
      );
    } else if (isInserting) {
      context.missing(_titleCnMeta);
    }
    if (data.containsKey('speaker')) {
      context.handle(
        _speakerMeta,
        speaker.isAcceptableOrUnknown(data['speaker']!, _speakerMeta),
      );
    } else if (isInserting) {
      context.missing(_speakerMeta);
    }
    if (data.containsKey('speech_year')) {
      context.handle(
        _speechYearMeta,
        speechYear.isAcceptableOrUnknown(data['speech_year']!, _speechYearMeta),
      );
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    }
    if (data.containsKey('summary_cn')) {
      context.handle(
        _summaryCnMeta,
        summaryCn.isAcceptableOrUnknown(data['summary_cn']!, _summaryCnMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryCnMeta);
    }
    if (data.containsKey('cover_asset')) {
      context.handle(
        _coverAssetMeta,
        coverAsset.isAcceptableOrUnknown(data['cover_asset']!, _coverAssetMeta),
      );
    }
    if (data.containsKey('audio_url')) {
      context.handle(
        _audioUrlMeta,
        audioUrl.isAcceptableOrUnknown(data['audio_url']!, _audioUrlMeta),
      );
    }
    if (data.containsKey('local_audio_path')) {
      context.handle(
        _localAudioPathMeta,
        localAudioPath.isAcceptableOrUnknown(
          data['local_audio_path']!,
          _localAudioPathMeta,
        ),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Speech map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Speech(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      titleEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_en'],
      )!,
      titleCn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_cn'],
      )!,
      speaker: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}speaker'],
      )!,
      speechYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}speech_year'],
      ),
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}difficulty'],
      )!,
      summaryCn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary_cn'],
      )!,
      coverAsset: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_asset'],
      ),
      audioUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_url'],
      ),
      localAudioPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_audio_path'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $SpeechesTable createAlias(String alias) {
    return $SpeechesTable(attachedDatabase, alias);
  }
}

class Speech extends DataClass implements Insertable<Speech> {
  final int id;
  final String slug;
  final String titleEn;
  final String titleCn;
  final String speaker;
  final int? speechYear;
  final String difficulty;
  final String summaryCn;
  final String? coverAsset;
  final String? audioUrl;
  final String? localAudioPath;
  final int durationMs;
  final int sortOrder;
  const Speech({
    required this.id,
    required this.slug,
    required this.titleEn,
    required this.titleCn,
    required this.speaker,
    this.speechYear,
    required this.difficulty,
    required this.summaryCn,
    this.coverAsset,
    this.audioUrl,
    this.localAudioPath,
    required this.durationMs,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['slug'] = Variable<String>(slug);
    map['title_en'] = Variable<String>(titleEn);
    map['title_cn'] = Variable<String>(titleCn);
    map['speaker'] = Variable<String>(speaker);
    if (!nullToAbsent || speechYear != null) {
      map['speech_year'] = Variable<int>(speechYear);
    }
    map['difficulty'] = Variable<String>(difficulty);
    map['summary_cn'] = Variable<String>(summaryCn);
    if (!nullToAbsent || coverAsset != null) {
      map['cover_asset'] = Variable<String>(coverAsset);
    }
    if (!nullToAbsent || audioUrl != null) {
      map['audio_url'] = Variable<String>(audioUrl);
    }
    if (!nullToAbsent || localAudioPath != null) {
      map['local_audio_path'] = Variable<String>(localAudioPath);
    }
    map['duration_ms'] = Variable<int>(durationMs);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  SpeechesCompanion toCompanion(bool nullToAbsent) {
    return SpeechesCompanion(
      id: Value(id),
      slug: Value(slug),
      titleEn: Value(titleEn),
      titleCn: Value(titleCn),
      speaker: Value(speaker),
      speechYear: speechYear == null && nullToAbsent
          ? const Value.absent()
          : Value(speechYear),
      difficulty: Value(difficulty),
      summaryCn: Value(summaryCn),
      coverAsset: coverAsset == null && nullToAbsent
          ? const Value.absent()
          : Value(coverAsset),
      audioUrl: audioUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(audioUrl),
      localAudioPath: localAudioPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localAudioPath),
      durationMs: Value(durationMs),
      sortOrder: Value(sortOrder),
    );
  }

  factory Speech.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Speech(
      id: serializer.fromJson<int>(json['id']),
      slug: serializer.fromJson<String>(json['slug']),
      titleEn: serializer.fromJson<String>(json['titleEn']),
      titleCn: serializer.fromJson<String>(json['titleCn']),
      speaker: serializer.fromJson<String>(json['speaker']),
      speechYear: serializer.fromJson<int?>(json['speechYear']),
      difficulty: serializer.fromJson<String>(json['difficulty']),
      summaryCn: serializer.fromJson<String>(json['summaryCn']),
      coverAsset: serializer.fromJson<String?>(json['coverAsset']),
      audioUrl: serializer.fromJson<String?>(json['audioUrl']),
      localAudioPath: serializer.fromJson<String?>(json['localAudioPath']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'slug': serializer.toJson<String>(slug),
      'titleEn': serializer.toJson<String>(titleEn),
      'titleCn': serializer.toJson<String>(titleCn),
      'speaker': serializer.toJson<String>(speaker),
      'speechYear': serializer.toJson<int?>(speechYear),
      'difficulty': serializer.toJson<String>(difficulty),
      'summaryCn': serializer.toJson<String>(summaryCn),
      'coverAsset': serializer.toJson<String?>(coverAsset),
      'audioUrl': serializer.toJson<String?>(audioUrl),
      'localAudioPath': serializer.toJson<String?>(localAudioPath),
      'durationMs': serializer.toJson<int>(durationMs),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  Speech copyWith({
    int? id,
    String? slug,
    String? titleEn,
    String? titleCn,
    String? speaker,
    Value<int?> speechYear = const Value.absent(),
    String? difficulty,
    String? summaryCn,
    Value<String?> coverAsset = const Value.absent(),
    Value<String?> audioUrl = const Value.absent(),
    Value<String?> localAudioPath = const Value.absent(),
    int? durationMs,
    int? sortOrder,
  }) => Speech(
    id: id ?? this.id,
    slug: slug ?? this.slug,
    titleEn: titleEn ?? this.titleEn,
    titleCn: titleCn ?? this.titleCn,
    speaker: speaker ?? this.speaker,
    speechYear: speechYear.present ? speechYear.value : this.speechYear,
    difficulty: difficulty ?? this.difficulty,
    summaryCn: summaryCn ?? this.summaryCn,
    coverAsset: coverAsset.present ? coverAsset.value : this.coverAsset,
    audioUrl: audioUrl.present ? audioUrl.value : this.audioUrl,
    localAudioPath: localAudioPath.present
        ? localAudioPath.value
        : this.localAudioPath,
    durationMs: durationMs ?? this.durationMs,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  Speech copyWithCompanion(SpeechesCompanion data) {
    return Speech(
      id: data.id.present ? data.id.value : this.id,
      slug: data.slug.present ? data.slug.value : this.slug,
      titleEn: data.titleEn.present ? data.titleEn.value : this.titleEn,
      titleCn: data.titleCn.present ? data.titleCn.value : this.titleCn,
      speaker: data.speaker.present ? data.speaker.value : this.speaker,
      speechYear: data.speechYear.present
          ? data.speechYear.value
          : this.speechYear,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      summaryCn: data.summaryCn.present ? data.summaryCn.value : this.summaryCn,
      coverAsset: data.coverAsset.present
          ? data.coverAsset.value
          : this.coverAsset,
      audioUrl: data.audioUrl.present ? data.audioUrl.value : this.audioUrl,
      localAudioPath: data.localAudioPath.present
          ? data.localAudioPath.value
          : this.localAudioPath,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Speech(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('titleEn: $titleEn, ')
          ..write('titleCn: $titleCn, ')
          ..write('speaker: $speaker, ')
          ..write('speechYear: $speechYear, ')
          ..write('difficulty: $difficulty, ')
          ..write('summaryCn: $summaryCn, ')
          ..write('coverAsset: $coverAsset, ')
          ..write('audioUrl: $audioUrl, ')
          ..write('localAudioPath: $localAudioPath, ')
          ..write('durationMs: $durationMs, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    slug,
    titleEn,
    titleCn,
    speaker,
    speechYear,
    difficulty,
    summaryCn,
    coverAsset,
    audioUrl,
    localAudioPath,
    durationMs,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Speech &&
          other.id == this.id &&
          other.slug == this.slug &&
          other.titleEn == this.titleEn &&
          other.titleCn == this.titleCn &&
          other.speaker == this.speaker &&
          other.speechYear == this.speechYear &&
          other.difficulty == this.difficulty &&
          other.summaryCn == this.summaryCn &&
          other.coverAsset == this.coverAsset &&
          other.audioUrl == this.audioUrl &&
          other.localAudioPath == this.localAudioPath &&
          other.durationMs == this.durationMs &&
          other.sortOrder == this.sortOrder);
}

class SpeechesCompanion extends UpdateCompanion<Speech> {
  final Value<int> id;
  final Value<String> slug;
  final Value<String> titleEn;
  final Value<String> titleCn;
  final Value<String> speaker;
  final Value<int?> speechYear;
  final Value<String> difficulty;
  final Value<String> summaryCn;
  final Value<String?> coverAsset;
  final Value<String?> audioUrl;
  final Value<String?> localAudioPath;
  final Value<int> durationMs;
  final Value<int> sortOrder;
  const SpeechesCompanion({
    this.id = const Value.absent(),
    this.slug = const Value.absent(),
    this.titleEn = const Value.absent(),
    this.titleCn = const Value.absent(),
    this.speaker = const Value.absent(),
    this.speechYear = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.summaryCn = const Value.absent(),
    this.coverAsset = const Value.absent(),
    this.audioUrl = const Value.absent(),
    this.localAudioPath = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  SpeechesCompanion.insert({
    this.id = const Value.absent(),
    required String slug,
    required String titleEn,
    required String titleCn,
    required String speaker,
    this.speechYear = const Value.absent(),
    this.difficulty = const Value.absent(),
    required String summaryCn,
    this.coverAsset = const Value.absent(),
    this.audioUrl = const Value.absent(),
    this.localAudioPath = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.sortOrder = const Value.absent(),
  }) : slug = Value(slug),
       titleEn = Value(titleEn),
       titleCn = Value(titleCn),
       speaker = Value(speaker),
       summaryCn = Value(summaryCn);
  static Insertable<Speech> custom({
    Expression<int>? id,
    Expression<String>? slug,
    Expression<String>? titleEn,
    Expression<String>? titleCn,
    Expression<String>? speaker,
    Expression<int>? speechYear,
    Expression<String>? difficulty,
    Expression<String>? summaryCn,
    Expression<String>? coverAsset,
    Expression<String>? audioUrl,
    Expression<String>? localAudioPath,
    Expression<int>? durationMs,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (slug != null) 'slug': slug,
      if (titleEn != null) 'title_en': titleEn,
      if (titleCn != null) 'title_cn': titleCn,
      if (speaker != null) 'speaker': speaker,
      if (speechYear != null) 'speech_year': speechYear,
      if (difficulty != null) 'difficulty': difficulty,
      if (summaryCn != null) 'summary_cn': summaryCn,
      if (coverAsset != null) 'cover_asset': coverAsset,
      if (audioUrl != null) 'audio_url': audioUrl,
      if (localAudioPath != null) 'local_audio_path': localAudioPath,
      if (durationMs != null) 'duration_ms': durationMs,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  SpeechesCompanion copyWith({
    Value<int>? id,
    Value<String>? slug,
    Value<String>? titleEn,
    Value<String>? titleCn,
    Value<String>? speaker,
    Value<int?>? speechYear,
    Value<String>? difficulty,
    Value<String>? summaryCn,
    Value<String?>? coverAsset,
    Value<String?>? audioUrl,
    Value<String?>? localAudioPath,
    Value<int>? durationMs,
    Value<int>? sortOrder,
  }) {
    return SpeechesCompanion(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      titleEn: titleEn ?? this.titleEn,
      titleCn: titleCn ?? this.titleCn,
      speaker: speaker ?? this.speaker,
      speechYear: speechYear ?? this.speechYear,
      difficulty: difficulty ?? this.difficulty,
      summaryCn: summaryCn ?? this.summaryCn,
      coverAsset: coverAsset ?? this.coverAsset,
      audioUrl: audioUrl ?? this.audioUrl,
      localAudioPath: localAudioPath ?? this.localAudioPath,
      durationMs: durationMs ?? this.durationMs,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (titleEn.present) {
      map['title_en'] = Variable<String>(titleEn.value);
    }
    if (titleCn.present) {
      map['title_cn'] = Variable<String>(titleCn.value);
    }
    if (speaker.present) {
      map['speaker'] = Variable<String>(speaker.value);
    }
    if (speechYear.present) {
      map['speech_year'] = Variable<int>(speechYear.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(difficulty.value);
    }
    if (summaryCn.present) {
      map['summary_cn'] = Variable<String>(summaryCn.value);
    }
    if (coverAsset.present) {
      map['cover_asset'] = Variable<String>(coverAsset.value);
    }
    if (audioUrl.present) {
      map['audio_url'] = Variable<String>(audioUrl.value);
    }
    if (localAudioPath.present) {
      map['local_audio_path'] = Variable<String>(localAudioPath.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SpeechesCompanion(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('titleEn: $titleEn, ')
          ..write('titleCn: $titleCn, ')
          ..write('speaker: $speaker, ')
          ..write('speechYear: $speechYear, ')
          ..write('difficulty: $difficulty, ')
          ..write('summaryCn: $summaryCn, ')
          ..write('coverAsset: $coverAsset, ')
          ..write('audioUrl: $audioUrl, ')
          ..write('localAudioPath: $localAudioPath, ')
          ..write('durationMs: $durationMs, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $SpeechSegmentsTable extends SpeechSegments
    with TableInfo<$SpeechSegmentsTable, SpeechSegment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SpeechSegmentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _speechIdMeta = const VerificationMeta(
    'speechId',
  );
  @override
  late final GeneratedColumn<int> speechId = GeneratedColumn<int>(
    'speech_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES speeches (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _seqNoMeta = const VerificationMeta('seqNo');
  @override
  late final GeneratedColumn<int> seqNo = GeneratedColumn<int>(
    'seq_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMsMeta = const VerificationMeta(
    'startMs',
  );
  @override
  late final GeneratedColumn<int> startMs = GeneratedColumn<int>(
    'start_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _endMsMeta = const VerificationMeta('endMs');
  @override
  late final GeneratedColumn<int> endMs = GeneratedColumn<int>(
    'end_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _enTextMeta = const VerificationMeta('enText');
  @override
  late final GeneratedColumn<String> enText = GeneratedColumn<String>(
    'en_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cnTextMeta = const VerificationMeta('cnText');
  @override
  late final GeneratedColumn<String> cnText = GeneratedColumn<String>(
    'cn_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    speechId,
    seqNo,
    startMs,
    endMs,
    enText,
    cnText,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'speech_segments';
  @override
  VerificationContext validateIntegrity(
    Insertable<SpeechSegment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('speech_id')) {
      context.handle(
        _speechIdMeta,
        speechId.isAcceptableOrUnknown(data['speech_id']!, _speechIdMeta),
      );
    } else if (isInserting) {
      context.missing(_speechIdMeta);
    }
    if (data.containsKey('seq_no')) {
      context.handle(
        _seqNoMeta,
        seqNo.isAcceptableOrUnknown(data['seq_no']!, _seqNoMeta),
      );
    } else if (isInserting) {
      context.missing(_seqNoMeta);
    }
    if (data.containsKey('start_ms')) {
      context.handle(
        _startMsMeta,
        startMs.isAcceptableOrUnknown(data['start_ms']!, _startMsMeta),
      );
    }
    if (data.containsKey('end_ms')) {
      context.handle(
        _endMsMeta,
        endMs.isAcceptableOrUnknown(data['end_ms']!, _endMsMeta),
      );
    }
    if (data.containsKey('en_text')) {
      context.handle(
        _enTextMeta,
        enText.isAcceptableOrUnknown(data['en_text']!, _enTextMeta),
      );
    } else if (isInserting) {
      context.missing(_enTextMeta);
    }
    if (data.containsKey('cn_text')) {
      context.handle(
        _cnTextMeta,
        cnText.isAcceptableOrUnknown(data['cn_text']!, _cnTextMeta),
      );
    } else if (isInserting) {
      context.missing(_cnTextMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SpeechSegment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SpeechSegment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      speechId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}speech_id'],
      )!,
      seqNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq_no'],
      )!,
      startMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_ms'],
      )!,
      endMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_ms'],
      )!,
      enText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}en_text'],
      )!,
      cnText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cn_text'],
      )!,
    );
  }

  @override
  $SpeechSegmentsTable createAlias(String alias) {
    return $SpeechSegmentsTable(attachedDatabase, alias);
  }
}

class SpeechSegment extends DataClass implements Insertable<SpeechSegment> {
  final int id;
  final int speechId;
  final int seqNo;
  final int startMs;
  final int endMs;
  final String enText;
  final String cnText;
  const SpeechSegment({
    required this.id,
    required this.speechId,
    required this.seqNo,
    required this.startMs,
    required this.endMs,
    required this.enText,
    required this.cnText,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['speech_id'] = Variable<int>(speechId);
    map['seq_no'] = Variable<int>(seqNo);
    map['start_ms'] = Variable<int>(startMs);
    map['end_ms'] = Variable<int>(endMs);
    map['en_text'] = Variable<String>(enText);
    map['cn_text'] = Variable<String>(cnText);
    return map;
  }

  SpeechSegmentsCompanion toCompanion(bool nullToAbsent) {
    return SpeechSegmentsCompanion(
      id: Value(id),
      speechId: Value(speechId),
      seqNo: Value(seqNo),
      startMs: Value(startMs),
      endMs: Value(endMs),
      enText: Value(enText),
      cnText: Value(cnText),
    );
  }

  factory SpeechSegment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SpeechSegment(
      id: serializer.fromJson<int>(json['id']),
      speechId: serializer.fromJson<int>(json['speechId']),
      seqNo: serializer.fromJson<int>(json['seqNo']),
      startMs: serializer.fromJson<int>(json['startMs']),
      endMs: serializer.fromJson<int>(json['endMs']),
      enText: serializer.fromJson<String>(json['enText']),
      cnText: serializer.fromJson<String>(json['cnText']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'speechId': serializer.toJson<int>(speechId),
      'seqNo': serializer.toJson<int>(seqNo),
      'startMs': serializer.toJson<int>(startMs),
      'endMs': serializer.toJson<int>(endMs),
      'enText': serializer.toJson<String>(enText),
      'cnText': serializer.toJson<String>(cnText),
    };
  }

  SpeechSegment copyWith({
    int? id,
    int? speechId,
    int? seqNo,
    int? startMs,
    int? endMs,
    String? enText,
    String? cnText,
  }) => SpeechSegment(
    id: id ?? this.id,
    speechId: speechId ?? this.speechId,
    seqNo: seqNo ?? this.seqNo,
    startMs: startMs ?? this.startMs,
    endMs: endMs ?? this.endMs,
    enText: enText ?? this.enText,
    cnText: cnText ?? this.cnText,
  );
  SpeechSegment copyWithCompanion(SpeechSegmentsCompanion data) {
    return SpeechSegment(
      id: data.id.present ? data.id.value : this.id,
      speechId: data.speechId.present ? data.speechId.value : this.speechId,
      seqNo: data.seqNo.present ? data.seqNo.value : this.seqNo,
      startMs: data.startMs.present ? data.startMs.value : this.startMs,
      endMs: data.endMs.present ? data.endMs.value : this.endMs,
      enText: data.enText.present ? data.enText.value : this.enText,
      cnText: data.cnText.present ? data.cnText.value : this.cnText,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SpeechSegment(')
          ..write('id: $id, ')
          ..write('speechId: $speechId, ')
          ..write('seqNo: $seqNo, ')
          ..write('startMs: $startMs, ')
          ..write('endMs: $endMs, ')
          ..write('enText: $enText, ')
          ..write('cnText: $cnText')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, speechId, seqNo, startMs, endMs, enText, cnText);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SpeechSegment &&
          other.id == this.id &&
          other.speechId == this.speechId &&
          other.seqNo == this.seqNo &&
          other.startMs == this.startMs &&
          other.endMs == this.endMs &&
          other.enText == this.enText &&
          other.cnText == this.cnText);
}

class SpeechSegmentsCompanion extends UpdateCompanion<SpeechSegment> {
  final Value<int> id;
  final Value<int> speechId;
  final Value<int> seqNo;
  final Value<int> startMs;
  final Value<int> endMs;
  final Value<String> enText;
  final Value<String> cnText;
  const SpeechSegmentsCompanion({
    this.id = const Value.absent(),
    this.speechId = const Value.absent(),
    this.seqNo = const Value.absent(),
    this.startMs = const Value.absent(),
    this.endMs = const Value.absent(),
    this.enText = const Value.absent(),
    this.cnText = const Value.absent(),
  });
  SpeechSegmentsCompanion.insert({
    this.id = const Value.absent(),
    required int speechId,
    required int seqNo,
    this.startMs = const Value.absent(),
    this.endMs = const Value.absent(),
    required String enText,
    required String cnText,
  }) : speechId = Value(speechId),
       seqNo = Value(seqNo),
       enText = Value(enText),
       cnText = Value(cnText);
  static Insertable<SpeechSegment> custom({
    Expression<int>? id,
    Expression<int>? speechId,
    Expression<int>? seqNo,
    Expression<int>? startMs,
    Expression<int>? endMs,
    Expression<String>? enText,
    Expression<String>? cnText,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (speechId != null) 'speech_id': speechId,
      if (seqNo != null) 'seq_no': seqNo,
      if (startMs != null) 'start_ms': startMs,
      if (endMs != null) 'end_ms': endMs,
      if (enText != null) 'en_text': enText,
      if (cnText != null) 'cn_text': cnText,
    });
  }

  SpeechSegmentsCompanion copyWith({
    Value<int>? id,
    Value<int>? speechId,
    Value<int>? seqNo,
    Value<int>? startMs,
    Value<int>? endMs,
    Value<String>? enText,
    Value<String>? cnText,
  }) {
    return SpeechSegmentsCompanion(
      id: id ?? this.id,
      speechId: speechId ?? this.speechId,
      seqNo: seqNo ?? this.seqNo,
      startMs: startMs ?? this.startMs,
      endMs: endMs ?? this.endMs,
      enText: enText ?? this.enText,
      cnText: cnText ?? this.cnText,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (speechId.present) {
      map['speech_id'] = Variable<int>(speechId.value);
    }
    if (seqNo.present) {
      map['seq_no'] = Variable<int>(seqNo.value);
    }
    if (startMs.present) {
      map['start_ms'] = Variable<int>(startMs.value);
    }
    if (endMs.present) {
      map['end_ms'] = Variable<int>(endMs.value);
    }
    if (enText.present) {
      map['en_text'] = Variable<String>(enText.value);
    }
    if (cnText.present) {
      map['cn_text'] = Variable<String>(cnText.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SpeechSegmentsCompanion(')
          ..write('id: $id, ')
          ..write('speechId: $speechId, ')
          ..write('seqNo: $seqNo, ')
          ..write('startMs: $startMs, ')
          ..write('endMs: $endMs, ')
          ..write('enText: $enText, ')
          ..write('cnText: $cnText')
          ..write(')'))
        .toString();
  }
}

class $BlogPostsTable extends BlogPosts
    with TableInfo<$BlogPostsTable, BlogPost> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BlogPostsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subtitleMeta = const VerificationMeta(
    'subtitle',
  );
  @override
  late final GeneratedColumn<String> subtitle = GeneratedColumn<String>(
    'subtitle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('学习方法'),
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<String> difficulty = GeneratedColumn<String>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('B1'),
  );
  static const VerificationMeta _tagsJsonMeta = const VerificationMeta(
    'tagsJson',
  );
  @override
  late final GeneratedColumn<String> tagsJson = GeneratedColumn<String>(
    'tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _coverAssetMeta = const VerificationMeta(
    'coverAsset',
  );
  @override
  late final GeneratedColumn<String> coverAsset = GeneratedColumn<String>(
    'cover_asset',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contentMdMeta = const VerificationMeta(
    'contentMd',
  );
  @override
  late final GeneratedColumn<String> contentMd = GeneratedColumn<String>(
    'content_md',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordCountMeta = const VerificationMeta(
    'wordCount',
  );
  @override
  late final GeneratedColumn<int> wordCount = GeneratedColumn<int>(
    'word_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _readingMinutesMeta = const VerificationMeta(
    'readingMinutes',
  );
  @override
  late final GeneratedColumn<int> readingMinutes = GeneratedColumn<int>(
    'reading_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _audioUrlMeta = const VerificationMeta(
    'audioUrl',
  );
  @override
  late final GeneratedColumn<String> audioUrl = GeneratedColumn<String>(
    'audio_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _publishedAtMeta = const VerificationMeta(
    'publishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> publishedAt = GeneratedColumn<DateTime>(
    'published_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    slug,
    title,
    subtitle,
    category,
    difficulty,
    tagsJson,
    coverAsset,
    contentMd,
    wordCount,
    readingMinutes,
    audioUrl,
    publishedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'blog_posts';
  @override
  VerificationContext validateIntegrity(
    Insertable<BlogPost> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('subtitle')) {
      context.handle(
        _subtitleMeta,
        subtitle.isAcceptableOrUnknown(data['subtitle']!, _subtitleMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    }
    if (data.containsKey('tags_json')) {
      context.handle(
        _tagsJsonMeta,
        tagsJson.isAcceptableOrUnknown(data['tags_json']!, _tagsJsonMeta),
      );
    }
    if (data.containsKey('cover_asset')) {
      context.handle(
        _coverAssetMeta,
        coverAsset.isAcceptableOrUnknown(data['cover_asset']!, _coverAssetMeta),
      );
    }
    if (data.containsKey('content_md')) {
      context.handle(
        _contentMdMeta,
        contentMd.isAcceptableOrUnknown(data['content_md']!, _contentMdMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMdMeta);
    }
    if (data.containsKey('word_count')) {
      context.handle(
        _wordCountMeta,
        wordCount.isAcceptableOrUnknown(data['word_count']!, _wordCountMeta),
      );
    }
    if (data.containsKey('reading_minutes')) {
      context.handle(
        _readingMinutesMeta,
        readingMinutes.isAcceptableOrUnknown(
          data['reading_minutes']!,
          _readingMinutesMeta,
        ),
      );
    }
    if (data.containsKey('audio_url')) {
      context.handle(
        _audioUrlMeta,
        audioUrl.isAcceptableOrUnknown(data['audio_url']!, _audioUrlMeta),
      );
    }
    if (data.containsKey('published_at')) {
      context.handle(
        _publishedAtMeta,
        publishedAt.isAcceptableOrUnknown(
          data['published_at']!,
          _publishedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BlogPost map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BlogPost(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      subtitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subtitle'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}difficulty'],
      )!,
      tagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags_json'],
      )!,
      coverAsset: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_asset'],
      ),
      contentMd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_md'],
      )!,
      wordCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_count'],
      )!,
      readingMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reading_minutes'],
      )!,
      audioUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_url'],
      ),
      publishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}published_at'],
      )!,
    );
  }

  @override
  $BlogPostsTable createAlias(String alias) {
    return $BlogPostsTable(attachedDatabase, alias);
  }
}

class BlogPost extends DataClass implements Insertable<BlogPost> {
  final int id;
  final String slug;
  final String title;
  final String subtitle;
  final String category;
  final String difficulty;

  /// JSON 数组: ["听力", "发音"]
  final String tagsJson;
  final String? coverAsset;
  final String contentMd;
  final int wordCount;
  final int readingMinutes;
  final String? audioUrl;
  final DateTime publishedAt;
  const BlogPost({
    required this.id,
    required this.slug,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.difficulty,
    required this.tagsJson,
    this.coverAsset,
    required this.contentMd,
    required this.wordCount,
    required this.readingMinutes,
    this.audioUrl,
    required this.publishedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['slug'] = Variable<String>(slug);
    map['title'] = Variable<String>(title);
    map['subtitle'] = Variable<String>(subtitle);
    map['category'] = Variable<String>(category);
    map['difficulty'] = Variable<String>(difficulty);
    map['tags_json'] = Variable<String>(tagsJson);
    if (!nullToAbsent || coverAsset != null) {
      map['cover_asset'] = Variable<String>(coverAsset);
    }
    map['content_md'] = Variable<String>(contentMd);
    map['word_count'] = Variable<int>(wordCount);
    map['reading_minutes'] = Variable<int>(readingMinutes);
    if (!nullToAbsent || audioUrl != null) {
      map['audio_url'] = Variable<String>(audioUrl);
    }
    map['published_at'] = Variable<DateTime>(publishedAt);
    return map;
  }

  BlogPostsCompanion toCompanion(bool nullToAbsent) {
    return BlogPostsCompanion(
      id: Value(id),
      slug: Value(slug),
      title: Value(title),
      subtitle: Value(subtitle),
      category: Value(category),
      difficulty: Value(difficulty),
      tagsJson: Value(tagsJson),
      coverAsset: coverAsset == null && nullToAbsent
          ? const Value.absent()
          : Value(coverAsset),
      contentMd: Value(contentMd),
      wordCount: Value(wordCount),
      readingMinutes: Value(readingMinutes),
      audioUrl: audioUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(audioUrl),
      publishedAt: Value(publishedAt),
    );
  }

  factory BlogPost.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BlogPost(
      id: serializer.fromJson<int>(json['id']),
      slug: serializer.fromJson<String>(json['slug']),
      title: serializer.fromJson<String>(json['title']),
      subtitle: serializer.fromJson<String>(json['subtitle']),
      category: serializer.fromJson<String>(json['category']),
      difficulty: serializer.fromJson<String>(json['difficulty']),
      tagsJson: serializer.fromJson<String>(json['tagsJson']),
      coverAsset: serializer.fromJson<String?>(json['coverAsset']),
      contentMd: serializer.fromJson<String>(json['contentMd']),
      wordCount: serializer.fromJson<int>(json['wordCount']),
      readingMinutes: serializer.fromJson<int>(json['readingMinutes']),
      audioUrl: serializer.fromJson<String?>(json['audioUrl']),
      publishedAt: serializer.fromJson<DateTime>(json['publishedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'slug': serializer.toJson<String>(slug),
      'title': serializer.toJson<String>(title),
      'subtitle': serializer.toJson<String>(subtitle),
      'category': serializer.toJson<String>(category),
      'difficulty': serializer.toJson<String>(difficulty),
      'tagsJson': serializer.toJson<String>(tagsJson),
      'coverAsset': serializer.toJson<String?>(coverAsset),
      'contentMd': serializer.toJson<String>(contentMd),
      'wordCount': serializer.toJson<int>(wordCount),
      'readingMinutes': serializer.toJson<int>(readingMinutes),
      'audioUrl': serializer.toJson<String?>(audioUrl),
      'publishedAt': serializer.toJson<DateTime>(publishedAt),
    };
  }

  BlogPost copyWith({
    int? id,
    String? slug,
    String? title,
    String? subtitle,
    String? category,
    String? difficulty,
    String? tagsJson,
    Value<String?> coverAsset = const Value.absent(),
    String? contentMd,
    int? wordCount,
    int? readingMinutes,
    Value<String?> audioUrl = const Value.absent(),
    DateTime? publishedAt,
  }) => BlogPost(
    id: id ?? this.id,
    slug: slug ?? this.slug,
    title: title ?? this.title,
    subtitle: subtitle ?? this.subtitle,
    category: category ?? this.category,
    difficulty: difficulty ?? this.difficulty,
    tagsJson: tagsJson ?? this.tagsJson,
    coverAsset: coverAsset.present ? coverAsset.value : this.coverAsset,
    contentMd: contentMd ?? this.contentMd,
    wordCount: wordCount ?? this.wordCount,
    readingMinutes: readingMinutes ?? this.readingMinutes,
    audioUrl: audioUrl.present ? audioUrl.value : this.audioUrl,
    publishedAt: publishedAt ?? this.publishedAt,
  );
  BlogPost copyWithCompanion(BlogPostsCompanion data) {
    return BlogPost(
      id: data.id.present ? data.id.value : this.id,
      slug: data.slug.present ? data.slug.value : this.slug,
      title: data.title.present ? data.title.value : this.title,
      subtitle: data.subtitle.present ? data.subtitle.value : this.subtitle,
      category: data.category.present ? data.category.value : this.category,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      tagsJson: data.tagsJson.present ? data.tagsJson.value : this.tagsJson,
      coverAsset: data.coverAsset.present
          ? data.coverAsset.value
          : this.coverAsset,
      contentMd: data.contentMd.present ? data.contentMd.value : this.contentMd,
      wordCount: data.wordCount.present ? data.wordCount.value : this.wordCount,
      readingMinutes: data.readingMinutes.present
          ? data.readingMinutes.value
          : this.readingMinutes,
      audioUrl: data.audioUrl.present ? data.audioUrl.value : this.audioUrl,
      publishedAt: data.publishedAt.present
          ? data.publishedAt.value
          : this.publishedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BlogPost(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('category: $category, ')
          ..write('difficulty: $difficulty, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('coverAsset: $coverAsset, ')
          ..write('contentMd: $contentMd, ')
          ..write('wordCount: $wordCount, ')
          ..write('readingMinutes: $readingMinutes, ')
          ..write('audioUrl: $audioUrl, ')
          ..write('publishedAt: $publishedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    slug,
    title,
    subtitle,
    category,
    difficulty,
    tagsJson,
    coverAsset,
    contentMd,
    wordCount,
    readingMinutes,
    audioUrl,
    publishedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BlogPost &&
          other.id == this.id &&
          other.slug == this.slug &&
          other.title == this.title &&
          other.subtitle == this.subtitle &&
          other.category == this.category &&
          other.difficulty == this.difficulty &&
          other.tagsJson == this.tagsJson &&
          other.coverAsset == this.coverAsset &&
          other.contentMd == this.contentMd &&
          other.wordCount == this.wordCount &&
          other.readingMinutes == this.readingMinutes &&
          other.audioUrl == this.audioUrl &&
          other.publishedAt == this.publishedAt);
}

class BlogPostsCompanion extends UpdateCompanion<BlogPost> {
  final Value<int> id;
  final Value<String> slug;
  final Value<String> title;
  final Value<String> subtitle;
  final Value<String> category;
  final Value<String> difficulty;
  final Value<String> tagsJson;
  final Value<String?> coverAsset;
  final Value<String> contentMd;
  final Value<int> wordCount;
  final Value<int> readingMinutes;
  final Value<String?> audioUrl;
  final Value<DateTime> publishedAt;
  const BlogPostsCompanion({
    this.id = const Value.absent(),
    this.slug = const Value.absent(),
    this.title = const Value.absent(),
    this.subtitle = const Value.absent(),
    this.category = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.coverAsset = const Value.absent(),
    this.contentMd = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.readingMinutes = const Value.absent(),
    this.audioUrl = const Value.absent(),
    this.publishedAt = const Value.absent(),
  });
  BlogPostsCompanion.insert({
    this.id = const Value.absent(),
    required String slug,
    required String title,
    this.subtitle = const Value.absent(),
    this.category = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.coverAsset = const Value.absent(),
    required String contentMd,
    this.wordCount = const Value.absent(),
    this.readingMinutes = const Value.absent(),
    this.audioUrl = const Value.absent(),
    this.publishedAt = const Value.absent(),
  }) : slug = Value(slug),
       title = Value(title),
       contentMd = Value(contentMd);
  static Insertable<BlogPost> custom({
    Expression<int>? id,
    Expression<String>? slug,
    Expression<String>? title,
    Expression<String>? subtitle,
    Expression<String>? category,
    Expression<String>? difficulty,
    Expression<String>? tagsJson,
    Expression<String>? coverAsset,
    Expression<String>? contentMd,
    Expression<int>? wordCount,
    Expression<int>? readingMinutes,
    Expression<String>? audioUrl,
    Expression<DateTime>? publishedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (slug != null) 'slug': slug,
      if (title != null) 'title': title,
      if (subtitle != null) 'subtitle': subtitle,
      if (category != null) 'category': category,
      if (difficulty != null) 'difficulty': difficulty,
      if (tagsJson != null) 'tags_json': tagsJson,
      if (coverAsset != null) 'cover_asset': coverAsset,
      if (contentMd != null) 'content_md': contentMd,
      if (wordCount != null) 'word_count': wordCount,
      if (readingMinutes != null) 'reading_minutes': readingMinutes,
      if (audioUrl != null) 'audio_url': audioUrl,
      if (publishedAt != null) 'published_at': publishedAt,
    });
  }

  BlogPostsCompanion copyWith({
    Value<int>? id,
    Value<String>? slug,
    Value<String>? title,
    Value<String>? subtitle,
    Value<String>? category,
    Value<String>? difficulty,
    Value<String>? tagsJson,
    Value<String?>? coverAsset,
    Value<String>? contentMd,
    Value<int>? wordCount,
    Value<int>? readingMinutes,
    Value<String?>? audioUrl,
    Value<DateTime>? publishedAt,
  }) {
    return BlogPostsCompanion(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      tagsJson: tagsJson ?? this.tagsJson,
      coverAsset: coverAsset ?? this.coverAsset,
      contentMd: contentMd ?? this.contentMd,
      wordCount: wordCount ?? this.wordCount,
      readingMinutes: readingMinutes ?? this.readingMinutes,
      audioUrl: audioUrl ?? this.audioUrl,
      publishedAt: publishedAt ?? this.publishedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (subtitle.present) {
      map['subtitle'] = Variable<String>(subtitle.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(difficulty.value);
    }
    if (tagsJson.present) {
      map['tags_json'] = Variable<String>(tagsJson.value);
    }
    if (coverAsset.present) {
      map['cover_asset'] = Variable<String>(coverAsset.value);
    }
    if (contentMd.present) {
      map['content_md'] = Variable<String>(contentMd.value);
    }
    if (wordCount.present) {
      map['word_count'] = Variable<int>(wordCount.value);
    }
    if (readingMinutes.present) {
      map['reading_minutes'] = Variable<int>(readingMinutes.value);
    }
    if (audioUrl.present) {
      map['audio_url'] = Variable<String>(audioUrl.value);
    }
    if (publishedAt.present) {
      map['published_at'] = Variable<DateTime>(publishedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BlogPostsCompanion(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('category: $category, ')
          ..write('difficulty: $difficulty, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('coverAsset: $coverAsset, ')
          ..write('contentMd: $contentMd, ')
          ..write('wordCount: $wordCount, ')
          ..write('readingMinutes: $readingMinutes, ')
          ..write('audioUrl: $audioUrl, ')
          ..write('publishedAt: $publishedAt')
          ..write(')'))
        .toString();
  }
}

class $ContentMetaTable extends ContentMeta
    with TableInfo<$ContentMetaTable, ContentMetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContentMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _metaKeyMeta = const VerificationMeta(
    'metaKey',
  );
  @override
  late final GeneratedColumn<String> metaKey = GeneratedColumn<String>(
    'meta_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metaValueMeta = const VerificationMeta(
    'metaValue',
  );
  @override
  late final GeneratedColumn<String> metaValue = GeneratedColumn<String>(
    'meta_value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [metaKey, metaValue];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'content_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContentMetaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('meta_key')) {
      context.handle(
        _metaKeyMeta,
        metaKey.isAcceptableOrUnknown(data['meta_key']!, _metaKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_metaKeyMeta);
    }
    if (data.containsKey('meta_value')) {
      context.handle(
        _metaValueMeta,
        metaValue.isAcceptableOrUnknown(data['meta_value']!, _metaValueMeta),
      );
    } else if (isInserting) {
      context.missing(_metaValueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {metaKey};
  @override
  ContentMetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContentMetaData(
      metaKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta_key'],
      )!,
      metaValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta_value'],
      )!,
    );
  }

  @override
  $ContentMetaTable createAlias(String alias) {
    return $ContentMetaTable(attachedDatabase, alias);
  }
}

class ContentMetaData extends DataClass implements Insertable<ContentMetaData> {
  final String metaKey;
  final String metaValue;
  const ContentMetaData({required this.metaKey, required this.metaValue});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['meta_key'] = Variable<String>(metaKey);
    map['meta_value'] = Variable<String>(metaValue);
    return map;
  }

  ContentMetaCompanion toCompanion(bool nullToAbsent) {
    return ContentMetaCompanion(
      metaKey: Value(metaKey),
      metaValue: Value(metaValue),
    );
  }

  factory ContentMetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContentMetaData(
      metaKey: serializer.fromJson<String>(json['metaKey']),
      metaValue: serializer.fromJson<String>(json['metaValue']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'metaKey': serializer.toJson<String>(metaKey),
      'metaValue': serializer.toJson<String>(metaValue),
    };
  }

  ContentMetaData copyWith({String? metaKey, String? metaValue}) =>
      ContentMetaData(
        metaKey: metaKey ?? this.metaKey,
        metaValue: metaValue ?? this.metaValue,
      );
  ContentMetaData copyWithCompanion(ContentMetaCompanion data) {
    return ContentMetaData(
      metaKey: data.metaKey.present ? data.metaKey.value : this.metaKey,
      metaValue: data.metaValue.present ? data.metaValue.value : this.metaValue,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContentMetaData(')
          ..write('metaKey: $metaKey, ')
          ..write('metaValue: $metaValue')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(metaKey, metaValue);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContentMetaData &&
          other.metaKey == this.metaKey &&
          other.metaValue == this.metaValue);
}

class ContentMetaCompanion extends UpdateCompanion<ContentMetaData> {
  final Value<String> metaKey;
  final Value<String> metaValue;
  final Value<int> rowid;
  const ContentMetaCompanion({
    this.metaKey = const Value.absent(),
    this.metaValue = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContentMetaCompanion.insert({
    required String metaKey,
    required String metaValue,
    this.rowid = const Value.absent(),
  }) : metaKey = Value(metaKey),
       metaValue = Value(metaValue);
  static Insertable<ContentMetaData> custom({
    Expression<String>? metaKey,
    Expression<String>? metaValue,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (metaKey != null) 'meta_key': metaKey,
      if (metaValue != null) 'meta_value': metaValue,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContentMetaCompanion copyWith({
    Value<String>? metaKey,
    Value<String>? metaValue,
    Value<int>? rowid,
  }) {
    return ContentMetaCompanion(
      metaKey: metaKey ?? this.metaKey,
      metaValue: metaValue ?? this.metaValue,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (metaKey.present) {
      map['meta_key'] = Variable<String>(metaKey.value);
    }
    if (metaValue.present) {
      map['meta_value'] = Variable<String>(metaValue.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContentMetaCompanion(')
          ..write('metaKey: $metaKey, ')
          ..write('metaValue: $metaValue, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$ContentDatabase extends GeneratedDatabase {
  _$ContentDatabase(QueryExecutor e) : super(e);
  $ContentDatabaseManager get managers => $ContentDatabaseManager(this);
  late final $PhoneticItemsTable phoneticItems = $PhoneticItemsTable(this);
  late final $PartsOfSpeechTable partsOfSpeech = $PartsOfSpeechTable(this);
  late final $GrammarChaptersTable grammarChapters = $GrammarChaptersTable(
    this,
  );
  late final $WordsTable words = $WordsTable(this);
  late final $WordExamplesTable wordExamples = $WordExamplesTable(this);
  late final $SpeechesTable speeches = $SpeechesTable(this);
  late final $SpeechSegmentsTable speechSegments = $SpeechSegmentsTable(this);
  late final $BlogPostsTable blogPosts = $BlogPostsTable(this);
  late final $ContentMetaTable contentMeta = $ContentMetaTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    phoneticItems,
    partsOfSpeech,
    grammarChapters,
    words,
    wordExamples,
    speeches,
    speechSegments,
    blogPosts,
    contentMeta,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'words',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('word_examples', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'speeches',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('speech_segments', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$PhoneticItemsTableCreateCompanionBuilder =
    PhoneticItemsCompanion Function({
      Value<int> id,
      required String category,
      required String symbol,
      required String name,
      Value<String> ipaGuide,
      Value<String> articulationTip,
      Value<String?> audioAsset,
      Value<String> examplesJson,
      Value<int> sortOrder,
    });
typedef $$PhoneticItemsTableUpdateCompanionBuilder =
    PhoneticItemsCompanion Function({
      Value<int> id,
      Value<String> category,
      Value<String> symbol,
      Value<String> name,
      Value<String> ipaGuide,
      Value<String> articulationTip,
      Value<String?> audioAsset,
      Value<String> examplesJson,
      Value<int> sortOrder,
    });

class $$PhoneticItemsTableFilterComposer
    extends Composer<_$ContentDatabase, $PhoneticItemsTable> {
  $$PhoneticItemsTableFilterComposer({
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

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ipaGuide => $composableBuilder(
    column: $table.ipaGuide,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get articulationTip => $composableBuilder(
    column: $table.articulationTip,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioAsset => $composableBuilder(
    column: $table.audioAsset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get examplesJson => $composableBuilder(
    column: $table.examplesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PhoneticItemsTableOrderingComposer
    extends Composer<_$ContentDatabase, $PhoneticItemsTable> {
  $$PhoneticItemsTableOrderingComposer({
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

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ipaGuide => $composableBuilder(
    column: $table.ipaGuide,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get articulationTip => $composableBuilder(
    column: $table.articulationTip,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioAsset => $composableBuilder(
    column: $table.audioAsset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get examplesJson => $composableBuilder(
    column: $table.examplesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PhoneticItemsTableAnnotationComposer
    extends Composer<_$ContentDatabase, $PhoneticItemsTable> {
  $$PhoneticItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get symbol =>
      $composableBuilder(column: $table.symbol, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get ipaGuide =>
      $composableBuilder(column: $table.ipaGuide, builder: (column) => column);

  GeneratedColumn<String> get articulationTip => $composableBuilder(
    column: $table.articulationTip,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioAsset => $composableBuilder(
    column: $table.audioAsset,
    builder: (column) => column,
  );

  GeneratedColumn<String> get examplesJson => $composableBuilder(
    column: $table.examplesJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$PhoneticItemsTableTableManager
    extends
        RootTableManager<
          _$ContentDatabase,
          $PhoneticItemsTable,
          PhoneticItem,
          $$PhoneticItemsTableFilterComposer,
          $$PhoneticItemsTableOrderingComposer,
          $$PhoneticItemsTableAnnotationComposer,
          $$PhoneticItemsTableCreateCompanionBuilder,
          $$PhoneticItemsTableUpdateCompanionBuilder,
          (
            PhoneticItem,
            BaseReferences<
              _$ContentDatabase,
              $PhoneticItemsTable,
              PhoneticItem
            >,
          ),
          PhoneticItem,
          PrefetchHooks Function()
        > {
  $$PhoneticItemsTableTableManager(
    _$ContentDatabase db,
    $PhoneticItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PhoneticItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PhoneticItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PhoneticItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> symbol = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> ipaGuide = const Value.absent(),
                Value<String> articulationTip = const Value.absent(),
                Value<String?> audioAsset = const Value.absent(),
                Value<String> examplesJson = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => PhoneticItemsCompanion(
                id: id,
                category: category,
                symbol: symbol,
                name: name,
                ipaGuide: ipaGuide,
                articulationTip: articulationTip,
                audioAsset: audioAsset,
                examplesJson: examplesJson,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String category,
                required String symbol,
                required String name,
                Value<String> ipaGuide = const Value.absent(),
                Value<String> articulationTip = const Value.absent(),
                Value<String?> audioAsset = const Value.absent(),
                Value<String> examplesJson = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => PhoneticItemsCompanion.insert(
                id: id,
                category: category,
                symbol: symbol,
                name: name,
                ipaGuide: ipaGuide,
                articulationTip: articulationTip,
                audioAsset: audioAsset,
                examplesJson: examplesJson,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PhoneticItemsTable, PhoneticItem>(table),
                  BaseReferences<
                    _$ContentDatabase,
                    $PhoneticItemsTable,
                    PhoneticItem
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PhoneticItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$ContentDatabase,
      $PhoneticItemsTable,
      PhoneticItem,
      $$PhoneticItemsTableFilterComposer,
      $$PhoneticItemsTableOrderingComposer,
      $$PhoneticItemsTableAnnotationComposer,
      $$PhoneticItemsTableCreateCompanionBuilder,
      $$PhoneticItemsTableUpdateCompanionBuilder,
      (
        PhoneticItem,
        BaseReferences<_$ContentDatabase, $PhoneticItemsTable, PhoneticItem>,
      ),
      PhoneticItem,
      PrefetchHooks Function()
    >;
typedef $$PartsOfSpeechTableCreateCompanionBuilder =
    PartsOfSpeechCompanion Function({
      Value<int> id,
      required String code,
      required String nameEn,
      required String nameCn,
      required String summary,
      required String rulesMd,
      Value<String> examplesJson,
      Value<int> sortOrder,
    });
typedef $$PartsOfSpeechTableUpdateCompanionBuilder =
    PartsOfSpeechCompanion Function({
      Value<int> id,
      Value<String> code,
      Value<String> nameEn,
      Value<String> nameCn,
      Value<String> summary,
      Value<String> rulesMd,
      Value<String> examplesJson,
      Value<int> sortOrder,
    });

class $$PartsOfSpeechTableFilterComposer
    extends Composer<_$ContentDatabase, $PartsOfSpeechTable> {
  $$PartsOfSpeechTableFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameCn => $composableBuilder(
    column: $table.nameCn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rulesMd => $composableBuilder(
    column: $table.rulesMd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get examplesJson => $composableBuilder(
    column: $table.examplesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PartsOfSpeechTableOrderingComposer
    extends Composer<_$ContentDatabase, $PartsOfSpeechTable> {
  $$PartsOfSpeechTableOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameCn => $composableBuilder(
    column: $table.nameCn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rulesMd => $composableBuilder(
    column: $table.rulesMd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get examplesJson => $composableBuilder(
    column: $table.examplesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PartsOfSpeechTableAnnotationComposer
    extends Composer<_$ContentDatabase, $PartsOfSpeechTable> {
  $$PartsOfSpeechTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get nameCn =>
      $composableBuilder(column: $table.nameCn, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get rulesMd =>
      $composableBuilder(column: $table.rulesMd, builder: (column) => column);

  GeneratedColumn<String> get examplesJson => $composableBuilder(
    column: $table.examplesJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$PartsOfSpeechTableTableManager
    extends
        RootTableManager<
          _$ContentDatabase,
          $PartsOfSpeechTable,
          PartsOfSpeechData,
          $$PartsOfSpeechTableFilterComposer,
          $$PartsOfSpeechTableOrderingComposer,
          $$PartsOfSpeechTableAnnotationComposer,
          $$PartsOfSpeechTableCreateCompanionBuilder,
          $$PartsOfSpeechTableUpdateCompanionBuilder,
          (
            PartsOfSpeechData,
            BaseReferences<
              _$ContentDatabase,
              $PartsOfSpeechTable,
              PartsOfSpeechData
            >,
          ),
          PartsOfSpeechData,
          PrefetchHooks Function()
        > {
  $$PartsOfSpeechTableTableManager(
    _$ContentDatabase db,
    $PartsOfSpeechTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PartsOfSpeechTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PartsOfSpeechTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PartsOfSpeechTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<String> nameCn = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> rulesMd = const Value.absent(),
                Value<String> examplesJson = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => PartsOfSpeechCompanion(
                id: id,
                code: code,
                nameEn: nameEn,
                nameCn: nameCn,
                summary: summary,
                rulesMd: rulesMd,
                examplesJson: examplesJson,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String code,
                required String nameEn,
                required String nameCn,
                required String summary,
                required String rulesMd,
                Value<String> examplesJson = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => PartsOfSpeechCompanion.insert(
                id: id,
                code: code,
                nameEn: nameEn,
                nameCn: nameCn,
                summary: summary,
                rulesMd: rulesMd,
                examplesJson: examplesJson,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PartsOfSpeechTable, PartsOfSpeechData>(table),
                  BaseReferences<
                    _$ContentDatabase,
                    $PartsOfSpeechTable,
                    PartsOfSpeechData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PartsOfSpeechTableProcessedTableManager =
    ProcessedTableManager<
      _$ContentDatabase,
      $PartsOfSpeechTable,
      PartsOfSpeechData,
      $$PartsOfSpeechTableFilterComposer,
      $$PartsOfSpeechTableOrderingComposer,
      $$PartsOfSpeechTableAnnotationComposer,
      $$PartsOfSpeechTableCreateCompanionBuilder,
      $$PartsOfSpeechTableUpdateCompanionBuilder,
      (
        PartsOfSpeechData,
        BaseReferences<
          _$ContentDatabase,
          $PartsOfSpeechTable,
          PartsOfSpeechData
        >,
      ),
      PartsOfSpeechData,
      PrefetchHooks Function()
    >;
typedef $$GrammarChaptersTableCreateCompanionBuilder =
    GrammarChaptersCompanion Function({
      Value<int> id,
      required String slug,
      Value<int?> parentId,
      required String title,
      Value<String> level,
      required String summary,
      required String contentMd,
      Value<String> examplesJson,
      Value<int> sortOrder,
    });
typedef $$GrammarChaptersTableUpdateCompanionBuilder =
    GrammarChaptersCompanion Function({
      Value<int> id,
      Value<String> slug,
      Value<int?> parentId,
      Value<String> title,
      Value<String> level,
      Value<String> summary,
      Value<String> contentMd,
      Value<String> examplesJson,
      Value<int> sortOrder,
    });

class $$GrammarChaptersTableFilterComposer
    extends Composer<_$ContentDatabase, $GrammarChaptersTable> {
  $$GrammarChaptersTableFilterComposer({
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

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentMd => $composableBuilder(
    column: $table.contentMd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get examplesJson => $composableBuilder(
    column: $table.examplesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GrammarChaptersTableOrderingComposer
    extends Composer<_$ContentDatabase, $GrammarChaptersTable> {
  $$GrammarChaptersTableOrderingComposer({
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

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentMd => $composableBuilder(
    column: $table.contentMd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get examplesJson => $composableBuilder(
    column: $table.examplesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GrammarChaptersTableAnnotationComposer
    extends Composer<_$ContentDatabase, $GrammarChaptersTable> {
  $$GrammarChaptersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<int> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get contentMd =>
      $composableBuilder(column: $table.contentMd, builder: (column) => column);

  GeneratedColumn<String> get examplesJson => $composableBuilder(
    column: $table.examplesJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$GrammarChaptersTableTableManager
    extends
        RootTableManager<
          _$ContentDatabase,
          $GrammarChaptersTable,
          GrammarChapter,
          $$GrammarChaptersTableFilterComposer,
          $$GrammarChaptersTableOrderingComposer,
          $$GrammarChaptersTableAnnotationComposer,
          $$GrammarChaptersTableCreateCompanionBuilder,
          $$GrammarChaptersTableUpdateCompanionBuilder,
          (
            GrammarChapter,
            BaseReferences<
              _$ContentDatabase,
              $GrammarChaptersTable,
              GrammarChapter
            >,
          ),
          GrammarChapter,
          PrefetchHooks Function()
        > {
  $$GrammarChaptersTableTableManager(
    _$ContentDatabase db,
    $GrammarChaptersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GrammarChaptersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GrammarChaptersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GrammarChaptersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<int?> parentId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> contentMd = const Value.absent(),
                Value<String> examplesJson = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => GrammarChaptersCompanion(
                id: id,
                slug: slug,
                parentId: parentId,
                title: title,
                level: level,
                summary: summary,
                contentMd: contentMd,
                examplesJson: examplesJson,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String slug,
                Value<int?> parentId = const Value.absent(),
                required String title,
                Value<String> level = const Value.absent(),
                required String summary,
                required String contentMd,
                Value<String> examplesJson = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => GrammarChaptersCompanion.insert(
                id: id,
                slug: slug,
                parentId: parentId,
                title: title,
                level: level,
                summary: summary,
                contentMd: contentMd,
                examplesJson: examplesJson,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GrammarChaptersTable, GrammarChapter>(table),
                  BaseReferences<
                    _$ContentDatabase,
                    $GrammarChaptersTable,
                    GrammarChapter
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GrammarChaptersTableProcessedTableManager =
    ProcessedTableManager<
      _$ContentDatabase,
      $GrammarChaptersTable,
      GrammarChapter,
      $$GrammarChaptersTableFilterComposer,
      $$GrammarChaptersTableOrderingComposer,
      $$GrammarChaptersTableAnnotationComposer,
      $$GrammarChaptersTableCreateCompanionBuilder,
      $$GrammarChaptersTableUpdateCompanionBuilder,
      (
        GrammarChapter,
        BaseReferences<
          _$ContentDatabase,
          $GrammarChaptersTable,
          GrammarChapter
        >,
      ),
      GrammarChapter,
      PrefetchHooks Function()
    >;
typedef $$WordsTableCreateCompanionBuilder = WordsCompanion Function({
  Value<int> id,
  required String word,
  Value<String> phonetic,
  Value<String> phoneticUs,
  Value<String> phoneticUk,
  Value<String> partOfSpeech,
  Value<String> posTagsJson,
  Value<String> enDefinition,
  required String cnDefinition,
  Value<String> examTags,
  Value<String> exampleEn,
  Value<String> exampleZh,
  Value<String> funMnemonic,
  Value<String> memoryTips,
  Value<String> level,
  Value<int> frequencyRank,
  Value<String> lexiconVersion,
  Value<String?> audioUsUrl,
  Value<String?> audioUkUrl,
  Value<DateTime> createdAt,
});
typedef $$WordsTableUpdateCompanionBuilder = WordsCompanion Function({
  Value<int> id,
  Value<String> word,
  Value<String> phonetic,
  Value<String> phoneticUs,
  Value<String> phoneticUk,
  Value<String> partOfSpeech,
  Value<String> posTagsJson,
  Value<String> enDefinition,
  Value<String> cnDefinition,
  Value<String> examTags,
  Value<String> exampleEn,
  Value<String> exampleZh,
  Value<String> funMnemonic,
  Value<String> memoryTips,
  Value<String> level,
  Value<int> frequencyRank,
  Value<String> lexiconVersion,
  Value<String?> audioUsUrl,
  Value<String?> audioUkUrl,
  Value<DateTime> createdAt,
});

final class $$WordsTableReferences
    extends BaseReferences<_$ContentDatabase, $WordsTable, Word> {
  $$WordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$WordExamplesTable, List<WordExample>>
  _wordExamplesRefsTable(_$ContentDatabase db) => MultiTypedResultKey.fromTable(
    db.wordExamples,
    aliasName: 'words__id__word_examples__word_id',
  );

  $$WordExamplesTableProcessedTableManager get wordExamplesRefs {
    final manager = $$WordExamplesTableTableManager(
      $_db,
      $_db.wordExamples,
    ).filter((f) => f.wordId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_wordExamplesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WordsTableFilterComposer
    extends Composer<_$ContentDatabase, $WordsTable> {
  $$WordsTableFilterComposer({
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

  ColumnFilters<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phonetic => $composableBuilder(
    column: $table.phonetic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneticUs => $composableBuilder(
    column: $table.phoneticUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneticUk => $composableBuilder(
    column: $table.phoneticUk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partOfSpeech => $composableBuilder(
    column: $table.partOfSpeech,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get posTagsJson => $composableBuilder(
    column: $table.posTagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get enDefinition => $composableBuilder(
    column: $table.enDefinition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cnDefinition => $composableBuilder(
    column: $table.cnDefinition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get examTags => $composableBuilder(
    column: $table.examTags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleEn => $composableBuilder(
    column: $table.exampleEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleZh => $composableBuilder(
    column: $table.exampleZh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get funMnemonic => $composableBuilder(
    column: $table.funMnemonic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memoryTips => $composableBuilder(
    column: $table.memoryTips,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get frequencyRank => $composableBuilder(
    column: $table.frequencyRank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lexiconVersion => $composableBuilder(
    column: $table.lexiconVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioUsUrl => $composableBuilder(
    column: $table.audioUsUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioUkUrl => $composableBuilder(
    column: $table.audioUkUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> wordExamplesRefs(
    Expression<bool> Function($$WordExamplesTableFilterComposer f) f,
  ) {
    final $$WordExamplesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordExamples,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordExamplesTableFilterComposer(
            $db: $db,
            $table: $db.wordExamples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WordsTableOrderingComposer
    extends Composer<_$ContentDatabase, $WordsTable> {
  $$WordsTableOrderingComposer({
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

  ColumnOrderings<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phonetic => $composableBuilder(
    column: $table.phonetic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneticUs => $composableBuilder(
    column: $table.phoneticUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneticUk => $composableBuilder(
    column: $table.phoneticUk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partOfSpeech => $composableBuilder(
    column: $table.partOfSpeech,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get posTagsJson => $composableBuilder(
    column: $table.posTagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get enDefinition => $composableBuilder(
    column: $table.enDefinition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cnDefinition => $composableBuilder(
    column: $table.cnDefinition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get examTags => $composableBuilder(
    column: $table.examTags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleEn => $composableBuilder(
    column: $table.exampleEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleZh => $composableBuilder(
    column: $table.exampleZh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get funMnemonic => $composableBuilder(
    column: $table.funMnemonic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memoryTips => $composableBuilder(
    column: $table.memoryTips,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get frequencyRank => $composableBuilder(
    column: $table.frequencyRank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lexiconVersion => $composableBuilder(
    column: $table.lexiconVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioUsUrl => $composableBuilder(
    column: $table.audioUsUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioUkUrl => $composableBuilder(
    column: $table.audioUkUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WordsTableAnnotationComposer
    extends Composer<_$ContentDatabase, $WordsTable> {
  $$WordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get word =>
      $composableBuilder(column: $table.word, builder: (column) => column);

  GeneratedColumn<String> get phonetic =>
      $composableBuilder(column: $table.phonetic, builder: (column) => column);

  GeneratedColumn<String> get phoneticUs => $composableBuilder(
    column: $table.phoneticUs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phoneticUk => $composableBuilder(
    column: $table.phoneticUk,
    builder: (column) => column,
  );

  GeneratedColumn<String> get partOfSpeech => $composableBuilder(
    column: $table.partOfSpeech,
    builder: (column) => column,
  );

  GeneratedColumn<String> get posTagsJson => $composableBuilder(
    column: $table.posTagsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get enDefinition => $composableBuilder(
    column: $table.enDefinition,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cnDefinition => $composableBuilder(
    column: $table.cnDefinition,
    builder: (column) => column,
  );

  GeneratedColumn<String> get examTags =>
      $composableBuilder(column: $table.examTags, builder: (column) => column);

  GeneratedColumn<String> get exampleEn =>
      $composableBuilder(column: $table.exampleEn, builder: (column) => column);

  GeneratedColumn<String> get exampleZh =>
      $composableBuilder(column: $table.exampleZh, builder: (column) => column);

  GeneratedColumn<String> get funMnemonic => $composableBuilder(
    column: $table.funMnemonic,
    builder: (column) => column,
  );

  GeneratedColumn<String> get memoryTips => $composableBuilder(
    column: $table.memoryTips,
    builder: (column) => column,
  );

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<int> get frequencyRank => $composableBuilder(
    column: $table.frequencyRank,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lexiconVersion => $composableBuilder(
    column: $table.lexiconVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioUsUrl => $composableBuilder(
    column: $table.audioUsUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioUkUrl => $composableBuilder(
    column: $table.audioUkUrl,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> wordExamplesRefs<T extends Object>(
    Expression<T> Function($$WordExamplesTableAnnotationComposer a) f,
  ) {
    final $$WordExamplesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordExamples,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordExamplesTableAnnotationComposer(
            $db: $db,
            $table: $db.wordExamples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WordsTableTableManager
    extends
        RootTableManager<
          _$ContentDatabase,
          $WordsTable,
          Word,
          $$WordsTableFilterComposer,
          $$WordsTableOrderingComposer,
          $$WordsTableAnnotationComposer,
          $$WordsTableCreateCompanionBuilder,
          $$WordsTableUpdateCompanionBuilder,
          (Word, $$WordsTableReferences),
          Word,
          PrefetchHooks Function({bool wordExamplesRefs})
        > {
  $$WordsTableTableManager(_$ContentDatabase db, $WordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> word = const Value.absent(),
                Value<String> phonetic = const Value.absent(),
                Value<String> phoneticUs = const Value.absent(),
                Value<String> phoneticUk = const Value.absent(),
                Value<String> partOfSpeech = const Value.absent(),
                Value<String> posTagsJson = const Value.absent(),
                Value<String> enDefinition = const Value.absent(),
                Value<String> cnDefinition = const Value.absent(),
                Value<String> examTags = const Value.absent(),
                Value<String> exampleEn = const Value.absent(),
                Value<String> exampleZh = const Value.absent(),
                Value<String> funMnemonic = const Value.absent(),
                Value<String> memoryTips = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<int> frequencyRank = const Value.absent(),
                Value<String> lexiconVersion = const Value.absent(),
                Value<String?> audioUsUrl = const Value.absent(),
                Value<String?> audioUkUrl = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => WordsCompanion(
                id: id,
                word: word,
                phonetic: phonetic,
                phoneticUs: phoneticUs,
                phoneticUk: phoneticUk,
                partOfSpeech: partOfSpeech,
                posTagsJson: posTagsJson,
                enDefinition: enDefinition,
                cnDefinition: cnDefinition,
                examTags: examTags,
                exampleEn: exampleEn,
                exampleZh: exampleZh,
                funMnemonic: funMnemonic,
                memoryTips: memoryTips,
                level: level,
                frequencyRank: frequencyRank,
                lexiconVersion: lexiconVersion,
                audioUsUrl: audioUsUrl,
                audioUkUrl: audioUkUrl,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String word,
                Value<String> phonetic = const Value.absent(),
                Value<String> phoneticUs = const Value.absent(),
                Value<String> phoneticUk = const Value.absent(),
                Value<String> partOfSpeech = const Value.absent(),
                Value<String> posTagsJson = const Value.absent(),
                Value<String> enDefinition = const Value.absent(),
                required String cnDefinition,
                Value<String> examTags = const Value.absent(),
                Value<String> exampleEn = const Value.absent(),
                Value<String> exampleZh = const Value.absent(),
                Value<String> funMnemonic = const Value.absent(),
                Value<String> memoryTips = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<int> frequencyRank = const Value.absent(),
                Value<String> lexiconVersion = const Value.absent(),
                Value<String?> audioUsUrl = const Value.absent(),
                Value<String?> audioUkUrl = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => WordsCompanion.insert(
                id: id,
                word: word,
                phonetic: phonetic,
                phoneticUs: phoneticUs,
                phoneticUk: phoneticUk,
                partOfSpeech: partOfSpeech,
                posTagsJson: posTagsJson,
                enDefinition: enDefinition,
                cnDefinition: cnDefinition,
                examTags: examTags,
                exampleEn: exampleEn,
                exampleZh: exampleZh,
                funMnemonic: funMnemonic,
                memoryTips: memoryTips,
                level: level,
                frequencyRank: frequencyRank,
                lexiconVersion: lexiconVersion,
                audioUsUrl: audioUsUrl,
                audioUkUrl: audioUkUrl,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordsTable, Word>(table),
                  $$WordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wordExamplesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (wordExamplesRefs) db.wordExamples],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (wordExamplesRefs)
                    await $_getPrefetchedDataByColumns<
                      Word,
                      $WordsTable,
                      WordExample,
                      $WordExamplesTable
                    >(
                      currentTable: table,
                      referencedTable: $$WordsTableReferences
                          ._wordExamplesRefsTable(db),
                      managerFromTypedResult: (p0) => $$WordsTableReferences(
                        db,
                        table,
                        p0,
                      ).wordExamplesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'word_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$WordsTableProcessedTableManager =
    ProcessedTableManager<
      _$ContentDatabase,
      $WordsTable,
      Word,
      $$WordsTableFilterComposer,
      $$WordsTableOrderingComposer,
      $$WordsTableAnnotationComposer,
      $$WordsTableCreateCompanionBuilder,
      $$WordsTableUpdateCompanionBuilder,
      (Word, $$WordsTableReferences),
      Word,
      PrefetchHooks Function({bool wordExamplesRefs})
    >;
typedef $$WordExamplesTableCreateCompanionBuilder =
    WordExamplesCompanion Function({
      Value<int> id,
      required int wordId,
      required String enSentence,
      required String cnTranslation,
      Value<String?> audioUrl,
      Value<int> sortOrder,
    });
typedef $$WordExamplesTableUpdateCompanionBuilder =
    WordExamplesCompanion Function({
      Value<int> id,
      Value<int> wordId,
      Value<String> enSentence,
      Value<String> cnTranslation,
      Value<String?> audioUrl,
      Value<int> sortOrder,
    });

final class $$WordExamplesTableReferences
    extends BaseReferences<_$ContentDatabase, $WordExamplesTable, WordExample> {
  $$WordExamplesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WordsTable _wordIdTable(_$ContentDatabase db) =>
      db.words.createAlias('word_examples__word_id__words__id');

  $$WordsTableProcessedTableManager get wordId {
    final $_column = $_itemColumn<int>('word_id')!;

    final manager = $$WordsTableTableManager(
      $_db,
      $_db.words,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_wordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WordExamplesTableFilterComposer
    extends Composer<_$ContentDatabase, $WordExamplesTable> {
  $$WordExamplesTableFilterComposer({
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

  ColumnFilters<String> get enSentence => $composableBuilder(
    column: $table.enSentence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cnTranslation => $composableBuilder(
    column: $table.cnTranslation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioUrl => $composableBuilder(
    column: $table.audioUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$WordsTableFilterComposer get wordId {
    final $$WordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableFilterComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordExamplesTableOrderingComposer
    extends Composer<_$ContentDatabase, $WordExamplesTable> {
  $$WordExamplesTableOrderingComposer({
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

  ColumnOrderings<String> get enSentence => $composableBuilder(
    column: $table.enSentence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cnTranslation => $composableBuilder(
    column: $table.cnTranslation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioUrl => $composableBuilder(
    column: $table.audioUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$WordsTableOrderingComposer get wordId {
    final $$WordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableOrderingComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordExamplesTableAnnotationComposer
    extends Composer<_$ContentDatabase, $WordExamplesTable> {
  $$WordExamplesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get enSentence => $composableBuilder(
    column: $table.enSentence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cnTranslation => $composableBuilder(
    column: $table.cnTranslation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioUrl =>
      $composableBuilder(column: $table.audioUrl, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$WordsTableAnnotationComposer get wordId {
    final $$WordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableAnnotationComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordExamplesTableTableManager
    extends
        RootTableManager<
          _$ContentDatabase,
          $WordExamplesTable,
          WordExample,
          $$WordExamplesTableFilterComposer,
          $$WordExamplesTableOrderingComposer,
          $$WordExamplesTableAnnotationComposer,
          $$WordExamplesTableCreateCompanionBuilder,
          $$WordExamplesTableUpdateCompanionBuilder,
          (WordExample, $$WordExamplesTableReferences),
          WordExample,
          PrefetchHooks Function({bool wordId})
        > {
  $$WordExamplesTableTableManager(
    _$ContentDatabase db,
    $WordExamplesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordExamplesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordExamplesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordExamplesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> wordId = const Value.absent(),
                Value<String> enSentence = const Value.absent(),
                Value<String> cnTranslation = const Value.absent(),
                Value<String?> audioUrl = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => WordExamplesCompanion(
                id: id,
                wordId: wordId,
                enSentence: enSentence,
                cnTranslation: cnTranslation,
                audioUrl: audioUrl,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int wordId,
                required String enSentence,
                required String cnTranslation,
                Value<String?> audioUrl = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => WordExamplesCompanion.insert(
                id: id,
                wordId: wordId,
                enSentence: enSentence,
                cnTranslation: cnTranslation,
                audioUrl: audioUrl,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordExamplesTable, WordExample>(table),
                  $$WordExamplesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wordId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (wordId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.wordId,
                        referencedTable: $$WordExamplesTableReferences
                            ._wordIdTable(db),
                        referencedColumn: $$WordExamplesTableReferences
                            ._wordIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$WordExamplesTableProcessedTableManager =
    ProcessedTableManager<
      _$ContentDatabase,
      $WordExamplesTable,
      WordExample,
      $$WordExamplesTableFilterComposer,
      $$WordExamplesTableOrderingComposer,
      $$WordExamplesTableAnnotationComposer,
      $$WordExamplesTableCreateCompanionBuilder,
      $$WordExamplesTableUpdateCompanionBuilder,
      (WordExample, $$WordExamplesTableReferences),
      WordExample,
      PrefetchHooks Function({bool wordId})
    >;
typedef $$SpeechesTableCreateCompanionBuilder = SpeechesCompanion Function({
  Value<int> id,
  required String slug,
  required String titleEn,
  required String titleCn,
  required String speaker,
  Value<int?> speechYear,
  Value<String> difficulty,
  required String summaryCn,
  Value<String?> coverAsset,
  Value<String?> audioUrl,
  Value<String?> localAudioPath,
  Value<int> durationMs,
  Value<int> sortOrder,
});
typedef $$SpeechesTableUpdateCompanionBuilder = SpeechesCompanion Function({
  Value<int> id,
  Value<String> slug,
  Value<String> titleEn,
  Value<String> titleCn,
  Value<String> speaker,
  Value<int?> speechYear,
  Value<String> difficulty,
  Value<String> summaryCn,
  Value<String?> coverAsset,
  Value<String?> audioUrl,
  Value<String?> localAudioPath,
  Value<int> durationMs,
  Value<int> sortOrder,
});

final class $$SpeechesTableReferences
    extends BaseReferences<_$ContentDatabase, $SpeechesTable, Speech> {
  $$SpeechesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SpeechSegmentsTable, List<SpeechSegment>>
  _speechSegmentsRefsTable(_$ContentDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.speechSegments,
        aliasName: 'speeches__id__speech_segments__speech_id',
      );

  $$SpeechSegmentsTableProcessedTableManager get speechSegmentsRefs {
    final manager = $$SpeechSegmentsTableTableManager(
      $_db,
      $_db.speechSegments,
    ).filter((f) => f.speechId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_speechSegmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SpeechesTableFilterComposer
    extends Composer<_$ContentDatabase, $SpeechesTable> {
  $$SpeechesTableFilterComposer({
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

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleEn => $composableBuilder(
    column: $table.titleEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleCn => $composableBuilder(
    column: $table.titleCn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get speaker => $composableBuilder(
    column: $table.speaker,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get speechYear => $composableBuilder(
    column: $table.speechYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summaryCn => $composableBuilder(
    column: $table.summaryCn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverAsset => $composableBuilder(
    column: $table.coverAsset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioUrl => $composableBuilder(
    column: $table.audioUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localAudioPath => $composableBuilder(
    column: $table.localAudioPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> speechSegmentsRefs(
    Expression<bool> Function($$SpeechSegmentsTableFilterComposer f) f,
  ) {
    final $$SpeechSegmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.speechSegments,
      getReferencedColumn: (t) => t.speechId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SpeechSegmentsTableFilterComposer(
            $db: $db,
            $table: $db.speechSegments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SpeechesTableOrderingComposer
    extends Composer<_$ContentDatabase, $SpeechesTable> {
  $$SpeechesTableOrderingComposer({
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

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleEn => $composableBuilder(
    column: $table.titleEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleCn => $composableBuilder(
    column: $table.titleCn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get speaker => $composableBuilder(
    column: $table.speaker,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get speechYear => $composableBuilder(
    column: $table.speechYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summaryCn => $composableBuilder(
    column: $table.summaryCn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverAsset => $composableBuilder(
    column: $table.coverAsset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioUrl => $composableBuilder(
    column: $table.audioUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localAudioPath => $composableBuilder(
    column: $table.localAudioPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SpeechesTableAnnotationComposer
    extends Composer<_$ContentDatabase, $SpeechesTable> {
  $$SpeechesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get titleEn =>
      $composableBuilder(column: $table.titleEn, builder: (column) => column);

  GeneratedColumn<String> get titleCn =>
      $composableBuilder(column: $table.titleCn, builder: (column) => column);

  GeneratedColumn<String> get speaker =>
      $composableBuilder(column: $table.speaker, builder: (column) => column);

  GeneratedColumn<int> get speechYear => $composableBuilder(
    column: $table.speechYear,
    builder: (column) => column,
  );

  GeneratedColumn<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get summaryCn =>
      $composableBuilder(column: $table.summaryCn, builder: (column) => column);

  GeneratedColumn<String> get coverAsset => $composableBuilder(
    column: $table.coverAsset,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioUrl =>
      $composableBuilder(column: $table.audioUrl, builder: (column) => column);

  GeneratedColumn<String> get localAudioPath => $composableBuilder(
    column: $table.localAudioPath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  Expression<T> speechSegmentsRefs<T extends Object>(
    Expression<T> Function($$SpeechSegmentsTableAnnotationComposer a) f,
  ) {
    final $$SpeechSegmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.speechSegments,
      getReferencedColumn: (t) => t.speechId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SpeechSegmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.speechSegments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SpeechesTableTableManager
    extends
        RootTableManager<
          _$ContentDatabase,
          $SpeechesTable,
          Speech,
          $$SpeechesTableFilterComposer,
          $$SpeechesTableOrderingComposer,
          $$SpeechesTableAnnotationComposer,
          $$SpeechesTableCreateCompanionBuilder,
          $$SpeechesTableUpdateCompanionBuilder,
          (Speech, $$SpeechesTableReferences),
          Speech,
          PrefetchHooks Function({bool speechSegmentsRefs})
        > {
  $$SpeechesTableTableManager(_$ContentDatabase db, $SpeechesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SpeechesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SpeechesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SpeechesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<String> titleEn = const Value.absent(),
                Value<String> titleCn = const Value.absent(),
                Value<String> speaker = const Value.absent(),
                Value<int?> speechYear = const Value.absent(),
                Value<String> difficulty = const Value.absent(),
                Value<String> summaryCn = const Value.absent(),
                Value<String?> coverAsset = const Value.absent(),
                Value<String?> audioUrl = const Value.absent(),
                Value<String?> localAudioPath = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => SpeechesCompanion(
                id: id,
                slug: slug,
                titleEn: titleEn,
                titleCn: titleCn,
                speaker: speaker,
                speechYear: speechYear,
                difficulty: difficulty,
                summaryCn: summaryCn,
                coverAsset: coverAsset,
                audioUrl: audioUrl,
                localAudioPath: localAudioPath,
                durationMs: durationMs,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String slug,
                required String titleEn,
                required String titleCn,
                required String speaker,
                Value<int?> speechYear = const Value.absent(),
                Value<String> difficulty = const Value.absent(),
                required String summaryCn,
                Value<String?> coverAsset = const Value.absent(),
                Value<String?> audioUrl = const Value.absent(),
                Value<String?> localAudioPath = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => SpeechesCompanion.insert(
                id: id,
                slug: slug,
                titleEn: titleEn,
                titleCn: titleCn,
                speaker: speaker,
                speechYear: speechYear,
                difficulty: difficulty,
                summaryCn: summaryCn,
                coverAsset: coverAsset,
                audioUrl: audioUrl,
                localAudioPath: localAudioPath,
                durationMs: durationMs,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SpeechesTable, Speech>(table),
                  $$SpeechesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({speechSegmentsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (speechSegmentsRefs) db.speechSegments,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (speechSegmentsRefs)
                    await $_getPrefetchedDataByColumns<
                      Speech,
                      $SpeechesTable,
                      SpeechSegment,
                      $SpeechSegmentsTable
                    >(
                      currentTable: table,
                      referencedTable: $$SpeechesTableReferences
                          ._speechSegmentsRefsTable(db),
                      managerFromTypedResult: (p0) => $$SpeechesTableReferences(
                        db,
                        table,
                        p0,
                      ).speechSegmentsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'speech_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SpeechesTableProcessedTableManager =
    ProcessedTableManager<
      _$ContentDatabase,
      $SpeechesTable,
      Speech,
      $$SpeechesTableFilterComposer,
      $$SpeechesTableOrderingComposer,
      $$SpeechesTableAnnotationComposer,
      $$SpeechesTableCreateCompanionBuilder,
      $$SpeechesTableUpdateCompanionBuilder,
      (Speech, $$SpeechesTableReferences),
      Speech,
      PrefetchHooks Function({bool speechSegmentsRefs})
    >;
typedef $$SpeechSegmentsTableCreateCompanionBuilder =
    SpeechSegmentsCompanion Function({
      Value<int> id,
      required int speechId,
      required int seqNo,
      Value<int> startMs,
      Value<int> endMs,
      required String enText,
      required String cnText,
    });
typedef $$SpeechSegmentsTableUpdateCompanionBuilder =
    SpeechSegmentsCompanion Function({
      Value<int> id,
      Value<int> speechId,
      Value<int> seqNo,
      Value<int> startMs,
      Value<int> endMs,
      Value<String> enText,
      Value<String> cnText,
    });

final class $$SpeechSegmentsTableReferences
    extends
        BaseReferences<_$ContentDatabase, $SpeechSegmentsTable, SpeechSegment> {
  $$SpeechSegmentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SpeechesTable _speechIdTable(_$ContentDatabase db) =>
      db.speeches.createAlias('speech_segments__speech_id__speeches__id');

  $$SpeechesTableProcessedTableManager get speechId {
    final $_column = $_itemColumn<int>('speech_id')!;

    final manager = $$SpeechesTableTableManager(
      $_db,
      $_db.speeches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_speechIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SpeechSegmentsTableFilterComposer
    extends Composer<_$ContentDatabase, $SpeechSegmentsTable> {
  $$SpeechSegmentsTableFilterComposer({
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

  ColumnFilters<int> get seqNo => $composableBuilder(
    column: $table.seqNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMs => $composableBuilder(
    column: $table.startMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endMs => $composableBuilder(
    column: $table.endMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get enText => $composableBuilder(
    column: $table.enText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cnText => $composableBuilder(
    column: $table.cnText,
    builder: (column) => ColumnFilters(column),
  );

  $$SpeechesTableFilterComposer get speechId {
    final $$SpeechesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.speechId,
      referencedTable: $db.speeches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SpeechesTableFilterComposer(
            $db: $db,
            $table: $db.speeches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SpeechSegmentsTableOrderingComposer
    extends Composer<_$ContentDatabase, $SpeechSegmentsTable> {
  $$SpeechSegmentsTableOrderingComposer({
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

  ColumnOrderings<int> get seqNo => $composableBuilder(
    column: $table.seqNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMs => $composableBuilder(
    column: $table.startMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endMs => $composableBuilder(
    column: $table.endMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get enText => $composableBuilder(
    column: $table.enText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cnText => $composableBuilder(
    column: $table.cnText,
    builder: (column) => ColumnOrderings(column),
  );

  $$SpeechesTableOrderingComposer get speechId {
    final $$SpeechesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.speechId,
      referencedTable: $db.speeches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SpeechesTableOrderingComposer(
            $db: $db,
            $table: $db.speeches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SpeechSegmentsTableAnnotationComposer
    extends Composer<_$ContentDatabase, $SpeechSegmentsTable> {
  $$SpeechSegmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get seqNo =>
      $composableBuilder(column: $table.seqNo, builder: (column) => column);

  GeneratedColumn<int> get startMs =>
      $composableBuilder(column: $table.startMs, builder: (column) => column);

  GeneratedColumn<int> get endMs =>
      $composableBuilder(column: $table.endMs, builder: (column) => column);

  GeneratedColumn<String> get enText =>
      $composableBuilder(column: $table.enText, builder: (column) => column);

  GeneratedColumn<String> get cnText =>
      $composableBuilder(column: $table.cnText, builder: (column) => column);

  $$SpeechesTableAnnotationComposer get speechId {
    final $$SpeechesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.speechId,
      referencedTable: $db.speeches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SpeechesTableAnnotationComposer(
            $db: $db,
            $table: $db.speeches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SpeechSegmentsTableTableManager
    extends
        RootTableManager<
          _$ContentDatabase,
          $SpeechSegmentsTable,
          SpeechSegment,
          $$SpeechSegmentsTableFilterComposer,
          $$SpeechSegmentsTableOrderingComposer,
          $$SpeechSegmentsTableAnnotationComposer,
          $$SpeechSegmentsTableCreateCompanionBuilder,
          $$SpeechSegmentsTableUpdateCompanionBuilder,
          (SpeechSegment, $$SpeechSegmentsTableReferences),
          SpeechSegment,
          PrefetchHooks Function({bool speechId})
        > {
  $$SpeechSegmentsTableTableManager(
    _$ContentDatabase db,
    $SpeechSegmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SpeechSegmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SpeechSegmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SpeechSegmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> speechId = const Value.absent(),
                Value<int> seqNo = const Value.absent(),
                Value<int> startMs = const Value.absent(),
                Value<int> endMs = const Value.absent(),
                Value<String> enText = const Value.absent(),
                Value<String> cnText = const Value.absent(),
              }) => SpeechSegmentsCompanion(
                id: id,
                speechId: speechId,
                seqNo: seqNo,
                startMs: startMs,
                endMs: endMs,
                enText: enText,
                cnText: cnText,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int speechId,
                required int seqNo,
                Value<int> startMs = const Value.absent(),
                Value<int> endMs = const Value.absent(),
                required String enText,
                required String cnText,
              }) => SpeechSegmentsCompanion.insert(
                id: id,
                speechId: speechId,
                seqNo: seqNo,
                startMs: startMs,
                endMs: endMs,
                enText: enText,
                cnText: cnText,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SpeechSegmentsTable, SpeechSegment>(table),
                  $$SpeechSegmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({speechId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (speechId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.speechId,
                        referencedTable: $$SpeechSegmentsTableReferences
                            ._speechIdTable(db),
                        referencedColumn: $$SpeechSegmentsTableReferences
                            ._speechIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SpeechSegmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$ContentDatabase,
      $SpeechSegmentsTable,
      SpeechSegment,
      $$SpeechSegmentsTableFilterComposer,
      $$SpeechSegmentsTableOrderingComposer,
      $$SpeechSegmentsTableAnnotationComposer,
      $$SpeechSegmentsTableCreateCompanionBuilder,
      $$SpeechSegmentsTableUpdateCompanionBuilder,
      (SpeechSegment, $$SpeechSegmentsTableReferences),
      SpeechSegment,
      PrefetchHooks Function({bool speechId})
    >;
typedef $$BlogPostsTableCreateCompanionBuilder = BlogPostsCompanion Function({
  Value<int> id,
  required String slug,
  required String title,
  Value<String> subtitle,
  Value<String> category,
  Value<String> difficulty,
  Value<String> tagsJson,
  Value<String?> coverAsset,
  required String contentMd,
  Value<int> wordCount,
  Value<int> readingMinutes,
  Value<String?> audioUrl,
  Value<DateTime> publishedAt,
});
typedef $$BlogPostsTableUpdateCompanionBuilder = BlogPostsCompanion Function({
  Value<int> id,
  Value<String> slug,
  Value<String> title,
  Value<String> subtitle,
  Value<String> category,
  Value<String> difficulty,
  Value<String> tagsJson,
  Value<String?> coverAsset,
  Value<String> contentMd,
  Value<int> wordCount,
  Value<int> readingMinutes,
  Value<String?> audioUrl,
  Value<DateTime> publishedAt,
});

class $$BlogPostsTableFilterComposer
    extends Composer<_$ContentDatabase, $BlogPostsTable> {
  $$BlogPostsTableFilterComposer({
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

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverAsset => $composableBuilder(
    column: $table.coverAsset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentMd => $composableBuilder(
    column: $table.contentMd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get readingMinutes => $composableBuilder(
    column: $table.readingMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioUrl => $composableBuilder(
    column: $table.audioUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BlogPostsTableOrderingComposer
    extends Composer<_$ContentDatabase, $BlogPostsTable> {
  $$BlogPostsTableOrderingComposer({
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

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverAsset => $composableBuilder(
    column: $table.coverAsset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentMd => $composableBuilder(
    column: $table.contentMd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get readingMinutes => $composableBuilder(
    column: $table.readingMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioUrl => $composableBuilder(
    column: $table.audioUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BlogPostsTableAnnotationComposer
    extends Composer<_$ContentDatabase, $BlogPostsTable> {
  $$BlogPostsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get subtitle =>
      $composableBuilder(column: $table.subtitle, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tagsJson =>
      $composableBuilder(column: $table.tagsJson, builder: (column) => column);

  GeneratedColumn<String> get coverAsset => $composableBuilder(
    column: $table.coverAsset,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentMd =>
      $composableBuilder(column: $table.contentMd, builder: (column) => column);

  GeneratedColumn<int> get wordCount =>
      $composableBuilder(column: $table.wordCount, builder: (column) => column);

  GeneratedColumn<int> get readingMinutes => $composableBuilder(
    column: $table.readingMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioUrl =>
      $composableBuilder(column: $table.audioUrl, builder: (column) => column);

  GeneratedColumn<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => column,
  );
}

class $$BlogPostsTableTableManager
    extends
        RootTableManager<
          _$ContentDatabase,
          $BlogPostsTable,
          BlogPost,
          $$BlogPostsTableFilterComposer,
          $$BlogPostsTableOrderingComposer,
          $$BlogPostsTableAnnotationComposer,
          $$BlogPostsTableCreateCompanionBuilder,
          $$BlogPostsTableUpdateCompanionBuilder,
          (
            BlogPost,
            BaseReferences<_$ContentDatabase, $BlogPostsTable, BlogPost>,
          ),
          BlogPost,
          PrefetchHooks Function()
        > {
  $$BlogPostsTableTableManager(_$ContentDatabase db, $BlogPostsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BlogPostsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BlogPostsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BlogPostsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> subtitle = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> difficulty = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<String?> coverAsset = const Value.absent(),
                Value<String> contentMd = const Value.absent(),
                Value<int> wordCount = const Value.absent(),
                Value<int> readingMinutes = const Value.absent(),
                Value<String?> audioUrl = const Value.absent(),
                Value<DateTime> publishedAt = const Value.absent(),
              }) => BlogPostsCompanion(
                id: id,
                slug: slug,
                title: title,
                subtitle: subtitle,
                category: category,
                difficulty: difficulty,
                tagsJson: tagsJson,
                coverAsset: coverAsset,
                contentMd: contentMd,
                wordCount: wordCount,
                readingMinutes: readingMinutes,
                audioUrl: audioUrl,
                publishedAt: publishedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String slug,
                required String title,
                Value<String> subtitle = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> difficulty = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<String?> coverAsset = const Value.absent(),
                required String contentMd,
                Value<int> wordCount = const Value.absent(),
                Value<int> readingMinutes = const Value.absent(),
                Value<String?> audioUrl = const Value.absent(),
                Value<DateTime> publishedAt = const Value.absent(),
              }) => BlogPostsCompanion.insert(
                id: id,
                slug: slug,
                title: title,
                subtitle: subtitle,
                category: category,
                difficulty: difficulty,
                tagsJson: tagsJson,
                coverAsset: coverAsset,
                contentMd: contentMd,
                wordCount: wordCount,
                readingMinutes: readingMinutes,
                audioUrl: audioUrl,
                publishedAt: publishedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BlogPostsTable, BlogPost>(table),
                  BaseReferences<_$ContentDatabase, $BlogPostsTable, BlogPost>(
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

typedef $$BlogPostsTableProcessedTableManager =
    ProcessedTableManager<
      _$ContentDatabase,
      $BlogPostsTable,
      BlogPost,
      $$BlogPostsTableFilterComposer,
      $$BlogPostsTableOrderingComposer,
      $$BlogPostsTableAnnotationComposer,
      $$BlogPostsTableCreateCompanionBuilder,
      $$BlogPostsTableUpdateCompanionBuilder,
      (BlogPost, BaseReferences<_$ContentDatabase, $BlogPostsTable, BlogPost>),
      BlogPost,
      PrefetchHooks Function()
    >;
typedef $$ContentMetaTableCreateCompanionBuilder =
    ContentMetaCompanion Function({
      required String metaKey,
      required String metaValue,
      Value<int> rowid,
    });
typedef $$ContentMetaTableUpdateCompanionBuilder =
    ContentMetaCompanion Function({
      Value<String> metaKey,
      Value<String> metaValue,
      Value<int> rowid,
    });

class $$ContentMetaTableFilterComposer
    extends Composer<_$ContentDatabase, $ContentMetaTable> {
  $$ContentMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get metaKey => $composableBuilder(
    column: $table.metaKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metaValue => $composableBuilder(
    column: $table.metaValue,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ContentMetaTableOrderingComposer
    extends Composer<_$ContentDatabase, $ContentMetaTable> {
  $$ContentMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get metaKey => $composableBuilder(
    column: $table.metaKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metaValue => $composableBuilder(
    column: $table.metaValue,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ContentMetaTableAnnotationComposer
    extends Composer<_$ContentDatabase, $ContentMetaTable> {
  $$ContentMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get metaKey =>
      $composableBuilder(column: $table.metaKey, builder: (column) => column);

  GeneratedColumn<String> get metaValue =>
      $composableBuilder(column: $table.metaValue, builder: (column) => column);
}

class $$ContentMetaTableTableManager
    extends
        RootTableManager<
          _$ContentDatabase,
          $ContentMetaTable,
          ContentMetaData,
          $$ContentMetaTableFilterComposer,
          $$ContentMetaTableOrderingComposer,
          $$ContentMetaTableAnnotationComposer,
          $$ContentMetaTableCreateCompanionBuilder,
          $$ContentMetaTableUpdateCompanionBuilder,
          (
            ContentMetaData,
            BaseReferences<
              _$ContentDatabase,
              $ContentMetaTable,
              ContentMetaData
            >,
          ),
          ContentMetaData,
          PrefetchHooks Function()
        > {
  $$ContentMetaTableTableManager(_$ContentDatabase db, $ContentMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContentMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContentMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContentMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> metaKey = const Value.absent(),
                Value<String> metaValue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContentMetaCompanion(
                metaKey: metaKey,
                metaValue: metaValue,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String metaKey,
                required String metaValue,
                Value<int> rowid = const Value.absent(),
              }) => ContentMetaCompanion.insert(
                metaKey: metaKey,
                metaValue: metaValue,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContentMetaTable, ContentMetaData>(table),
                  BaseReferences<
                    _$ContentDatabase,
                    $ContentMetaTable,
                    ContentMetaData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ContentMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$ContentDatabase,
      $ContentMetaTable,
      ContentMetaData,
      $$ContentMetaTableFilterComposer,
      $$ContentMetaTableOrderingComposer,
      $$ContentMetaTableAnnotationComposer,
      $$ContentMetaTableCreateCompanionBuilder,
      $$ContentMetaTableUpdateCompanionBuilder,
      (
        ContentMetaData,
        BaseReferences<_$ContentDatabase, $ContentMetaTable, ContentMetaData>,
      ),
      ContentMetaData,
      PrefetchHooks Function()
    >;

class $ContentDatabaseManager {
  final _$ContentDatabase _db;
  $ContentDatabaseManager(this._db);
  $$PhoneticItemsTableTableManager get phoneticItems =>
      $$PhoneticItemsTableTableManager(_db, _db.phoneticItems);
  $$PartsOfSpeechTableTableManager get partsOfSpeech =>
      $$PartsOfSpeechTableTableManager(_db, _db.partsOfSpeech);
  $$GrammarChaptersTableTableManager get grammarChapters =>
      $$GrammarChaptersTableTableManager(_db, _db.grammarChapters);
  $$WordsTableTableManager get words =>
      $$WordsTableTableManager(_db, _db.words);
  $$WordExamplesTableTableManager get wordExamples =>
      $$WordExamplesTableTableManager(_db, _db.wordExamples);
  $$SpeechesTableTableManager get speeches =>
      $$SpeechesTableTableManager(_db, _db.speeches);
  $$SpeechSegmentsTableTableManager get speechSegments =>
      $$SpeechSegmentsTableTableManager(_db, _db.speechSegments);
  $$BlogPostsTableTableManager get blogPosts =>
      $$BlogPostsTableTableManager(_db, _db.blogPosts);
  $$ContentMetaTableTableManager get contentMeta =>
      $$ContentMetaTableTableManager(_db, _db.contentMeta);
}
