// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_db.dart';

// ignore_for_file: type=lint
class $UserProfilesTable extends UserProfiles
    with TableInfo<$UserProfilesTable, UserProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
    'sync_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nicknameMeta = const VerificationMeta(
    'nickname',
  );
  @override
  late final GeneratedColumn<String> nickname = GeneratedColumn<String>(
    'nickname',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('AZ Learner'),
  );
  static const VerificationMeta _avatarTypeMeta = const VerificationMeta(
    'avatarType',
  );
  @override
  late final GeneratedColumn<String> avatarType = GeneratedColumn<String>(
    'avatar_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('preset'),
  );
  static const VerificationMeta _avatarValueMeta = const VerificationMeta(
    'avatarValue',
  );
  @override
  late final GeneratedColumn<String> avatarValue = GeneratedColumn<String>(
    'avatar_value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('owl'),
  );
  static const VerificationMeta _bioMeta = const VerificationMeta('bio');
  @override
  late final GeneratedColumn<String> bio = GeneratedColumn<String>(
    'bio',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('从 A 到 Z，每天进步一点点。'),
  );
  static const VerificationMeta _dailyGoalMinutesMeta = const VerificationMeta(
    'dailyGoalMinutes',
  );
  @override
  late final GeneratedColumn<int> dailyGoalMinutes = GeneratedColumn<int>(
    'daily_goal_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(20),
  );
  static const VerificationMeta _dailyNewWordGoalMeta = const VerificationMeta(
    'dailyNewWordGoal',
  );
  @override
  late final GeneratedColumn<int> dailyNewWordGoal = GeneratedColumn<int>(
    'daily_new_word_goal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(20),
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('system'),
  );
  static const VerificationMeta _defaultTtsVoiceMeta = const VerificationMeta(
    'defaultTtsVoice',
  );
  @override
  late final GeneratedColumn<String> defaultTtsVoice = GeneratedColumn<String>(
    'default_tts_voice',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('en-US-JennyNeural'),
  );
  static const VerificationMeta _defaultPlaybackRateMeta =
      const VerificationMeta('defaultPlaybackRate');
  @override
  late final GeneratedColumn<double> defaultPlaybackRate =
      GeneratedColumn<double>(
        'default_playback_rate',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(1.0),
      );
  static const VerificationMeta _slowModeRateMeta = const VerificationMeta(
    'slowModeRate',
  );
  @override
  late final GeneratedColumn<double> slowModeRate = GeneratedColumn<double>(
    'slow_mode_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.70),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    syncId,
    nickname,
    avatarType,
    avatarValue,
    bio,
    dailyGoalMinutes,
    dailyNewWordGoal,
    themeMode,
    defaultTtsVoice,
    defaultPlaybackRate,
    slowModeRate,
    updatedAt,
    deletedAt,
    deviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sync_id')) {
      context.handle(
        _syncIdMeta,
        syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta),
      );
    } else if (isInserting) {
      context.missing(_syncIdMeta);
    }
    if (data.containsKey('nickname')) {
      context.handle(
        _nicknameMeta,
        nickname.isAcceptableOrUnknown(data['nickname']!, _nicknameMeta),
      );
    }
    if (data.containsKey('avatar_type')) {
      context.handle(
        _avatarTypeMeta,
        avatarType.isAcceptableOrUnknown(data['avatar_type']!, _avatarTypeMeta),
      );
    }
    if (data.containsKey('avatar_value')) {
      context.handle(
        _avatarValueMeta,
        avatarValue.isAcceptableOrUnknown(
          data['avatar_value']!,
          _avatarValueMeta,
        ),
      );
    }
    if (data.containsKey('bio')) {
      context.handle(
        _bioMeta,
        bio.isAcceptableOrUnknown(data['bio']!, _bioMeta),
      );
    }
    if (data.containsKey('daily_goal_minutes')) {
      context.handle(
        _dailyGoalMinutesMeta,
        dailyGoalMinutes.isAcceptableOrUnknown(
          data['daily_goal_minutes']!,
          _dailyGoalMinutesMeta,
        ),
      );
    }
    if (data.containsKey('daily_new_word_goal')) {
      context.handle(
        _dailyNewWordGoalMeta,
        dailyNewWordGoal.isAcceptableOrUnknown(
          data['daily_new_word_goal']!,
          _dailyNewWordGoalMeta,
        ),
      );
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    if (data.containsKey('default_tts_voice')) {
      context.handle(
        _defaultTtsVoiceMeta,
        defaultTtsVoice.isAcceptableOrUnknown(
          data['default_tts_voice']!,
          _defaultTtsVoiceMeta,
        ),
      );
    }
    if (data.containsKey('default_playback_rate')) {
      context.handle(
        _defaultPlaybackRateMeta,
        defaultPlaybackRate.isAcceptableOrUnknown(
          data['default_playback_rate']!,
          _defaultPlaybackRateMeta,
        ),
      );
    }
    if (data.containsKey('slow_mode_rate')) {
      context.handle(
        _slowModeRateMeta,
        slowModeRate.isAcceptableOrUnknown(
          data['slow_mode_rate']!,
          _slowModeRateMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {syncId};
  @override
  UserProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfile(
      syncId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_id'],
      )!,
      nickname: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nickname'],
      )!,
      avatarType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_type'],
      )!,
      avatarValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_value'],
      )!,
      bio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bio'],
      )!,
      dailyGoalMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_goal_minutes'],
      )!,
      dailyNewWordGoal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_new_word_goal'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      defaultTtsVoice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_tts_voice'],
      )!,
      defaultPlaybackRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}default_playback_rate'],
      )!,
      slowModeRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}slow_mode_rate'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
    );
  }

  @override
  $UserProfilesTable createAlias(String alias) {
    return $UserProfilesTable(attachedDatabase, alias);
  }
}

class UserProfile extends DataClass implements Insertable<UserProfile> {
  /// 固定单用户同步键 'default'
  final String syncId;
  final String nickname;

  /// 'preset' | 'base64'
  final String avatarType;

  /// 内置头像 ID（如 'owl', 'fox', 'rocket'）或缩略图 Base64
  final String avatarValue;
  final String bio;
  final int dailyGoalMinutes;

  /// 每日新词目标量（默认 20，可在「我的 → 设置 → 学习」修改）
  final int dailyNewWordGoal;

  /// 'system' | 'light' | 'dark'
  final String themeMode;

  /// 默认 Edge Neural TTS 音色
  final String defaultTtsVoice;

  /// 常规播放默认倍速（0.5 - 2.0）
  final double defaultPlaybackRate;

  /// 缓慢听力默认倍速（0.50 - 0.85）
  final double slowModeRate;

  /// UTC 毫秒时间戳（LWW 冲突裁决依据）
  final int updatedAt;

  /// 软删除时间戳（NULL 表示有效）
  final int? deletedAt;

  /// 最后修改来源设备 ID
  final String deviceId;
  const UserProfile({
    required this.syncId,
    required this.nickname,
    required this.avatarType,
    required this.avatarValue,
    required this.bio,
    required this.dailyGoalMinutes,
    required this.dailyNewWordGoal,
    required this.themeMode,
    required this.defaultTtsVoice,
    required this.defaultPlaybackRate,
    required this.slowModeRate,
    required this.updatedAt,
    this.deletedAt,
    required this.deviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sync_id'] = Variable<String>(syncId);
    map['nickname'] = Variable<String>(nickname);
    map['avatar_type'] = Variable<String>(avatarType);
    map['avatar_value'] = Variable<String>(avatarValue);
    map['bio'] = Variable<String>(bio);
    map['daily_goal_minutes'] = Variable<int>(dailyGoalMinutes);
    map['daily_new_word_goal'] = Variable<int>(dailyNewWordGoal);
    map['theme_mode'] = Variable<String>(themeMode);
    map['default_tts_voice'] = Variable<String>(defaultTtsVoice);
    map['default_playback_rate'] = Variable<double>(defaultPlaybackRate);
    map['slow_mode_rate'] = Variable<double>(slowModeRate);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['device_id'] = Variable<String>(deviceId);
    return map;
  }

  UserProfilesCompanion toCompanion(bool nullToAbsent) {
    return UserProfilesCompanion(
      syncId: Value(syncId),
      nickname: Value(nickname),
      avatarType: Value(avatarType),
      avatarValue: Value(avatarValue),
      bio: Value(bio),
      dailyGoalMinutes: Value(dailyGoalMinutes),
      dailyNewWordGoal: Value(dailyNewWordGoal),
      themeMode: Value(themeMode),
      defaultTtsVoice: Value(defaultTtsVoice),
      defaultPlaybackRate: Value(defaultPlaybackRate),
      slowModeRate: Value(slowModeRate),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      deviceId: Value(deviceId),
    );
  }

  factory UserProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProfile(
      syncId: serializer.fromJson<String>(json['syncId']),
      nickname: serializer.fromJson<String>(json['nickname']),
      avatarType: serializer.fromJson<String>(json['avatarType']),
      avatarValue: serializer.fromJson<String>(json['avatarValue']),
      bio: serializer.fromJson<String>(json['bio']),
      dailyGoalMinutes: serializer.fromJson<int>(json['dailyGoalMinutes']),
      dailyNewWordGoal: serializer.fromJson<int>(json['dailyNewWordGoal']),
      themeMode: serializer.fromJson<String>(json['themeMode']),
      defaultTtsVoice: serializer.fromJson<String>(json['defaultTtsVoice']),
      defaultPlaybackRate: serializer.fromJson<double>(
        json['defaultPlaybackRate'],
      ),
      slowModeRate: serializer.fromJson<double>(json['slowModeRate']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'syncId': serializer.toJson<String>(syncId),
      'nickname': serializer.toJson<String>(nickname),
      'avatarType': serializer.toJson<String>(avatarType),
      'avatarValue': serializer.toJson<String>(avatarValue),
      'bio': serializer.toJson<String>(bio),
      'dailyGoalMinutes': serializer.toJson<int>(dailyGoalMinutes),
      'dailyNewWordGoal': serializer.toJson<int>(dailyNewWordGoal),
      'themeMode': serializer.toJson<String>(themeMode),
      'defaultTtsVoice': serializer.toJson<String>(defaultTtsVoice),
      'defaultPlaybackRate': serializer.toJson<double>(defaultPlaybackRate),
      'slowModeRate': serializer.toJson<double>(slowModeRate),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'deviceId': serializer.toJson<String>(deviceId),
    };
  }

  UserProfile copyWith({
    String? syncId,
    String? nickname,
    String? avatarType,
    String? avatarValue,
    String? bio,
    int? dailyGoalMinutes,
    int? dailyNewWordGoal,
    String? themeMode,
    String? defaultTtsVoice,
    double? defaultPlaybackRate,
    double? slowModeRate,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? deviceId,
  }) => UserProfile(
    syncId: syncId ?? this.syncId,
    nickname: nickname ?? this.nickname,
    avatarType: avatarType ?? this.avatarType,
    avatarValue: avatarValue ?? this.avatarValue,
    bio: bio ?? this.bio,
    dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
    dailyNewWordGoal: dailyNewWordGoal ?? this.dailyNewWordGoal,
    themeMode: themeMode ?? this.themeMode,
    defaultTtsVoice: defaultTtsVoice ?? this.defaultTtsVoice,
    defaultPlaybackRate: defaultPlaybackRate ?? this.defaultPlaybackRate,
    slowModeRate: slowModeRate ?? this.slowModeRate,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    deviceId: deviceId ?? this.deviceId,
  );
  UserProfile copyWithCompanion(UserProfilesCompanion data) {
    return UserProfile(
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
      nickname: data.nickname.present ? data.nickname.value : this.nickname,
      avatarType: data.avatarType.present
          ? data.avatarType.value
          : this.avatarType,
      avatarValue: data.avatarValue.present
          ? data.avatarValue.value
          : this.avatarValue,
      bio: data.bio.present ? data.bio.value : this.bio,
      dailyGoalMinutes: data.dailyGoalMinutes.present
          ? data.dailyGoalMinutes.value
          : this.dailyGoalMinutes,
      dailyNewWordGoal: data.dailyNewWordGoal.present
          ? data.dailyNewWordGoal.value
          : this.dailyNewWordGoal,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      defaultTtsVoice: data.defaultTtsVoice.present
          ? data.defaultTtsVoice.value
          : this.defaultTtsVoice,
      defaultPlaybackRate: data.defaultPlaybackRate.present
          ? data.defaultPlaybackRate.value
          : this.defaultPlaybackRate,
      slowModeRate: data.slowModeRate.present
          ? data.slowModeRate.value
          : this.slowModeRate,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProfile(')
          ..write('syncId: $syncId, ')
          ..write('nickname: $nickname, ')
          ..write('avatarType: $avatarType, ')
          ..write('avatarValue: $avatarValue, ')
          ..write('bio: $bio, ')
          ..write('dailyGoalMinutes: $dailyGoalMinutes, ')
          ..write('dailyNewWordGoal: $dailyNewWordGoal, ')
          ..write('themeMode: $themeMode, ')
          ..write('defaultTtsVoice: $defaultTtsVoice, ')
          ..write('defaultPlaybackRate: $defaultPlaybackRate, ')
          ..write('slowModeRate: $slowModeRate, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    syncId,
    nickname,
    avatarType,
    avatarValue,
    bio,
    dailyGoalMinutes,
    dailyNewWordGoal,
    themeMode,
    defaultTtsVoice,
    defaultPlaybackRate,
    slowModeRate,
    updatedAt,
    deletedAt,
    deviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfile &&
          other.syncId == this.syncId &&
          other.nickname == this.nickname &&
          other.avatarType == this.avatarType &&
          other.avatarValue == this.avatarValue &&
          other.bio == this.bio &&
          other.dailyGoalMinutes == this.dailyGoalMinutes &&
          other.dailyNewWordGoal == this.dailyNewWordGoal &&
          other.themeMode == this.themeMode &&
          other.defaultTtsVoice == this.defaultTtsVoice &&
          other.defaultPlaybackRate == this.defaultPlaybackRate &&
          other.slowModeRate == this.slowModeRate &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.deviceId == this.deviceId);
}

class UserProfilesCompanion extends UpdateCompanion<UserProfile> {
  final Value<String> syncId;
  final Value<String> nickname;
  final Value<String> avatarType;
  final Value<String> avatarValue;
  final Value<String> bio;
  final Value<int> dailyGoalMinutes;
  final Value<int> dailyNewWordGoal;
  final Value<String> themeMode;
  final Value<String> defaultTtsVoice;
  final Value<double> defaultPlaybackRate;
  final Value<double> slowModeRate;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> deviceId;
  final Value<int> rowid;
  const UserProfilesCompanion({
    this.syncId = const Value.absent(),
    this.nickname = const Value.absent(),
    this.avatarType = const Value.absent(),
    this.avatarValue = const Value.absent(),
    this.bio = const Value.absent(),
    this.dailyGoalMinutes = const Value.absent(),
    this.dailyNewWordGoal = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.defaultTtsVoice = const Value.absent(),
    this.defaultPlaybackRate = const Value.absent(),
    this.slowModeRate = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserProfilesCompanion.insert({
    required String syncId,
    this.nickname = const Value.absent(),
    this.avatarType = const Value.absent(),
    this.avatarValue = const Value.absent(),
    this.bio = const Value.absent(),
    this.dailyGoalMinutes = const Value.absent(),
    this.dailyNewWordGoal = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.defaultTtsVoice = const Value.absent(),
    this.defaultPlaybackRate = const Value.absent(),
    this.slowModeRate = const Value.absent(),
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : syncId = Value(syncId),
       updatedAt = Value(updatedAt);
  static Insertable<UserProfile> custom({
    Expression<String>? syncId,
    Expression<String>? nickname,
    Expression<String>? avatarType,
    Expression<String>? avatarValue,
    Expression<String>? bio,
    Expression<int>? dailyGoalMinutes,
    Expression<int>? dailyNewWordGoal,
    Expression<String>? themeMode,
    Expression<String>? defaultTtsVoice,
    Expression<double>? defaultPlaybackRate,
    Expression<double>? slowModeRate,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? deviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (syncId != null) 'sync_id': syncId,
      if (nickname != null) 'nickname': nickname,
      if (avatarType != null) 'avatar_type': avatarType,
      if (avatarValue != null) 'avatar_value': avatarValue,
      if (bio != null) 'bio': bio,
      if (dailyGoalMinutes != null) 'daily_goal_minutes': dailyGoalMinutes,
      if (dailyNewWordGoal != null) 'daily_new_word_goal': dailyNewWordGoal,
      if (themeMode != null) 'theme_mode': themeMode,
      if (defaultTtsVoice != null) 'default_tts_voice': defaultTtsVoice,
      if (defaultPlaybackRate != null)
        'default_playback_rate': defaultPlaybackRate,
      if (slowModeRate != null) 'slow_mode_rate': slowModeRate,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (deviceId != null) 'device_id': deviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserProfilesCompanion copyWith({
    Value<String>? syncId,
    Value<String>? nickname,
    Value<String>? avatarType,
    Value<String>? avatarValue,
    Value<String>? bio,
    Value<int>? dailyGoalMinutes,
    Value<int>? dailyNewWordGoal,
    Value<String>? themeMode,
    Value<String>? defaultTtsVoice,
    Value<double>? defaultPlaybackRate,
    Value<double>? slowModeRate,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? deviceId,
    Value<int>? rowid,
  }) {
    return UserProfilesCompanion(
      syncId: syncId ?? this.syncId,
      nickname: nickname ?? this.nickname,
      avatarType: avatarType ?? this.avatarType,
      avatarValue: avatarValue ?? this.avatarValue,
      bio: bio ?? this.bio,
      dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
      dailyNewWordGoal: dailyNewWordGoal ?? this.dailyNewWordGoal,
      themeMode: themeMode ?? this.themeMode,
      defaultTtsVoice: defaultTtsVoice ?? this.defaultTtsVoice,
      defaultPlaybackRate: defaultPlaybackRate ?? this.defaultPlaybackRate,
      slowModeRate: slowModeRate ?? this.slowModeRate,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      deviceId: deviceId ?? this.deviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
    if (nickname.present) {
      map['nickname'] = Variable<String>(nickname.value);
    }
    if (avatarType.present) {
      map['avatar_type'] = Variable<String>(avatarType.value);
    }
    if (avatarValue.present) {
      map['avatar_value'] = Variable<String>(avatarValue.value);
    }
    if (bio.present) {
      map['bio'] = Variable<String>(bio.value);
    }
    if (dailyGoalMinutes.present) {
      map['daily_goal_minutes'] = Variable<int>(dailyGoalMinutes.value);
    }
    if (dailyNewWordGoal.present) {
      map['daily_new_word_goal'] = Variable<int>(dailyNewWordGoal.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (defaultTtsVoice.present) {
      map['default_tts_voice'] = Variable<String>(defaultTtsVoice.value);
    }
    if (defaultPlaybackRate.present) {
      map['default_playback_rate'] = Variable<double>(
        defaultPlaybackRate.value,
      );
    }
    if (slowModeRate.present) {
      map['slow_mode_rate'] = Variable<double>(slowModeRate.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProfilesCompanion(')
          ..write('syncId: $syncId, ')
          ..write('nickname: $nickname, ')
          ..write('avatarType: $avatarType, ')
          ..write('avatarValue: $avatarValue, ')
          ..write('bio: $bio, ')
          ..write('dailyGoalMinutes: $dailyGoalMinutes, ')
          ..write('dailyNewWordGoal: $dailyNewWordGoal, ')
          ..write('themeMode: $themeMode, ')
          ..write('defaultTtsVoice: $defaultTtsVoice, ')
          ..write('defaultPlaybackRate: $defaultPlaybackRate, ')
          ..write('slowModeRate: $slowModeRate, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SentencesTable extends Sentences
    with TableInfo<$SentencesTable, Sentence> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SentencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
    'sync_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    syncId,
    sourceText,
    targetText,
    sourceLang,
    targetLang,
    sourceType,
    engine,
    grammarNotes,
    isFavorite,
    createdAt,
    updatedAt,
    deletedAt,
    deviceId,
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
    if (data.containsKey('sync_id')) {
      context.handle(
        _syncIdMeta,
        syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta),
      );
    } else if (isInserting) {
      context.missing(_syncIdMeta);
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
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {syncId};
  @override
  Sentence map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Sentence(
      syncId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_id'],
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
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
    );
  }

  @override
  $SentencesTable createAlias(String alias) {
    return $SentencesTable(attachedDatabase, alias);
  }
}

class Sentence extends DataClass implements Insertable<Sentence> {
  final String syncId;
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
  final bool isFavorite;

  /// UTC 毫秒时间戳
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String deviceId;
  const Sentence({
    required this.syncId,
    required this.sourceText,
    required this.targetText,
    required this.sourceLang,
    required this.targetLang,
    required this.sourceType,
    required this.engine,
    this.grammarNotes,
    required this.isFavorite,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.deviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sync_id'] = Variable<String>(syncId);
    map['source_text'] = Variable<String>(sourceText);
    map['target_text'] = Variable<String>(targetText);
    map['source_lang'] = Variable<String>(sourceLang);
    map['target_lang'] = Variable<String>(targetLang);
    map['source_type'] = Variable<String>(sourceType);
    map['engine'] = Variable<String>(engine);
    if (!nullToAbsent || grammarNotes != null) {
      map['grammar_notes'] = Variable<String>(grammarNotes);
    }
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['device_id'] = Variable<String>(deviceId);
    return map;
  }

  SentencesCompanion toCompanion(bool nullToAbsent) {
    return SentencesCompanion(
      syncId: Value(syncId),
      sourceText: Value(sourceText),
      targetText: Value(targetText),
      sourceLang: Value(sourceLang),
      targetLang: Value(targetLang),
      sourceType: Value(sourceType),
      engine: Value(engine),
      grammarNotes: grammarNotes == null && nullToAbsent
          ? const Value.absent()
          : Value(grammarNotes),
      isFavorite: Value(isFavorite),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      deviceId: Value(deviceId),
    );
  }

  factory Sentence.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Sentence(
      syncId: serializer.fromJson<String>(json['syncId']),
      sourceText: serializer.fromJson<String>(json['sourceText']),
      targetText: serializer.fromJson<String>(json['targetText']),
      sourceLang: serializer.fromJson<String>(json['sourceLang']),
      targetLang: serializer.fromJson<String>(json['targetLang']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      engine: serializer.fromJson<String>(json['engine']),
      grammarNotes: serializer.fromJson<String?>(json['grammarNotes']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'syncId': serializer.toJson<String>(syncId),
      'sourceText': serializer.toJson<String>(sourceText),
      'targetText': serializer.toJson<String>(targetText),
      'sourceLang': serializer.toJson<String>(sourceLang),
      'targetLang': serializer.toJson<String>(targetLang),
      'sourceType': serializer.toJson<String>(sourceType),
      'engine': serializer.toJson<String>(engine),
      'grammarNotes': serializer.toJson<String?>(grammarNotes),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'deviceId': serializer.toJson<String>(deviceId),
    };
  }

  Sentence copyWith({
    String? syncId,
    String? sourceText,
    String? targetText,
    String? sourceLang,
    String? targetLang,
    String? sourceType,
    String? engine,
    Value<String?> grammarNotes = const Value.absent(),
    bool? isFavorite,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? deviceId,
  }) => Sentence(
    syncId: syncId ?? this.syncId,
    sourceText: sourceText ?? this.sourceText,
    targetText: targetText ?? this.targetText,
    sourceLang: sourceLang ?? this.sourceLang,
    targetLang: targetLang ?? this.targetLang,
    sourceType: sourceType ?? this.sourceType,
    engine: engine ?? this.engine,
    grammarNotes: grammarNotes.present ? grammarNotes.value : this.grammarNotes,
    isFavorite: isFavorite ?? this.isFavorite,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    deviceId: deviceId ?? this.deviceId,
  );
  Sentence copyWithCompanion(SentencesCompanion data) {
    return Sentence(
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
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
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Sentence(')
          ..write('syncId: $syncId, ')
          ..write('sourceText: $sourceText, ')
          ..write('targetText: $targetText, ')
          ..write('sourceLang: $sourceLang, ')
          ..write('targetLang: $targetLang, ')
          ..write('sourceType: $sourceType, ')
          ..write('engine: $engine, ')
          ..write('grammarNotes: $grammarNotes, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    syncId,
    sourceText,
    targetText,
    sourceLang,
    targetLang,
    sourceType,
    engine,
    grammarNotes,
    isFavorite,
    createdAt,
    updatedAt,
    deletedAt,
    deviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sentence &&
          other.syncId == this.syncId &&
          other.sourceText == this.sourceText &&
          other.targetText == this.targetText &&
          other.sourceLang == this.sourceLang &&
          other.targetLang == this.targetLang &&
          other.sourceType == this.sourceType &&
          other.engine == this.engine &&
          other.grammarNotes == this.grammarNotes &&
          other.isFavorite == this.isFavorite &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.deviceId == this.deviceId);
}

class SentencesCompanion extends UpdateCompanion<Sentence> {
  final Value<String> syncId;
  final Value<String> sourceText;
  final Value<String> targetText;
  final Value<String> sourceLang;
  final Value<String> targetLang;
  final Value<String> sourceType;
  final Value<String> engine;
  final Value<String?> grammarNotes;
  final Value<bool> isFavorite;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> deviceId;
  final Value<int> rowid;
  const SentencesCompanion({
    this.syncId = const Value.absent(),
    this.sourceText = const Value.absent(),
    this.targetText = const Value.absent(),
    this.sourceLang = const Value.absent(),
    this.targetLang = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.engine = const Value.absent(),
    this.grammarNotes = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SentencesCompanion.insert({
    required String syncId,
    required String sourceText,
    required String targetText,
    this.sourceLang = const Value.absent(),
    this.targetLang = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.engine = const Value.absent(),
    this.grammarNotes = const Value.absent(),
    this.isFavorite = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : syncId = Value(syncId),
       sourceText = Value(sourceText),
       targetText = Value(targetText),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Sentence> custom({
    Expression<String>? syncId,
    Expression<String>? sourceText,
    Expression<String>? targetText,
    Expression<String>? sourceLang,
    Expression<String>? targetLang,
    Expression<String>? sourceType,
    Expression<String>? engine,
    Expression<String>? grammarNotes,
    Expression<bool>? isFavorite,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? deviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (syncId != null) 'sync_id': syncId,
      if (sourceText != null) 'source_text': sourceText,
      if (targetText != null) 'target_text': targetText,
      if (sourceLang != null) 'source_lang': sourceLang,
      if (targetLang != null) 'target_lang': targetLang,
      if (sourceType != null) 'source_type': sourceType,
      if (engine != null) 'engine': engine,
      if (grammarNotes != null) 'grammar_notes': grammarNotes,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (deviceId != null) 'device_id': deviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SentencesCompanion copyWith({
    Value<String>? syncId,
    Value<String>? sourceText,
    Value<String>? targetText,
    Value<String>? sourceLang,
    Value<String>? targetLang,
    Value<String>? sourceType,
    Value<String>? engine,
    Value<String?>? grammarNotes,
    Value<bool>? isFavorite,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? deviceId,
    Value<int>? rowid,
  }) {
    return SentencesCompanion(
      syncId: syncId ?? this.syncId,
      sourceText: sourceText ?? this.sourceText,
      targetText: targetText ?? this.targetText,
      sourceLang: sourceLang ?? this.sourceLang,
      targetLang: targetLang ?? this.targetLang,
      sourceType: sourceType ?? this.sourceType,
      engine: engine ?? this.engine,
      grammarNotes: grammarNotes ?? this.grammarNotes,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      deviceId: deviceId ?? this.deviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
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
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SentencesCompanion(')
          ..write('syncId: $syncId, ')
          ..write('sourceText: $sourceText, ')
          ..write('targetText: $targetText, ')
          ..write('sourceLang: $sourceLang, ')
          ..write('targetLang: $targetLang, ')
          ..write('sourceType: $sourceType, ')
          ..write('engine: $engine, ')
          ..write('grammarNotes: $grammarNotes, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('rowid: $rowid')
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
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
    'sync_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordKeyMeta = const VerificationMeta(
    'wordKey',
  );
  @override
  late final GeneratedColumn<String> wordKey = GeneratedColumn<String>(
    'word_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _firstLearnedAtMeta = const VerificationMeta(
    'firstLearnedAt',
  );
  @override
  late final GeneratedColumn<int> firstLearnedAt = GeneratedColumn<int>(
    'first_learned_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastReviewedAtMeta = const VerificationMeta(
    'lastReviewedAt',
  );
  @override
  late final GeneratedColumn<int> lastReviewedAt = GeneratedColumn<int>(
    'last_reviewed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextReviewAtMeta = const VerificationMeta(
    'nextReviewAt',
  );
  @override
  late final GeneratedColumn<int> nextReviewAt = GeneratedColumn<int>(
    'next_review_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fsrsStateMeta = const VerificationMeta(
    'fsrsState',
  );
  @override
  late final GeneratedColumn<int> fsrsState = GeneratedColumn<int>(
    'fsrs_state',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _fsrsStabilityMeta = const VerificationMeta(
    'fsrsStability',
  );
  @override
  late final GeneratedColumn<double> fsrsStability = GeneratedColumn<double>(
    'fsrs_stability',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _fsrsDifficultyMeta = const VerificationMeta(
    'fsrsDifficulty',
  );
  @override
  late final GeneratedColumn<double> fsrsDifficulty = GeneratedColumn<double>(
    'fsrs_difficulty',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _fsrsElapsedDaysMeta = const VerificationMeta(
    'fsrsElapsedDays',
  );
  @override
  late final GeneratedColumn<int> fsrsElapsedDays = GeneratedColumn<int>(
    'fsrs_elapsed_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _fsrsScheduledDaysMeta = const VerificationMeta(
    'fsrsScheduledDays',
  );
  @override
  late final GeneratedColumn<int> fsrsScheduledDays = GeneratedColumn<int>(
    'fsrs_scheduled_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _fsrsLapsesMeta = const VerificationMeta(
    'fsrsLapses',
  );
  @override
  late final GeneratedColumn<int> fsrsLapses = GeneratedColumn<int>(
    'fsrs_lapses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    syncId,
    wordKey,
    status,
    familiarity,
    reviewCount,
    wrongCount,
    isFavorite,
    personalNote,
    firstLearnedAt,
    lastReviewedAt,
    nextReviewAt,
    fsrsState,
    fsrsStability,
    fsrsDifficulty,
    fsrsElapsedDays,
    fsrsScheduledDays,
    fsrsLapses,
    updatedAt,
    deletedAt,
    deviceId,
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
    if (data.containsKey('sync_id')) {
      context.handle(
        _syncIdMeta,
        syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta),
      );
    } else if (isInserting) {
      context.missing(_syncIdMeta);
    }
    if (data.containsKey('word_key')) {
      context.handle(
        _wordKeyMeta,
        wordKey.isAcceptableOrUnknown(data['word_key']!, _wordKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_wordKeyMeta);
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
    if (data.containsKey('first_learned_at')) {
      context.handle(
        _firstLearnedAtMeta,
        firstLearnedAt.isAcceptableOrUnknown(
          data['first_learned_at']!,
          _firstLearnedAtMeta,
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
    if (data.containsKey('fsrs_state')) {
      context.handle(
        _fsrsStateMeta,
        fsrsState.isAcceptableOrUnknown(data['fsrs_state']!, _fsrsStateMeta),
      );
    }
    if (data.containsKey('fsrs_stability')) {
      context.handle(
        _fsrsStabilityMeta,
        fsrsStability.isAcceptableOrUnknown(
          data['fsrs_stability']!,
          _fsrsStabilityMeta,
        ),
      );
    }
    if (data.containsKey('fsrs_difficulty')) {
      context.handle(
        _fsrsDifficultyMeta,
        fsrsDifficulty.isAcceptableOrUnknown(
          data['fsrs_difficulty']!,
          _fsrsDifficultyMeta,
        ),
      );
    }
    if (data.containsKey('fsrs_elapsed_days')) {
      context.handle(
        _fsrsElapsedDaysMeta,
        fsrsElapsedDays.isAcceptableOrUnknown(
          data['fsrs_elapsed_days']!,
          _fsrsElapsedDaysMeta,
        ),
      );
    }
    if (data.containsKey('fsrs_scheduled_days')) {
      context.handle(
        _fsrsScheduledDaysMeta,
        fsrsScheduledDays.isAcceptableOrUnknown(
          data['fsrs_scheduled_days']!,
          _fsrsScheduledDaysMeta,
        ),
      );
    }
    if (data.containsKey('fsrs_lapses')) {
      context.handle(
        _fsrsLapsesMeta,
        fsrsLapses.isAcceptableOrUnknown(data['fsrs_lapses']!, _fsrsLapsesMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {syncId};
  @override
  UserWordProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserWordProgressData(
      syncId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_id'],
      )!,
      wordKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_key'],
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
      firstLearnedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_learned_at'],
      ),
      lastReviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_reviewed_at'],
      ),
      nextReviewAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}next_review_at'],
      ),
      fsrsState: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fsrs_state'],
      )!,
      fsrsStability: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fsrs_stability'],
      )!,
      fsrsDifficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fsrs_difficulty'],
      )!,
      fsrsElapsedDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fsrs_elapsed_days'],
      )!,
      fsrsScheduledDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fsrs_scheduled_days'],
      )!,
      fsrsLapses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fsrs_lapses'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
    );
  }

  @override
  $UserWordProgressTable createAlias(String alias) {
    return $UserWordProgressTable(attachedDatabase, alias);
  }
}

class UserWordProgressData extends DataClass
    implements Insertable<UserWordProgressData> {
  /// 确定性同步主键（wordKey 小写，如 'resilient'）
  final String syncId;
  final String wordKey;

  /// 'new' | 'learning' | 'mastered'
  final String status;

  /// 0 - 5
  final int familiarity;
  final int reviewCount;
  final int wrongCount;
  final bool isFavorite;
  final String personalNote;

  /// UTC 毫秒时间戳
  final int? firstLearnedAt;
  final int? lastReviewedAt;
  final int? nextReviewAt;

  /// FSRS-4.5 间隔重复状态（0=new, 1=learning, 2=review, 3=relearning）
  final int fsrsState;
  final double fsrsStability;
  final double fsrsDifficulty;
  final int fsrsElapsedDays;
  final int fsrsScheduledDays;
  final int fsrsLapses;
  final int updatedAt;
  final int? deletedAt;
  final String deviceId;
  const UserWordProgressData({
    required this.syncId,
    required this.wordKey,
    required this.status,
    required this.familiarity,
    required this.reviewCount,
    required this.wrongCount,
    required this.isFavorite,
    required this.personalNote,
    this.firstLearnedAt,
    this.lastReviewedAt,
    this.nextReviewAt,
    required this.fsrsState,
    required this.fsrsStability,
    required this.fsrsDifficulty,
    required this.fsrsElapsedDays,
    required this.fsrsScheduledDays,
    required this.fsrsLapses,
    required this.updatedAt,
    this.deletedAt,
    required this.deviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sync_id'] = Variable<String>(syncId);
    map['word_key'] = Variable<String>(wordKey);
    map['status'] = Variable<String>(status);
    map['familiarity'] = Variable<int>(familiarity);
    map['review_count'] = Variable<int>(reviewCount);
    map['wrong_count'] = Variable<int>(wrongCount);
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['personal_note'] = Variable<String>(personalNote);
    if (!nullToAbsent || firstLearnedAt != null) {
      map['first_learned_at'] = Variable<int>(firstLearnedAt);
    }
    if (!nullToAbsent || lastReviewedAt != null) {
      map['last_reviewed_at'] = Variable<int>(lastReviewedAt);
    }
    if (!nullToAbsent || nextReviewAt != null) {
      map['next_review_at'] = Variable<int>(nextReviewAt);
    }
    map['fsrs_state'] = Variable<int>(fsrsState);
    map['fsrs_stability'] = Variable<double>(fsrsStability);
    map['fsrs_difficulty'] = Variable<double>(fsrsDifficulty);
    map['fsrs_elapsed_days'] = Variable<int>(fsrsElapsedDays);
    map['fsrs_scheduled_days'] = Variable<int>(fsrsScheduledDays);
    map['fsrs_lapses'] = Variable<int>(fsrsLapses);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['device_id'] = Variable<String>(deviceId);
    return map;
  }

  UserWordProgressCompanion toCompanion(bool nullToAbsent) {
    return UserWordProgressCompanion(
      syncId: Value(syncId),
      wordKey: Value(wordKey),
      status: Value(status),
      familiarity: Value(familiarity),
      reviewCount: Value(reviewCount),
      wrongCount: Value(wrongCount),
      isFavorite: Value(isFavorite),
      personalNote: Value(personalNote),
      firstLearnedAt: firstLearnedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(firstLearnedAt),
      lastReviewedAt: lastReviewedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewedAt),
      nextReviewAt: nextReviewAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextReviewAt),
      fsrsState: Value(fsrsState),
      fsrsStability: Value(fsrsStability),
      fsrsDifficulty: Value(fsrsDifficulty),
      fsrsElapsedDays: Value(fsrsElapsedDays),
      fsrsScheduledDays: Value(fsrsScheduledDays),
      fsrsLapses: Value(fsrsLapses),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      deviceId: Value(deviceId),
    );
  }

  factory UserWordProgressData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserWordProgressData(
      syncId: serializer.fromJson<String>(json['syncId']),
      wordKey: serializer.fromJson<String>(json['wordKey']),
      status: serializer.fromJson<String>(json['status']),
      familiarity: serializer.fromJson<int>(json['familiarity']),
      reviewCount: serializer.fromJson<int>(json['reviewCount']),
      wrongCount: serializer.fromJson<int>(json['wrongCount']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      personalNote: serializer.fromJson<String>(json['personalNote']),
      firstLearnedAt: serializer.fromJson<int?>(json['firstLearnedAt']),
      lastReviewedAt: serializer.fromJson<int?>(json['lastReviewedAt']),
      nextReviewAt: serializer.fromJson<int?>(json['nextReviewAt']),
      fsrsState: serializer.fromJson<int>(json['fsrsState']),
      fsrsStability: serializer.fromJson<double>(json['fsrsStability']),
      fsrsDifficulty: serializer.fromJson<double>(json['fsrsDifficulty']),
      fsrsElapsedDays: serializer.fromJson<int>(json['fsrsElapsedDays']),
      fsrsScheduledDays: serializer.fromJson<int>(json['fsrsScheduledDays']),
      fsrsLapses: serializer.fromJson<int>(json['fsrsLapses']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'syncId': serializer.toJson<String>(syncId),
      'wordKey': serializer.toJson<String>(wordKey),
      'status': serializer.toJson<String>(status),
      'familiarity': serializer.toJson<int>(familiarity),
      'reviewCount': serializer.toJson<int>(reviewCount),
      'wrongCount': serializer.toJson<int>(wrongCount),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'personalNote': serializer.toJson<String>(personalNote),
      'firstLearnedAt': serializer.toJson<int?>(firstLearnedAt),
      'lastReviewedAt': serializer.toJson<int?>(lastReviewedAt),
      'nextReviewAt': serializer.toJson<int?>(nextReviewAt),
      'fsrsState': serializer.toJson<int>(fsrsState),
      'fsrsStability': serializer.toJson<double>(fsrsStability),
      'fsrsDifficulty': serializer.toJson<double>(fsrsDifficulty),
      'fsrsElapsedDays': serializer.toJson<int>(fsrsElapsedDays),
      'fsrsScheduledDays': serializer.toJson<int>(fsrsScheduledDays),
      'fsrsLapses': serializer.toJson<int>(fsrsLapses),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'deviceId': serializer.toJson<String>(deviceId),
    };
  }

  UserWordProgressData copyWith({
    String? syncId,
    String? wordKey,
    String? status,
    int? familiarity,
    int? reviewCount,
    int? wrongCount,
    bool? isFavorite,
    String? personalNote,
    Value<int?> firstLearnedAt = const Value.absent(),
    Value<int?> lastReviewedAt = const Value.absent(),
    Value<int?> nextReviewAt = const Value.absent(),
    int? fsrsState,
    double? fsrsStability,
    double? fsrsDifficulty,
    int? fsrsElapsedDays,
    int? fsrsScheduledDays,
    int? fsrsLapses,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? deviceId,
  }) => UserWordProgressData(
    syncId: syncId ?? this.syncId,
    wordKey: wordKey ?? this.wordKey,
    status: status ?? this.status,
    familiarity: familiarity ?? this.familiarity,
    reviewCount: reviewCount ?? this.reviewCount,
    wrongCount: wrongCount ?? this.wrongCount,
    isFavorite: isFavorite ?? this.isFavorite,
    personalNote: personalNote ?? this.personalNote,
    firstLearnedAt: firstLearnedAt.present
        ? firstLearnedAt.value
        : this.firstLearnedAt,
    lastReviewedAt: lastReviewedAt.present
        ? lastReviewedAt.value
        : this.lastReviewedAt,
    nextReviewAt: nextReviewAt.present ? nextReviewAt.value : this.nextReviewAt,
    fsrsState: fsrsState ?? this.fsrsState,
    fsrsStability: fsrsStability ?? this.fsrsStability,
    fsrsDifficulty: fsrsDifficulty ?? this.fsrsDifficulty,
    fsrsElapsedDays: fsrsElapsedDays ?? this.fsrsElapsedDays,
    fsrsScheduledDays: fsrsScheduledDays ?? this.fsrsScheduledDays,
    fsrsLapses: fsrsLapses ?? this.fsrsLapses,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    deviceId: deviceId ?? this.deviceId,
  );
  UserWordProgressData copyWithCompanion(UserWordProgressCompanion data) {
    return UserWordProgressData(
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
      wordKey: data.wordKey.present ? data.wordKey.value : this.wordKey,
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
      firstLearnedAt: data.firstLearnedAt.present
          ? data.firstLearnedAt.value
          : this.firstLearnedAt,
      lastReviewedAt: data.lastReviewedAt.present
          ? data.lastReviewedAt.value
          : this.lastReviewedAt,
      nextReviewAt: data.nextReviewAt.present
          ? data.nextReviewAt.value
          : this.nextReviewAt,
      fsrsState: data.fsrsState.present ? data.fsrsState.value : this.fsrsState,
      fsrsStability: data.fsrsStability.present
          ? data.fsrsStability.value
          : this.fsrsStability,
      fsrsDifficulty: data.fsrsDifficulty.present
          ? data.fsrsDifficulty.value
          : this.fsrsDifficulty,
      fsrsElapsedDays: data.fsrsElapsedDays.present
          ? data.fsrsElapsedDays.value
          : this.fsrsElapsedDays,
      fsrsScheduledDays: data.fsrsScheduledDays.present
          ? data.fsrsScheduledDays.value
          : this.fsrsScheduledDays,
      fsrsLapses: data.fsrsLapses.present
          ? data.fsrsLapses.value
          : this.fsrsLapses,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserWordProgressData(')
          ..write('syncId: $syncId, ')
          ..write('wordKey: $wordKey, ')
          ..write('status: $status, ')
          ..write('familiarity: $familiarity, ')
          ..write('reviewCount: $reviewCount, ')
          ..write('wrongCount: $wrongCount, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('personalNote: $personalNote, ')
          ..write('firstLearnedAt: $firstLearnedAt, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('nextReviewAt: $nextReviewAt, ')
          ..write('fsrsState: $fsrsState, ')
          ..write('fsrsStability: $fsrsStability, ')
          ..write('fsrsDifficulty: $fsrsDifficulty, ')
          ..write('fsrsElapsedDays: $fsrsElapsedDays, ')
          ..write('fsrsScheduledDays: $fsrsScheduledDays, ')
          ..write('fsrsLapses: $fsrsLapses, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    syncId,
    wordKey,
    status,
    familiarity,
    reviewCount,
    wrongCount,
    isFavorite,
    personalNote,
    firstLearnedAt,
    lastReviewedAt,
    nextReviewAt,
    fsrsState,
    fsrsStability,
    fsrsDifficulty,
    fsrsElapsedDays,
    fsrsScheduledDays,
    fsrsLapses,
    updatedAt,
    deletedAt,
    deviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserWordProgressData &&
          other.syncId == this.syncId &&
          other.wordKey == this.wordKey &&
          other.status == this.status &&
          other.familiarity == this.familiarity &&
          other.reviewCount == this.reviewCount &&
          other.wrongCount == this.wrongCount &&
          other.isFavorite == this.isFavorite &&
          other.personalNote == this.personalNote &&
          other.firstLearnedAt == this.firstLearnedAt &&
          other.lastReviewedAt == this.lastReviewedAt &&
          other.nextReviewAt == this.nextReviewAt &&
          other.fsrsState == this.fsrsState &&
          other.fsrsStability == this.fsrsStability &&
          other.fsrsDifficulty == this.fsrsDifficulty &&
          other.fsrsElapsedDays == this.fsrsElapsedDays &&
          other.fsrsScheduledDays == this.fsrsScheduledDays &&
          other.fsrsLapses == this.fsrsLapses &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.deviceId == this.deviceId);
}

class UserWordProgressCompanion extends UpdateCompanion<UserWordProgressData> {
  final Value<String> syncId;
  final Value<String> wordKey;
  final Value<String> status;
  final Value<int> familiarity;
  final Value<int> reviewCount;
  final Value<int> wrongCount;
  final Value<bool> isFavorite;
  final Value<String> personalNote;
  final Value<int?> firstLearnedAt;
  final Value<int?> lastReviewedAt;
  final Value<int?> nextReviewAt;
  final Value<int> fsrsState;
  final Value<double> fsrsStability;
  final Value<double> fsrsDifficulty;
  final Value<int> fsrsElapsedDays;
  final Value<int> fsrsScheduledDays;
  final Value<int> fsrsLapses;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> deviceId;
  final Value<int> rowid;
  const UserWordProgressCompanion({
    this.syncId = const Value.absent(),
    this.wordKey = const Value.absent(),
    this.status = const Value.absent(),
    this.familiarity = const Value.absent(),
    this.reviewCount = const Value.absent(),
    this.wrongCount = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.personalNote = const Value.absent(),
    this.firstLearnedAt = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.nextReviewAt = const Value.absent(),
    this.fsrsState = const Value.absent(),
    this.fsrsStability = const Value.absent(),
    this.fsrsDifficulty = const Value.absent(),
    this.fsrsElapsedDays = const Value.absent(),
    this.fsrsScheduledDays = const Value.absent(),
    this.fsrsLapses = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserWordProgressCompanion.insert({
    required String syncId,
    required String wordKey,
    this.status = const Value.absent(),
    this.familiarity = const Value.absent(),
    this.reviewCount = const Value.absent(),
    this.wrongCount = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.personalNote = const Value.absent(),
    this.firstLearnedAt = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.nextReviewAt = const Value.absent(),
    this.fsrsState = const Value.absent(),
    this.fsrsStability = const Value.absent(),
    this.fsrsDifficulty = const Value.absent(),
    this.fsrsElapsedDays = const Value.absent(),
    this.fsrsScheduledDays = const Value.absent(),
    this.fsrsLapses = const Value.absent(),
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : syncId = Value(syncId),
       wordKey = Value(wordKey),
       updatedAt = Value(updatedAt);
  static Insertable<UserWordProgressData> custom({
    Expression<String>? syncId,
    Expression<String>? wordKey,
    Expression<String>? status,
    Expression<int>? familiarity,
    Expression<int>? reviewCount,
    Expression<int>? wrongCount,
    Expression<bool>? isFavorite,
    Expression<String>? personalNote,
    Expression<int>? firstLearnedAt,
    Expression<int>? lastReviewedAt,
    Expression<int>? nextReviewAt,
    Expression<int>? fsrsState,
    Expression<double>? fsrsStability,
    Expression<double>? fsrsDifficulty,
    Expression<int>? fsrsElapsedDays,
    Expression<int>? fsrsScheduledDays,
    Expression<int>? fsrsLapses,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? deviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (syncId != null) 'sync_id': syncId,
      if (wordKey != null) 'word_key': wordKey,
      if (status != null) 'status': status,
      if (familiarity != null) 'familiarity': familiarity,
      if (reviewCount != null) 'review_count': reviewCount,
      if (wrongCount != null) 'wrong_count': wrongCount,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (personalNote != null) 'personal_note': personalNote,
      if (firstLearnedAt != null) 'first_learned_at': firstLearnedAt,
      if (lastReviewedAt != null) 'last_reviewed_at': lastReviewedAt,
      if (nextReviewAt != null) 'next_review_at': nextReviewAt,
      if (fsrsState != null) 'fsrs_state': fsrsState,
      if (fsrsStability != null) 'fsrs_stability': fsrsStability,
      if (fsrsDifficulty != null) 'fsrs_difficulty': fsrsDifficulty,
      if (fsrsElapsedDays != null) 'fsrs_elapsed_days': fsrsElapsedDays,
      if (fsrsScheduledDays != null) 'fsrs_scheduled_days': fsrsScheduledDays,
      if (fsrsLapses != null) 'fsrs_lapses': fsrsLapses,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (deviceId != null) 'device_id': deviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserWordProgressCompanion copyWith({
    Value<String>? syncId,
    Value<String>? wordKey,
    Value<String>? status,
    Value<int>? familiarity,
    Value<int>? reviewCount,
    Value<int>? wrongCount,
    Value<bool>? isFavorite,
    Value<String>? personalNote,
    Value<int?>? firstLearnedAt,
    Value<int?>? lastReviewedAt,
    Value<int?>? nextReviewAt,
    Value<int>? fsrsState,
    Value<double>? fsrsStability,
    Value<double>? fsrsDifficulty,
    Value<int>? fsrsElapsedDays,
    Value<int>? fsrsScheduledDays,
    Value<int>? fsrsLapses,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? deviceId,
    Value<int>? rowid,
  }) {
    return UserWordProgressCompanion(
      syncId: syncId ?? this.syncId,
      wordKey: wordKey ?? this.wordKey,
      status: status ?? this.status,
      familiarity: familiarity ?? this.familiarity,
      reviewCount: reviewCount ?? this.reviewCount,
      wrongCount: wrongCount ?? this.wrongCount,
      isFavorite: isFavorite ?? this.isFavorite,
      personalNote: personalNote ?? this.personalNote,
      firstLearnedAt: firstLearnedAt ?? this.firstLearnedAt,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      nextReviewAt: nextReviewAt ?? this.nextReviewAt,
      fsrsState: fsrsState ?? this.fsrsState,
      fsrsStability: fsrsStability ?? this.fsrsStability,
      fsrsDifficulty: fsrsDifficulty ?? this.fsrsDifficulty,
      fsrsElapsedDays: fsrsElapsedDays ?? this.fsrsElapsedDays,
      fsrsScheduledDays: fsrsScheduledDays ?? this.fsrsScheduledDays,
      fsrsLapses: fsrsLapses ?? this.fsrsLapses,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      deviceId: deviceId ?? this.deviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
    if (wordKey.present) {
      map['word_key'] = Variable<String>(wordKey.value);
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
    if (firstLearnedAt.present) {
      map['first_learned_at'] = Variable<int>(firstLearnedAt.value);
    }
    if (lastReviewedAt.present) {
      map['last_reviewed_at'] = Variable<int>(lastReviewedAt.value);
    }
    if (nextReviewAt.present) {
      map['next_review_at'] = Variable<int>(nextReviewAt.value);
    }
    if (fsrsState.present) {
      map['fsrs_state'] = Variable<int>(fsrsState.value);
    }
    if (fsrsStability.present) {
      map['fsrs_stability'] = Variable<double>(fsrsStability.value);
    }
    if (fsrsDifficulty.present) {
      map['fsrs_difficulty'] = Variable<double>(fsrsDifficulty.value);
    }
    if (fsrsElapsedDays.present) {
      map['fsrs_elapsed_days'] = Variable<int>(fsrsElapsedDays.value);
    }
    if (fsrsScheduledDays.present) {
      map['fsrs_scheduled_days'] = Variable<int>(fsrsScheduledDays.value);
    }
    if (fsrsLapses.present) {
      map['fsrs_lapses'] = Variable<int>(fsrsLapses.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserWordProgressCompanion(')
          ..write('syncId: $syncId, ')
          ..write('wordKey: $wordKey, ')
          ..write('status: $status, ')
          ..write('familiarity: $familiarity, ')
          ..write('reviewCount: $reviewCount, ')
          ..write('wrongCount: $wrongCount, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('personalNote: $personalNote, ')
          ..write('firstLearnedAt: $firstLearnedAt, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('nextReviewAt: $nextReviewAt, ')
          ..write('fsrsState: $fsrsState, ')
          ..write('fsrsStability: $fsrsStability, ')
          ..write('fsrsDifficulty: $fsrsDifficulty, ')
          ..write('fsrsElapsedDays: $fsrsElapsedDays, ')
          ..write('fsrsScheduledDays: $fsrsScheduledDays, ')
          ..write('fsrsLapses: $fsrsLapses, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('rowid: $rowid')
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
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
    'sync_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    syncId,
    moduleType,
    targetId,
    action,
    durationSec,
    playbackRate,
    createdAt,
    updatedAt,
    deletedAt,
    deviceId,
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
    if (data.containsKey('sync_id')) {
      context.handle(
        _syncIdMeta,
        syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta),
      );
    } else if (isInserting) {
      context.missing(_syncIdMeta);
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
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {syncId};
  @override
  UserLearningLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserLearningLog(
      syncId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_id'],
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
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
    );
  }

  @override
  $UserLearningLogsTable createAlias(String alias) {
    return $UserLearningLogsTable(attachedDatabase, alias);
  }
}

class UserLearningLog extends DataClass implements Insertable<UserLearningLog> {
  final String syncId;

  /// 'phonetics' | 'pos' | 'grammar' | 'word' | 'translator' | 'blog' | 'speech' | 'listening'
  final String moduleType;
  final String targetId;

  /// 'view' | 'listen' | 'complete' | 'review' | 'translate' | 'checkin'
  final String action;
  final int durationSec;
  final double playbackRate;

  /// UTC 毫秒时间戳
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String deviceId;
  const UserLearningLog({
    required this.syncId,
    required this.moduleType,
    required this.targetId,
    required this.action,
    required this.durationSec,
    required this.playbackRate,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.deviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sync_id'] = Variable<String>(syncId);
    map['module_type'] = Variable<String>(moduleType);
    map['target_id'] = Variable<String>(targetId);
    map['action'] = Variable<String>(action);
    map['duration_sec'] = Variable<int>(durationSec);
    map['playback_rate'] = Variable<double>(playbackRate);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['device_id'] = Variable<String>(deviceId);
    return map;
  }

  UserLearningLogsCompanion toCompanion(bool nullToAbsent) {
    return UserLearningLogsCompanion(
      syncId: Value(syncId),
      moduleType: Value(moduleType),
      targetId: Value(targetId),
      action: Value(action),
      durationSec: Value(durationSec),
      playbackRate: Value(playbackRate),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      deviceId: Value(deviceId),
    );
  }

  factory UserLearningLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserLearningLog(
      syncId: serializer.fromJson<String>(json['syncId']),
      moduleType: serializer.fromJson<String>(json['moduleType']),
      targetId: serializer.fromJson<String>(json['targetId']),
      action: serializer.fromJson<String>(json['action']),
      durationSec: serializer.fromJson<int>(json['durationSec']),
      playbackRate: serializer.fromJson<double>(json['playbackRate']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'syncId': serializer.toJson<String>(syncId),
      'moduleType': serializer.toJson<String>(moduleType),
      'targetId': serializer.toJson<String>(targetId),
      'action': serializer.toJson<String>(action),
      'durationSec': serializer.toJson<int>(durationSec),
      'playbackRate': serializer.toJson<double>(playbackRate),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'deviceId': serializer.toJson<String>(deviceId),
    };
  }

  UserLearningLog copyWith({
    String? syncId,
    String? moduleType,
    String? targetId,
    String? action,
    int? durationSec,
    double? playbackRate,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? deviceId,
  }) => UserLearningLog(
    syncId: syncId ?? this.syncId,
    moduleType: moduleType ?? this.moduleType,
    targetId: targetId ?? this.targetId,
    action: action ?? this.action,
    durationSec: durationSec ?? this.durationSec,
    playbackRate: playbackRate ?? this.playbackRate,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    deviceId: deviceId ?? this.deviceId,
  );
  UserLearningLog copyWithCompanion(UserLearningLogsCompanion data) {
    return UserLearningLog(
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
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
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserLearningLog(')
          ..write('syncId: $syncId, ')
          ..write('moduleType: $moduleType, ')
          ..write('targetId: $targetId, ')
          ..write('action: $action, ')
          ..write('durationSec: $durationSec, ')
          ..write('playbackRate: $playbackRate, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    syncId,
    moduleType,
    targetId,
    action,
    durationSec,
    playbackRate,
    createdAt,
    updatedAt,
    deletedAt,
    deviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserLearningLog &&
          other.syncId == this.syncId &&
          other.moduleType == this.moduleType &&
          other.targetId == this.targetId &&
          other.action == this.action &&
          other.durationSec == this.durationSec &&
          other.playbackRate == this.playbackRate &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.deviceId == this.deviceId);
}

class UserLearningLogsCompanion extends UpdateCompanion<UserLearningLog> {
  final Value<String> syncId;
  final Value<String> moduleType;
  final Value<String> targetId;
  final Value<String> action;
  final Value<int> durationSec;
  final Value<double> playbackRate;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> deviceId;
  final Value<int> rowid;
  const UserLearningLogsCompanion({
    this.syncId = const Value.absent(),
    this.moduleType = const Value.absent(),
    this.targetId = const Value.absent(),
    this.action = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.playbackRate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserLearningLogsCompanion.insert({
    required String syncId,
    required String moduleType,
    required String targetId,
    required String action,
    this.durationSec = const Value.absent(),
    this.playbackRate = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : syncId = Value(syncId),
       moduleType = Value(moduleType),
       targetId = Value(targetId),
       action = Value(action),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<UserLearningLog> custom({
    Expression<String>? syncId,
    Expression<String>? moduleType,
    Expression<String>? targetId,
    Expression<String>? action,
    Expression<int>? durationSec,
    Expression<double>? playbackRate,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? deviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (syncId != null) 'sync_id': syncId,
      if (moduleType != null) 'module_type': moduleType,
      if (targetId != null) 'target_id': targetId,
      if (action != null) 'action': action,
      if (durationSec != null) 'duration_sec': durationSec,
      if (playbackRate != null) 'playback_rate': playbackRate,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (deviceId != null) 'device_id': deviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserLearningLogsCompanion copyWith({
    Value<String>? syncId,
    Value<String>? moduleType,
    Value<String>? targetId,
    Value<String>? action,
    Value<int>? durationSec,
    Value<double>? playbackRate,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? deviceId,
    Value<int>? rowid,
  }) {
    return UserLearningLogsCompanion(
      syncId: syncId ?? this.syncId,
      moduleType: moduleType ?? this.moduleType,
      targetId: targetId ?? this.targetId,
      action: action ?? this.action,
      durationSec: durationSec ?? this.durationSec,
      playbackRate: playbackRate ?? this.playbackRate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      deviceId: deviceId ?? this.deviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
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
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserLearningLogsCompanion(')
          ..write('syncId: $syncId, ')
          ..write('moduleType: $moduleType, ')
          ..write('targetId: $targetId, ')
          ..write('action: $action, ')
          ..write('durationSec: $durationSec, ')
          ..write('playbackRate: $playbackRate, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('rowid: $rowid')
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
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
    'sync_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    syncId,
    moduleType,
    targetId,
    lastPositionMs,
    lastPlaybackRate,
    scrollProgress,
    isCompleted,
    isBookmarked,
    updatedAt,
    deletedAt,
    deviceId,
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
    if (data.containsKey('sync_id')) {
      context.handle(
        _syncIdMeta,
        syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta),
      );
    } else if (isInserting) {
      context.missing(_syncIdMeta);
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
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {syncId};
  @override
  UserProgressState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProgressState(
      syncId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_id'],
      )!,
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
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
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
  final String syncId;
  final String moduleType;
  final String targetId;
  final int lastPositionMs;
  final double lastPlaybackRate;
  final double scrollProgress;
  final bool isCompleted;
  final bool isBookmarked;

  /// UTC 毫秒时间戳
  final int updatedAt;
  final int? deletedAt;
  final String deviceId;
  const UserProgressState({
    required this.syncId,
    required this.moduleType,
    required this.targetId,
    required this.lastPositionMs,
    required this.lastPlaybackRate,
    required this.scrollProgress,
    required this.isCompleted,
    required this.isBookmarked,
    required this.updatedAt,
    this.deletedAt,
    required this.deviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sync_id'] = Variable<String>(syncId);
    map['module_type'] = Variable<String>(moduleType);
    map['target_id'] = Variable<String>(targetId);
    map['last_position_ms'] = Variable<int>(lastPositionMs);
    map['last_playback_rate'] = Variable<double>(lastPlaybackRate);
    map['scroll_progress'] = Variable<double>(scrollProgress);
    map['is_completed'] = Variable<bool>(isCompleted);
    map['is_bookmarked'] = Variable<bool>(isBookmarked);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['device_id'] = Variable<String>(deviceId);
    return map;
  }

  UserProgressStatesCompanion toCompanion(bool nullToAbsent) {
    return UserProgressStatesCompanion(
      syncId: Value(syncId),
      moduleType: Value(moduleType),
      targetId: Value(targetId),
      lastPositionMs: Value(lastPositionMs),
      lastPlaybackRate: Value(lastPlaybackRate),
      scrollProgress: Value(scrollProgress),
      isCompleted: Value(isCompleted),
      isBookmarked: Value(isBookmarked),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      deviceId: Value(deviceId),
    );
  }

  factory UserProgressState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProgressState(
      syncId: serializer.fromJson<String>(json['syncId']),
      moduleType: serializer.fromJson<String>(json['moduleType']),
      targetId: serializer.fromJson<String>(json['targetId']),
      lastPositionMs: serializer.fromJson<int>(json['lastPositionMs']),
      lastPlaybackRate: serializer.fromJson<double>(json['lastPlaybackRate']),
      scrollProgress: serializer.fromJson<double>(json['scrollProgress']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      isBookmarked: serializer.fromJson<bool>(json['isBookmarked']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'syncId': serializer.toJson<String>(syncId),
      'moduleType': serializer.toJson<String>(moduleType),
      'targetId': serializer.toJson<String>(targetId),
      'lastPositionMs': serializer.toJson<int>(lastPositionMs),
      'lastPlaybackRate': serializer.toJson<double>(lastPlaybackRate),
      'scrollProgress': serializer.toJson<double>(scrollProgress),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'isBookmarked': serializer.toJson<bool>(isBookmarked),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'deviceId': serializer.toJson<String>(deviceId),
    };
  }

  UserProgressState copyWith({
    String? syncId,
    String? moduleType,
    String? targetId,
    int? lastPositionMs,
    double? lastPlaybackRate,
    double? scrollProgress,
    bool? isCompleted,
    bool? isBookmarked,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? deviceId,
  }) => UserProgressState(
    syncId: syncId ?? this.syncId,
    moduleType: moduleType ?? this.moduleType,
    targetId: targetId ?? this.targetId,
    lastPositionMs: lastPositionMs ?? this.lastPositionMs,
    lastPlaybackRate: lastPlaybackRate ?? this.lastPlaybackRate,
    scrollProgress: scrollProgress ?? this.scrollProgress,
    isCompleted: isCompleted ?? this.isCompleted,
    isBookmarked: isBookmarked ?? this.isBookmarked,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    deviceId: deviceId ?? this.deviceId,
  );
  UserProgressState copyWithCompanion(UserProgressStatesCompanion data) {
    return UserProgressState(
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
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
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProgressState(')
          ..write('syncId: $syncId, ')
          ..write('moduleType: $moduleType, ')
          ..write('targetId: $targetId, ')
          ..write('lastPositionMs: $lastPositionMs, ')
          ..write('lastPlaybackRate: $lastPlaybackRate, ')
          ..write('scrollProgress: $scrollProgress, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('isBookmarked: $isBookmarked, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    syncId,
    moduleType,
    targetId,
    lastPositionMs,
    lastPlaybackRate,
    scrollProgress,
    isCompleted,
    isBookmarked,
    updatedAt,
    deletedAt,
    deviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProgressState &&
          other.syncId == this.syncId &&
          other.moduleType == this.moduleType &&
          other.targetId == this.targetId &&
          other.lastPositionMs == this.lastPositionMs &&
          other.lastPlaybackRate == this.lastPlaybackRate &&
          other.scrollProgress == this.scrollProgress &&
          other.isCompleted == this.isCompleted &&
          other.isBookmarked == this.isBookmarked &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.deviceId == this.deviceId);
}

class UserProgressStatesCompanion extends UpdateCompanion<UserProgressState> {
  final Value<String> syncId;
  final Value<String> moduleType;
  final Value<String> targetId;
  final Value<int> lastPositionMs;
  final Value<double> lastPlaybackRate;
  final Value<double> scrollProgress;
  final Value<bool> isCompleted;
  final Value<bool> isBookmarked;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> deviceId;
  final Value<int> rowid;
  const UserProgressStatesCompanion({
    this.syncId = const Value.absent(),
    this.moduleType = const Value.absent(),
    this.targetId = const Value.absent(),
    this.lastPositionMs = const Value.absent(),
    this.lastPlaybackRate = const Value.absent(),
    this.scrollProgress = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.isBookmarked = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserProgressStatesCompanion.insert({
    required String syncId,
    required String moduleType,
    required String targetId,
    this.lastPositionMs = const Value.absent(),
    this.lastPlaybackRate = const Value.absent(),
    this.scrollProgress = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.isBookmarked = const Value.absent(),
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : syncId = Value(syncId),
       moduleType = Value(moduleType),
       targetId = Value(targetId),
       updatedAt = Value(updatedAt);
  static Insertable<UserProgressState> custom({
    Expression<String>? syncId,
    Expression<String>? moduleType,
    Expression<String>? targetId,
    Expression<int>? lastPositionMs,
    Expression<double>? lastPlaybackRate,
    Expression<double>? scrollProgress,
    Expression<bool>? isCompleted,
    Expression<bool>? isBookmarked,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? deviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (syncId != null) 'sync_id': syncId,
      if (moduleType != null) 'module_type': moduleType,
      if (targetId != null) 'target_id': targetId,
      if (lastPositionMs != null) 'last_position_ms': lastPositionMs,
      if (lastPlaybackRate != null) 'last_playback_rate': lastPlaybackRate,
      if (scrollProgress != null) 'scroll_progress': scrollProgress,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (isBookmarked != null) 'is_bookmarked': isBookmarked,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (deviceId != null) 'device_id': deviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserProgressStatesCompanion copyWith({
    Value<String>? syncId,
    Value<String>? moduleType,
    Value<String>? targetId,
    Value<int>? lastPositionMs,
    Value<double>? lastPlaybackRate,
    Value<double>? scrollProgress,
    Value<bool>? isCompleted,
    Value<bool>? isBookmarked,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? deviceId,
    Value<int>? rowid,
  }) {
    return UserProgressStatesCompanion(
      syncId: syncId ?? this.syncId,
      moduleType: moduleType ?? this.moduleType,
      targetId: targetId ?? this.targetId,
      lastPositionMs: lastPositionMs ?? this.lastPositionMs,
      lastPlaybackRate: lastPlaybackRate ?? this.lastPlaybackRate,
      scrollProgress: scrollProgress ?? this.scrollProgress,
      isCompleted: isCompleted ?? this.isCompleted,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      deviceId: deviceId ?? this.deviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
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
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProgressStatesCompanion(')
          ..write('syncId: $syncId, ')
          ..write('moduleType: $moduleType, ')
          ..write('targetId: $targetId, ')
          ..write('lastPositionMs: $lastPositionMs, ')
          ..write('lastPlaybackRate: $lastPlaybackRate, ')
          ..write('scrollProgress: $scrollProgress, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('isBookmarked: $isBookmarked, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PhotoWordsTable extends PhotoWords
    with TableInfo<$PhotoWordsTable, PhotoWordRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PhotoWordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
    'sync_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordMeta = const VerificationMeta('word');
  @override
  late final GeneratedColumn<String> word = GeneratedColumn<String>(
    'word',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _meaningZhMeta = const VerificationMeta(
    'meaningZh',
  );
  @override
  late final GeneratedColumn<String> meaningZh = GeneratedColumn<String>(
    'meaning_zh',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _localPhotoFileNameMeta =
      const VerificationMeta('localPhotoFileName');
  @override
  late final GeneratedColumn<String> localPhotoFileName =
      GeneratedColumn<String>(
        'local_photo_file_name',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _capturedAtMeta = const VerificationMeta(
    'capturedAt',
  );
  @override
  late final GeneratedColumn<int> capturedAt = GeneratedColumn<int>(
    'captured_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    syncId,
    word,
    phonetic,
    meaningZh,
    localPhotoFileName,
    capturedAt,
    updatedAt,
    deletedAt,
    deviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'photo_words';
  @override
  VerificationContext validateIntegrity(
    Insertable<PhotoWordRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sync_id')) {
      context.handle(
        _syncIdMeta,
        syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta),
      );
    } else if (isInserting) {
      context.missing(_syncIdMeta);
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
    if (data.containsKey('meaning_zh')) {
      context.handle(
        _meaningZhMeta,
        meaningZh.isAcceptableOrUnknown(data['meaning_zh']!, _meaningZhMeta),
      );
    }
    if (data.containsKey('local_photo_file_name')) {
      context.handle(
        _localPhotoFileNameMeta,
        localPhotoFileName.isAcceptableOrUnknown(
          data['local_photo_file_name']!,
          _localPhotoFileNameMeta,
        ),
      );
    }
    if (data.containsKey('captured_at')) {
      context.handle(
        _capturedAtMeta,
        capturedAt.isAcceptableOrUnknown(data['captured_at']!, _capturedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_capturedAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {syncId};
  @override
  PhotoWordRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PhotoWordRecord(
      syncId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_id'],
      )!,
      word: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word'],
      )!,
      phonetic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phonetic'],
      )!,
      meaningZh: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meaning_zh'],
      )!,
      localPhotoFileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_photo_file_name'],
      ),
      capturedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}captured_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
    );
  }

  @override
  $PhotoWordsTable createAlias(String alias) {
    return $PhotoWordsTable(attachedDatabase, alias);
  }
}

class PhotoWordRecord extends DataClass implements Insertable<PhotoWordRecord> {
  final String syncId;
  final String word;
  final String phonetic;
  final String meaningZh;

  /// 本机图片文件名（仅存本机，不进入 .azbackup.json；导入记录为 null 显示占位图）
  final String? localPhotoFileName;

  /// UTC 毫秒时间戳
  final int capturedAt;
  final int updatedAt;
  final int? deletedAt;
  final String deviceId;
  const PhotoWordRecord({
    required this.syncId,
    required this.word,
    required this.phonetic,
    required this.meaningZh,
    this.localPhotoFileName,
    required this.capturedAt,
    required this.updatedAt,
    this.deletedAt,
    required this.deviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sync_id'] = Variable<String>(syncId);
    map['word'] = Variable<String>(word);
    map['phonetic'] = Variable<String>(phonetic);
    map['meaning_zh'] = Variable<String>(meaningZh);
    if (!nullToAbsent || localPhotoFileName != null) {
      map['local_photo_file_name'] = Variable<String>(localPhotoFileName);
    }
    map['captured_at'] = Variable<int>(capturedAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['device_id'] = Variable<String>(deviceId);
    return map;
  }

  PhotoWordsCompanion toCompanion(bool nullToAbsent) {
    return PhotoWordsCompanion(
      syncId: Value(syncId),
      word: Value(word),
      phonetic: Value(phonetic),
      meaningZh: Value(meaningZh),
      localPhotoFileName: localPhotoFileName == null && nullToAbsent
          ? const Value.absent()
          : Value(localPhotoFileName),
      capturedAt: Value(capturedAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      deviceId: Value(deviceId),
    );
  }

  factory PhotoWordRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PhotoWordRecord(
      syncId: serializer.fromJson<String>(json['syncId']),
      word: serializer.fromJson<String>(json['word']),
      phonetic: serializer.fromJson<String>(json['phonetic']),
      meaningZh: serializer.fromJson<String>(json['meaningZh']),
      localPhotoFileName: serializer.fromJson<String?>(
        json['localPhotoFileName'],
      ),
      capturedAt: serializer.fromJson<int>(json['capturedAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'syncId': serializer.toJson<String>(syncId),
      'word': serializer.toJson<String>(word),
      'phonetic': serializer.toJson<String>(phonetic),
      'meaningZh': serializer.toJson<String>(meaningZh),
      'localPhotoFileName': serializer.toJson<String?>(localPhotoFileName),
      'capturedAt': serializer.toJson<int>(capturedAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'deviceId': serializer.toJson<String>(deviceId),
    };
  }

  PhotoWordRecord copyWith({
    String? syncId,
    String? word,
    String? phonetic,
    String? meaningZh,
    Value<String?> localPhotoFileName = const Value.absent(),
    int? capturedAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? deviceId,
  }) => PhotoWordRecord(
    syncId: syncId ?? this.syncId,
    word: word ?? this.word,
    phonetic: phonetic ?? this.phonetic,
    meaningZh: meaningZh ?? this.meaningZh,
    localPhotoFileName: localPhotoFileName.present
        ? localPhotoFileName.value
        : this.localPhotoFileName,
    capturedAt: capturedAt ?? this.capturedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    deviceId: deviceId ?? this.deviceId,
  );
  PhotoWordRecord copyWithCompanion(PhotoWordsCompanion data) {
    return PhotoWordRecord(
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
      word: data.word.present ? data.word.value : this.word,
      phonetic: data.phonetic.present ? data.phonetic.value : this.phonetic,
      meaningZh: data.meaningZh.present ? data.meaningZh.value : this.meaningZh,
      localPhotoFileName: data.localPhotoFileName.present
          ? data.localPhotoFileName.value
          : this.localPhotoFileName,
      capturedAt: data.capturedAt.present
          ? data.capturedAt.value
          : this.capturedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PhotoWordRecord(')
          ..write('syncId: $syncId, ')
          ..write('word: $word, ')
          ..write('phonetic: $phonetic, ')
          ..write('meaningZh: $meaningZh, ')
          ..write('localPhotoFileName: $localPhotoFileName, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    syncId,
    word,
    phonetic,
    meaningZh,
    localPhotoFileName,
    capturedAt,
    updatedAt,
    deletedAt,
    deviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PhotoWordRecord &&
          other.syncId == this.syncId &&
          other.word == this.word &&
          other.phonetic == this.phonetic &&
          other.meaningZh == this.meaningZh &&
          other.localPhotoFileName == this.localPhotoFileName &&
          other.capturedAt == this.capturedAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.deviceId == this.deviceId);
}

class PhotoWordsCompanion extends UpdateCompanion<PhotoWordRecord> {
  final Value<String> syncId;
  final Value<String> word;
  final Value<String> phonetic;
  final Value<String> meaningZh;
  final Value<String?> localPhotoFileName;
  final Value<int> capturedAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> deviceId;
  final Value<int> rowid;
  const PhotoWordsCompanion({
    this.syncId = const Value.absent(),
    this.word = const Value.absent(),
    this.phonetic = const Value.absent(),
    this.meaningZh = const Value.absent(),
    this.localPhotoFileName = const Value.absent(),
    this.capturedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PhotoWordsCompanion.insert({
    required String syncId,
    required String word,
    this.phonetic = const Value.absent(),
    this.meaningZh = const Value.absent(),
    this.localPhotoFileName = const Value.absent(),
    required int capturedAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : syncId = Value(syncId),
       word = Value(word),
       capturedAt = Value(capturedAt),
       updatedAt = Value(updatedAt);
  static Insertable<PhotoWordRecord> custom({
    Expression<String>? syncId,
    Expression<String>? word,
    Expression<String>? phonetic,
    Expression<String>? meaningZh,
    Expression<String>? localPhotoFileName,
    Expression<int>? capturedAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? deviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (syncId != null) 'sync_id': syncId,
      if (word != null) 'word': word,
      if (phonetic != null) 'phonetic': phonetic,
      if (meaningZh != null) 'meaning_zh': meaningZh,
      if (localPhotoFileName != null)
        'local_photo_file_name': localPhotoFileName,
      if (capturedAt != null) 'captured_at': capturedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (deviceId != null) 'device_id': deviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PhotoWordsCompanion copyWith({
    Value<String>? syncId,
    Value<String>? word,
    Value<String>? phonetic,
    Value<String>? meaningZh,
    Value<String?>? localPhotoFileName,
    Value<int>? capturedAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? deviceId,
    Value<int>? rowid,
  }) {
    return PhotoWordsCompanion(
      syncId: syncId ?? this.syncId,
      word: word ?? this.word,
      phonetic: phonetic ?? this.phonetic,
      meaningZh: meaningZh ?? this.meaningZh,
      localPhotoFileName: localPhotoFileName ?? this.localPhotoFileName,
      capturedAt: capturedAt ?? this.capturedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      deviceId: deviceId ?? this.deviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
    if (word.present) {
      map['word'] = Variable<String>(word.value);
    }
    if (phonetic.present) {
      map['phonetic'] = Variable<String>(phonetic.value);
    }
    if (meaningZh.present) {
      map['meaning_zh'] = Variable<String>(meaningZh.value);
    }
    if (localPhotoFileName.present) {
      map['local_photo_file_name'] = Variable<String>(localPhotoFileName.value);
    }
    if (capturedAt.present) {
      map['captured_at'] = Variable<int>(capturedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PhotoWordsCompanion(')
          ..write('syncId: $syncId, ')
          ..write('word: $word, ')
          ..write('phonetic: $phonetic, ')
          ..write('meaningZh: $meaningZh, ')
          ..write('localPhotoFileName: $localPhotoFileName, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalSyncMetaTable extends LocalSyncMeta
    with TableInfo<$LocalSyncMetaTable, LocalSyncMetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSyncMetaTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'local_sync_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalSyncMetaData> instance, {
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
  LocalSyncMetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSyncMetaData(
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
  $LocalSyncMetaTable createAlias(String alias) {
    return $LocalSyncMetaTable(attachedDatabase, alias);
  }
}

class LocalSyncMetaData extends DataClass
    implements Insertable<LocalSyncMetaData> {
  final String metaKey;
  final String metaValue;
  const LocalSyncMetaData({required this.metaKey, required this.metaValue});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['meta_key'] = Variable<String>(metaKey);
    map['meta_value'] = Variable<String>(metaValue);
    return map;
  }

  LocalSyncMetaCompanion toCompanion(bool nullToAbsent) {
    return LocalSyncMetaCompanion(
      metaKey: Value(metaKey),
      metaValue: Value(metaValue),
    );
  }

  factory LocalSyncMetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSyncMetaData(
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

  LocalSyncMetaData copyWith({String? metaKey, String? metaValue}) =>
      LocalSyncMetaData(
        metaKey: metaKey ?? this.metaKey,
        metaValue: metaValue ?? this.metaValue,
      );
  LocalSyncMetaData copyWithCompanion(LocalSyncMetaCompanion data) {
    return LocalSyncMetaData(
      metaKey: data.metaKey.present ? data.metaKey.value : this.metaKey,
      metaValue: data.metaValue.present ? data.metaValue.value : this.metaValue,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSyncMetaData(')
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
      (other is LocalSyncMetaData &&
          other.metaKey == this.metaKey &&
          other.metaValue == this.metaValue);
}

class LocalSyncMetaCompanion extends UpdateCompanion<LocalSyncMetaData> {
  final Value<String> metaKey;
  final Value<String> metaValue;
  final Value<int> rowid;
  const LocalSyncMetaCompanion({
    this.metaKey = const Value.absent(),
    this.metaValue = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalSyncMetaCompanion.insert({
    required String metaKey,
    required String metaValue,
    this.rowid = const Value.absent(),
  }) : metaKey = Value(metaKey),
       metaValue = Value(metaValue);
  static Insertable<LocalSyncMetaData> custom({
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

  LocalSyncMetaCompanion copyWith({
    Value<String>? metaKey,
    Value<String>? metaValue,
    Value<int>? rowid,
  }) {
    return LocalSyncMetaCompanion(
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
    return (StringBuffer('LocalSyncMetaCompanion(')
          ..write('metaKey: $metaKey, ')
          ..write('metaValue: $metaValue, ')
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
  late final $UserProfilesTable userProfiles = $UserProfilesTable(this);
  late final $SentencesTable sentences = $SentencesTable(this);
  late final $UserWordProgressTable userWordProgress = $UserWordProgressTable(
    this,
  );
  late final $UserLearningLogsTable userLearningLogs = $UserLearningLogsTable(
    this,
  );
  late final $UserProgressStatesTable userProgressStates =
      $UserProgressStatesTable(this);
  late final $PhotoWordsTable photoWords = $PhotoWordsTable(this);
  late final $LocalSyncMetaTable localSyncMeta = $LocalSyncMetaTable(this);
  late final $AudioCacheEntriesTable audioCacheEntries =
      $AudioCacheEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    userProfiles,
    sentences,
    userWordProgress,
    userLearningLogs,
    userProgressStates,
    photoWords,
    localSyncMeta,
    audioCacheEntries,
  ];
}

typedef $$UserProfilesTableCreateCompanionBuilder =
    UserProfilesCompanion Function({
      required String syncId,
      Value<String> nickname,
      Value<String> avatarType,
      Value<String> avatarValue,
      Value<String> bio,
      Value<int> dailyGoalMinutes,
      Value<int> dailyNewWordGoal,
      Value<String> themeMode,
      Value<String> defaultTtsVoice,
      Value<double> defaultPlaybackRate,
      Value<double> slowModeRate,
      required int updatedAt,
      Value<int?> deletedAt,
      Value<String> deviceId,
      Value<int> rowid,
    });
typedef $$UserProfilesTableUpdateCompanionBuilder =
    UserProfilesCompanion Function({
      Value<String> syncId,
      Value<String> nickname,
      Value<String> avatarType,
      Value<String> avatarValue,
      Value<String> bio,
      Value<int> dailyGoalMinutes,
      Value<int> dailyNewWordGoal,
      Value<String> themeMode,
      Value<String> defaultTtsVoice,
      Value<double> defaultPlaybackRate,
      Value<double> slowModeRate,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> deviceId,
      Value<int> rowid,
    });

class $$UserProfilesTableFilterComposer
    extends Composer<_$UserDatabase, $UserProfilesTable> {
  $$UserProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get syncId => $composableBuilder(
    column: $table.syncId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarType => $composableBuilder(
    column: $table.avatarType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarValue => $composableBuilder(
    column: $table.avatarValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bio => $composableBuilder(
    column: $table.bio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyGoalMinutes => $composableBuilder(
    column: $table.dailyGoalMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyNewWordGoal => $composableBuilder(
    column: $table.dailyNewWordGoal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultTtsVoice => $composableBuilder(
    column: $table.defaultTtsVoice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get defaultPlaybackRate => $composableBuilder(
    column: $table.defaultPlaybackRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get slowModeRate => $composableBuilder(
    column: $table.slowModeRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserProfilesTableOrderingComposer
    extends Composer<_$UserDatabase, $UserProfilesTable> {
  $$UserProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get syncId => $composableBuilder(
    column: $table.syncId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarType => $composableBuilder(
    column: $table.avatarType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarValue => $composableBuilder(
    column: $table.avatarValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bio => $composableBuilder(
    column: $table.bio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyGoalMinutes => $composableBuilder(
    column: $table.dailyGoalMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyNewWordGoal => $composableBuilder(
    column: $table.dailyNewWordGoal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultTtsVoice => $composableBuilder(
    column: $table.defaultTtsVoice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get defaultPlaybackRate => $composableBuilder(
    column: $table.defaultPlaybackRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get slowModeRate => $composableBuilder(
    column: $table.slowModeRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserProfilesTableAnnotationComposer
    extends Composer<_$UserDatabase, $UserProfilesTable> {
  $$UserProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

  GeneratedColumn<String> get nickname =>
      $composableBuilder(column: $table.nickname, builder: (column) => column);

  GeneratedColumn<String> get avatarType => $composableBuilder(
    column: $table.avatarType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarValue => $composableBuilder(
    column: $table.avatarValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bio =>
      $composableBuilder(column: $table.bio, builder: (column) => column);

  GeneratedColumn<int> get dailyGoalMinutes => $composableBuilder(
    column: $table.dailyGoalMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyNewWordGoal => $composableBuilder(
    column: $table.dailyNewWordGoal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<String> get defaultTtsVoice => $composableBuilder(
    column: $table.defaultTtsVoice,
    builder: (column) => column,
  );

  GeneratedColumn<double> get defaultPlaybackRate => $composableBuilder(
    column: $table.defaultPlaybackRate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get slowModeRate => $composableBuilder(
    column: $table.slowModeRate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);
}

class $$UserProfilesTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $UserProfilesTable,
          UserProfile,
          $$UserProfilesTableFilterComposer,
          $$UserProfilesTableOrderingComposer,
          $$UserProfilesTableAnnotationComposer,
          $$UserProfilesTableCreateCompanionBuilder,
          $$UserProfilesTableUpdateCompanionBuilder,
          (
            UserProfile,
            BaseReferences<_$UserDatabase, $UserProfilesTable, UserProfile>,
          ),
          UserProfile,
          PrefetchHooks Function()
        > {
  $$UserProfilesTableTableManager(_$UserDatabase db, $UserProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> syncId = const Value.absent(),
                Value<String> nickname = const Value.absent(),
                Value<String> avatarType = const Value.absent(),
                Value<String> avatarValue = const Value.absent(),
                Value<String> bio = const Value.absent(),
                Value<int> dailyGoalMinutes = const Value.absent(),
                Value<int> dailyNewWordGoal = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<String> defaultTtsVoice = const Value.absent(),
                Value<double> defaultPlaybackRate = const Value.absent(),
                Value<double> slowModeRate = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserProfilesCompanion(
                syncId: syncId,
                nickname: nickname,
                avatarType: avatarType,
                avatarValue: avatarValue,
                bio: bio,
                dailyGoalMinutes: dailyGoalMinutes,
                dailyNewWordGoal: dailyNewWordGoal,
                themeMode: themeMode,
                defaultTtsVoice: defaultTtsVoice,
                defaultPlaybackRate: defaultPlaybackRate,
                slowModeRate: slowModeRate,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                deviceId: deviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String syncId,
                Value<String> nickname = const Value.absent(),
                Value<String> avatarType = const Value.absent(),
                Value<String> avatarValue = const Value.absent(),
                Value<String> bio = const Value.absent(),
                Value<int> dailyGoalMinutes = const Value.absent(),
                Value<int> dailyNewWordGoal = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<String> defaultTtsVoice = const Value.absent(),
                Value<double> defaultPlaybackRate = const Value.absent(),
                Value<double> slowModeRate = const Value.absent(),
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserProfilesCompanion.insert(
                syncId: syncId,
                nickname: nickname,
                avatarType: avatarType,
                avatarValue: avatarValue,
                bio: bio,
                dailyGoalMinutes: dailyGoalMinutes,
                dailyNewWordGoal: dailyNewWordGoal,
                themeMode: themeMode,
                defaultTtsVoice: defaultTtsVoice,
                defaultPlaybackRate: defaultPlaybackRate,
                slowModeRate: slowModeRate,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                deviceId: deviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserProfilesTable, UserProfile>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $UserProfilesTable,
                    UserProfile
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $UserProfilesTable,
      UserProfile,
      $$UserProfilesTableFilterComposer,
      $$UserProfilesTableOrderingComposer,
      $$UserProfilesTableAnnotationComposer,
      $$UserProfilesTableCreateCompanionBuilder,
      $$UserProfilesTableUpdateCompanionBuilder,
      (
        UserProfile,
        BaseReferences<_$UserDatabase, $UserProfilesTable, UserProfile>,
      ),
      UserProfile,
      PrefetchHooks Function()
    >;
typedef $$SentencesTableCreateCompanionBuilder = SentencesCompanion Function({
  required String syncId,
  required String sourceText,
  required String targetText,
  Value<String> sourceLang,
  Value<String> targetLang,
  Value<String> sourceType,
  Value<String> engine,
  Value<String?> grammarNotes,
  Value<bool> isFavorite,
  required int createdAt,
  required int updatedAt,
  Value<int?> deletedAt,
  Value<String> deviceId,
  Value<int> rowid,
});
typedef $$SentencesTableUpdateCompanionBuilder = SentencesCompanion Function({
  Value<String> syncId,
  Value<String> sourceText,
  Value<String> targetText,
  Value<String> sourceLang,
  Value<String> targetLang,
  Value<String> sourceType,
  Value<String> engine,
  Value<String?> grammarNotes,
  Value<bool> isFavorite,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  Value<String> deviceId,
  Value<int> rowid,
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
  ColumnFilters<String> get syncId => $composableBuilder(
    column: $table.syncId,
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

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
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
  ColumnOrderings<String> get syncId => $composableBuilder(
    column: $table.syncId,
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

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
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
  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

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

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);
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
                Value<String> syncId = const Value.absent(),
                Value<String> sourceText = const Value.absent(),
                Value<String> targetText = const Value.absent(),
                Value<String> sourceLang = const Value.absent(),
                Value<String> targetLang = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String> engine = const Value.absent(),
                Value<String?> grammarNotes = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SentencesCompanion(
                syncId: syncId,
                sourceText: sourceText,
                targetText: targetText,
                sourceLang: sourceLang,
                targetLang: targetLang,
                sourceType: sourceType,
                engine: engine,
                grammarNotes: grammarNotes,
                isFavorite: isFavorite,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                deviceId: deviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String syncId,
                required String sourceText,
                required String targetText,
                Value<String> sourceLang = const Value.absent(),
                Value<String> targetLang = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String> engine = const Value.absent(),
                Value<String?> grammarNotes = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SentencesCompanion.insert(
                syncId: syncId,
                sourceText: sourceText,
                targetText: targetText,
                sourceLang: sourceLang,
                targetLang: targetLang,
                sourceType: sourceType,
                engine: engine,
                grammarNotes: grammarNotes,
                isFavorite: isFavorite,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                deviceId: deviceId,
                rowid: rowid,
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
      required String syncId,
      required String wordKey,
      Value<String> status,
      Value<int> familiarity,
      Value<int> reviewCount,
      Value<int> wrongCount,
      Value<bool> isFavorite,
      Value<String> personalNote,
      Value<int?> firstLearnedAt,
      Value<int?> lastReviewedAt,
      Value<int?> nextReviewAt,
      Value<int> fsrsState,
      Value<double> fsrsStability,
      Value<double> fsrsDifficulty,
      Value<int> fsrsElapsedDays,
      Value<int> fsrsScheduledDays,
      Value<int> fsrsLapses,
      required int updatedAt,
      Value<int?> deletedAt,
      Value<String> deviceId,
      Value<int> rowid,
    });
typedef $$UserWordProgressTableUpdateCompanionBuilder =
    UserWordProgressCompanion Function({
      Value<String> syncId,
      Value<String> wordKey,
      Value<String> status,
      Value<int> familiarity,
      Value<int> reviewCount,
      Value<int> wrongCount,
      Value<bool> isFavorite,
      Value<String> personalNote,
      Value<int?> firstLearnedAt,
      Value<int?> lastReviewedAt,
      Value<int?> nextReviewAt,
      Value<int> fsrsState,
      Value<double> fsrsStability,
      Value<double> fsrsDifficulty,
      Value<int> fsrsElapsedDays,
      Value<int> fsrsScheduledDays,
      Value<int> fsrsLapses,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> deviceId,
      Value<int> rowid,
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
  ColumnFilters<String> get syncId => $composableBuilder(
    column: $table.syncId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wordKey => $composableBuilder(
    column: $table.wordKey,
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

  ColumnFilters<int> get firstLearnedAt => $composableBuilder(
    column: $table.firstLearnedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nextReviewAt => $composableBuilder(
    column: $table.nextReviewAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fsrsState => $composableBuilder(
    column: $table.fsrsState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fsrsStability => $composableBuilder(
    column: $table.fsrsStability,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fsrsDifficulty => $composableBuilder(
    column: $table.fsrsDifficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fsrsElapsedDays => $composableBuilder(
    column: $table.fsrsElapsedDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fsrsScheduledDays => $composableBuilder(
    column: $table.fsrsScheduledDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fsrsLapses => $composableBuilder(
    column: $table.fsrsLapses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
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
  ColumnOrderings<String> get syncId => $composableBuilder(
    column: $table.syncId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wordKey => $composableBuilder(
    column: $table.wordKey,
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

  ColumnOrderings<int> get firstLearnedAt => $composableBuilder(
    column: $table.firstLearnedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextReviewAt => $composableBuilder(
    column: $table.nextReviewAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fsrsState => $composableBuilder(
    column: $table.fsrsState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fsrsStability => $composableBuilder(
    column: $table.fsrsStability,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fsrsDifficulty => $composableBuilder(
    column: $table.fsrsDifficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fsrsElapsedDays => $composableBuilder(
    column: $table.fsrsElapsedDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fsrsScheduledDays => $composableBuilder(
    column: $table.fsrsScheduledDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fsrsLapses => $composableBuilder(
    column: $table.fsrsLapses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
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
  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

  GeneratedColumn<String> get wordKey =>
      $composableBuilder(column: $table.wordKey, builder: (column) => column);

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

  GeneratedColumn<int> get firstLearnedAt => $composableBuilder(
    column: $table.firstLearnedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nextReviewAt => $composableBuilder(
    column: $table.nextReviewAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fsrsState =>
      $composableBuilder(column: $table.fsrsState, builder: (column) => column);

  GeneratedColumn<double> get fsrsStability => $composableBuilder(
    column: $table.fsrsStability,
    builder: (column) => column,
  );

  GeneratedColumn<double> get fsrsDifficulty => $composableBuilder(
    column: $table.fsrsDifficulty,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fsrsElapsedDays => $composableBuilder(
    column: $table.fsrsElapsedDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fsrsScheduledDays => $composableBuilder(
    column: $table.fsrsScheduledDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fsrsLapses => $composableBuilder(
    column: $table.fsrsLapses,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);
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
                Value<String> syncId = const Value.absent(),
                Value<String> wordKey = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> familiarity = const Value.absent(),
                Value<int> reviewCount = const Value.absent(),
                Value<int> wrongCount = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<String> personalNote = const Value.absent(),
                Value<int?> firstLearnedAt = const Value.absent(),
                Value<int?> lastReviewedAt = const Value.absent(),
                Value<int?> nextReviewAt = const Value.absent(),
                Value<int> fsrsState = const Value.absent(),
                Value<double> fsrsStability = const Value.absent(),
                Value<double> fsrsDifficulty = const Value.absent(),
                Value<int> fsrsElapsedDays = const Value.absent(),
                Value<int> fsrsScheduledDays = const Value.absent(),
                Value<int> fsrsLapses = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserWordProgressCompanion(
                syncId: syncId,
                wordKey: wordKey,
                status: status,
                familiarity: familiarity,
                reviewCount: reviewCount,
                wrongCount: wrongCount,
                isFavorite: isFavorite,
                personalNote: personalNote,
                firstLearnedAt: firstLearnedAt,
                lastReviewedAt: lastReviewedAt,
                nextReviewAt: nextReviewAt,
                fsrsState: fsrsState,
                fsrsStability: fsrsStability,
                fsrsDifficulty: fsrsDifficulty,
                fsrsElapsedDays: fsrsElapsedDays,
                fsrsScheduledDays: fsrsScheduledDays,
                fsrsLapses: fsrsLapses,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                deviceId: deviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String syncId,
                required String wordKey,
                Value<String> status = const Value.absent(),
                Value<int> familiarity = const Value.absent(),
                Value<int> reviewCount = const Value.absent(),
                Value<int> wrongCount = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<String> personalNote = const Value.absent(),
                Value<int?> firstLearnedAt = const Value.absent(),
                Value<int?> lastReviewedAt = const Value.absent(),
                Value<int?> nextReviewAt = const Value.absent(),
                Value<int> fsrsState = const Value.absent(),
                Value<double> fsrsStability = const Value.absent(),
                Value<double> fsrsDifficulty = const Value.absent(),
                Value<int> fsrsElapsedDays = const Value.absent(),
                Value<int> fsrsScheduledDays = const Value.absent(),
                Value<int> fsrsLapses = const Value.absent(),
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserWordProgressCompanion.insert(
                syncId: syncId,
                wordKey: wordKey,
                status: status,
                familiarity: familiarity,
                reviewCount: reviewCount,
                wrongCount: wrongCount,
                isFavorite: isFavorite,
                personalNote: personalNote,
                firstLearnedAt: firstLearnedAt,
                lastReviewedAt: lastReviewedAt,
                nextReviewAt: nextReviewAt,
                fsrsState: fsrsState,
                fsrsStability: fsrsStability,
                fsrsDifficulty: fsrsDifficulty,
                fsrsElapsedDays: fsrsElapsedDays,
                fsrsScheduledDays: fsrsScheduledDays,
                fsrsLapses: fsrsLapses,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                deviceId: deviceId,
                rowid: rowid,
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
      required String syncId,
      required String moduleType,
      required String targetId,
      required String action,
      Value<int> durationSec,
      Value<double> playbackRate,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      Value<String> deviceId,
      Value<int> rowid,
    });
typedef $$UserLearningLogsTableUpdateCompanionBuilder =
    UserLearningLogsCompanion Function({
      Value<String> syncId,
      Value<String> moduleType,
      Value<String> targetId,
      Value<String> action,
      Value<int> durationSec,
      Value<double> playbackRate,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> deviceId,
      Value<int> rowid,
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
  ColumnFilters<String> get syncId => $composableBuilder(
    column: $table.syncId,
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

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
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
  ColumnOrderings<String> get syncId => $composableBuilder(
    column: $table.syncId,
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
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
  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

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

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);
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
                Value<String> syncId = const Value.absent(),
                Value<String> moduleType = const Value.absent(),
                Value<String> targetId = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<int> durationSec = const Value.absent(),
                Value<double> playbackRate = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserLearningLogsCompanion(
                syncId: syncId,
                moduleType: moduleType,
                targetId: targetId,
                action: action,
                durationSec: durationSec,
                playbackRate: playbackRate,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                deviceId: deviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String syncId,
                required String moduleType,
                required String targetId,
                required String action,
                Value<int> durationSec = const Value.absent(),
                Value<double> playbackRate = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserLearningLogsCompanion.insert(
                syncId: syncId,
                moduleType: moduleType,
                targetId: targetId,
                action: action,
                durationSec: durationSec,
                playbackRate: playbackRate,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                deviceId: deviceId,
                rowid: rowid,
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
      required String syncId,
      required String moduleType,
      required String targetId,
      Value<int> lastPositionMs,
      Value<double> lastPlaybackRate,
      Value<double> scrollProgress,
      Value<bool> isCompleted,
      Value<bool> isBookmarked,
      required int updatedAt,
      Value<int?> deletedAt,
      Value<String> deviceId,
      Value<int> rowid,
    });
typedef $$UserProgressStatesTableUpdateCompanionBuilder =
    UserProgressStatesCompanion Function({
      Value<String> syncId,
      Value<String> moduleType,
      Value<String> targetId,
      Value<int> lastPositionMs,
      Value<double> lastPlaybackRate,
      Value<double> scrollProgress,
      Value<bool> isCompleted,
      Value<bool> isBookmarked,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> deviceId,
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
  ColumnFilters<String> get syncId => $composableBuilder(
    column: $table.syncId,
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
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
  ColumnOrderings<String> get syncId => $composableBuilder(
    column: $table.syncId,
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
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
  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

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

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);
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
                Value<String> syncId = const Value.absent(),
                Value<String> moduleType = const Value.absent(),
                Value<String> targetId = const Value.absent(),
                Value<int> lastPositionMs = const Value.absent(),
                Value<double> lastPlaybackRate = const Value.absent(),
                Value<double> scrollProgress = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<bool> isBookmarked = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserProgressStatesCompanion(
                syncId: syncId,
                moduleType: moduleType,
                targetId: targetId,
                lastPositionMs: lastPositionMs,
                lastPlaybackRate: lastPlaybackRate,
                scrollProgress: scrollProgress,
                isCompleted: isCompleted,
                isBookmarked: isBookmarked,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                deviceId: deviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String syncId,
                required String moduleType,
                required String targetId,
                Value<int> lastPositionMs = const Value.absent(),
                Value<double> lastPlaybackRate = const Value.absent(),
                Value<double> scrollProgress = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<bool> isBookmarked = const Value.absent(),
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserProgressStatesCompanion.insert(
                syncId: syncId,
                moduleType: moduleType,
                targetId: targetId,
                lastPositionMs: lastPositionMs,
                lastPlaybackRate: lastPlaybackRate,
                scrollProgress: scrollProgress,
                isCompleted: isCompleted,
                isBookmarked: isBookmarked,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                deviceId: deviceId,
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
typedef $$PhotoWordsTableCreateCompanionBuilder = PhotoWordsCompanion Function({
  required String syncId,
  required String word,
  Value<String> phonetic,
  Value<String> meaningZh,
  Value<String?> localPhotoFileName,
  required int capturedAt,
  required int updatedAt,
  Value<int?> deletedAt,
  Value<String> deviceId,
  Value<int> rowid,
});
typedef $$PhotoWordsTableUpdateCompanionBuilder = PhotoWordsCompanion Function({
  Value<String> syncId,
  Value<String> word,
  Value<String> phonetic,
  Value<String> meaningZh,
  Value<String?> localPhotoFileName,
  Value<int> capturedAt,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  Value<String> deviceId,
  Value<int> rowid,
});

class $$PhotoWordsTableFilterComposer
    extends Composer<_$UserDatabase, $PhotoWordsTable> {
  $$PhotoWordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get syncId => $composableBuilder(
    column: $table.syncId,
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

  ColumnFilters<String> get meaningZh => $composableBuilder(
    column: $table.meaningZh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPhotoFileName => $composableBuilder(
    column: $table.localPhotoFileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PhotoWordsTableOrderingComposer
    extends Composer<_$UserDatabase, $PhotoWordsTable> {
  $$PhotoWordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get syncId => $composableBuilder(
    column: $table.syncId,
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

  ColumnOrderings<String> get meaningZh => $composableBuilder(
    column: $table.meaningZh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPhotoFileName => $composableBuilder(
    column: $table.localPhotoFileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PhotoWordsTableAnnotationComposer
    extends Composer<_$UserDatabase, $PhotoWordsTable> {
  $$PhotoWordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

  GeneratedColumn<String> get word =>
      $composableBuilder(column: $table.word, builder: (column) => column);

  GeneratedColumn<String> get phonetic =>
      $composableBuilder(column: $table.phonetic, builder: (column) => column);

  GeneratedColumn<String> get meaningZh =>
      $composableBuilder(column: $table.meaningZh, builder: (column) => column);

  GeneratedColumn<String> get localPhotoFileName => $composableBuilder(
    column: $table.localPhotoFileName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);
}

class $$PhotoWordsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $PhotoWordsTable,
          PhotoWordRecord,
          $$PhotoWordsTableFilterComposer,
          $$PhotoWordsTableOrderingComposer,
          $$PhotoWordsTableAnnotationComposer,
          $$PhotoWordsTableCreateCompanionBuilder,
          $$PhotoWordsTableUpdateCompanionBuilder,
          (
            PhotoWordRecord,
            BaseReferences<_$UserDatabase, $PhotoWordsTable, PhotoWordRecord>,
          ),
          PhotoWordRecord,
          PrefetchHooks Function()
        > {
  $$PhotoWordsTableTableManager(_$UserDatabase db, $PhotoWordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PhotoWordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PhotoWordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PhotoWordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> syncId = const Value.absent(),
                Value<String> word = const Value.absent(),
                Value<String> phonetic = const Value.absent(),
                Value<String> meaningZh = const Value.absent(),
                Value<String?> localPhotoFileName = const Value.absent(),
                Value<int> capturedAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PhotoWordsCompanion(
                syncId: syncId,
                word: word,
                phonetic: phonetic,
                meaningZh: meaningZh,
                localPhotoFileName: localPhotoFileName,
                capturedAt: capturedAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                deviceId: deviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String syncId,
                required String word,
                Value<String> phonetic = const Value.absent(),
                Value<String> meaningZh = const Value.absent(),
                Value<String?> localPhotoFileName = const Value.absent(),
                required int capturedAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PhotoWordsCompanion.insert(
                syncId: syncId,
                word: word,
                phonetic: phonetic,
                meaningZh: meaningZh,
                localPhotoFileName: localPhotoFileName,
                capturedAt: capturedAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                deviceId: deviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PhotoWordsTable, PhotoWordRecord>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $PhotoWordsTable,
                    PhotoWordRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PhotoWordsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $PhotoWordsTable,
      PhotoWordRecord,
      $$PhotoWordsTableFilterComposer,
      $$PhotoWordsTableOrderingComposer,
      $$PhotoWordsTableAnnotationComposer,
      $$PhotoWordsTableCreateCompanionBuilder,
      $$PhotoWordsTableUpdateCompanionBuilder,
      (
        PhotoWordRecord,
        BaseReferences<_$UserDatabase, $PhotoWordsTable, PhotoWordRecord>,
      ),
      PhotoWordRecord,
      PrefetchHooks Function()
    >;
typedef $$LocalSyncMetaTableCreateCompanionBuilder =
    LocalSyncMetaCompanion Function({
      required String metaKey,
      required String metaValue,
      Value<int> rowid,
    });
typedef $$LocalSyncMetaTableUpdateCompanionBuilder =
    LocalSyncMetaCompanion Function({
      Value<String> metaKey,
      Value<String> metaValue,
      Value<int> rowid,
    });

class $$LocalSyncMetaTableFilterComposer
    extends Composer<_$UserDatabase, $LocalSyncMetaTable> {
  $$LocalSyncMetaTableFilterComposer({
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

class $$LocalSyncMetaTableOrderingComposer
    extends Composer<_$UserDatabase, $LocalSyncMetaTable> {
  $$LocalSyncMetaTableOrderingComposer({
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

class $$LocalSyncMetaTableAnnotationComposer
    extends Composer<_$UserDatabase, $LocalSyncMetaTable> {
  $$LocalSyncMetaTableAnnotationComposer({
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

class $$LocalSyncMetaTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $LocalSyncMetaTable,
          LocalSyncMetaData,
          $$LocalSyncMetaTableFilterComposer,
          $$LocalSyncMetaTableOrderingComposer,
          $$LocalSyncMetaTableAnnotationComposer,
          $$LocalSyncMetaTableCreateCompanionBuilder,
          $$LocalSyncMetaTableUpdateCompanionBuilder,
          (
            LocalSyncMetaData,
            BaseReferences<
              _$UserDatabase,
              $LocalSyncMetaTable,
              LocalSyncMetaData
            >,
          ),
          LocalSyncMetaData,
          PrefetchHooks Function()
        > {
  $$LocalSyncMetaTableTableManager(_$UserDatabase db, $LocalSyncMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSyncMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSyncMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSyncMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> metaKey = const Value.absent(),
                Value<String> metaValue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalSyncMetaCompanion(
                metaKey: metaKey,
                metaValue: metaValue,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String metaKey,
                required String metaValue,
                Value<int> rowid = const Value.absent(),
              }) => LocalSyncMetaCompanion.insert(
                metaKey: metaKey,
                metaValue: metaValue,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalSyncMetaTable, LocalSyncMetaData>(table),
                  BaseReferences<
                    _$UserDatabase,
                    $LocalSyncMetaTable,
                    LocalSyncMetaData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalSyncMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $LocalSyncMetaTable,
      LocalSyncMetaData,
      $$LocalSyncMetaTableFilterComposer,
      $$LocalSyncMetaTableOrderingComposer,
      $$LocalSyncMetaTableAnnotationComposer,
      $$LocalSyncMetaTableCreateCompanionBuilder,
      $$LocalSyncMetaTableUpdateCompanionBuilder,
      (
        LocalSyncMetaData,
        BaseReferences<_$UserDatabase, $LocalSyncMetaTable, LocalSyncMetaData>,
      ),
      LocalSyncMetaData,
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
  $$UserProfilesTableTableManager get userProfiles =>
      $$UserProfilesTableTableManager(_db, _db.userProfiles);
  $$SentencesTableTableManager get sentences =>
      $$SentencesTableTableManager(_db, _db.sentences);
  $$UserWordProgressTableTableManager get userWordProgress =>
      $$UserWordProgressTableTableManager(_db, _db.userWordProgress);
  $$UserLearningLogsTableTableManager get userLearningLogs =>
      $$UserLearningLogsTableTableManager(_db, _db.userLearningLogs);
  $$UserProgressStatesTableTableManager get userProgressStates =>
      $$UserProgressStatesTableTableManager(_db, _db.userProgressStates);
  $$PhotoWordsTableTableManager get photoWords =>
      $$PhotoWordsTableTableManager(_db, _db.photoWords);
  $$LocalSyncMetaTableTableManager get localSyncMeta =>
      $$LocalSyncMetaTableTableManager(_db, _db.localSyncMeta);
  $$AudioCacheEntriesTableTableManager get audioCacheEntries =>
      $$AudioCacheEntriesTableTableManager(_db, _db.audioCacheEntries);
}
