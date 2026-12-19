import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 本地配置管理（从用户可写 .env 与移动端本地存储加载，绝不写死 Key、绝不打包进资源）。
class EnvConfig {
  const EnvConfig({
    required this.deepSeekApiKey,
    required this.deepSeekBaseUrl,
    required this.deepSeekModel,
    this.deepSeekVisionModel = defaultDeepSeekVisionModel,
    required this.defaultVoiceUs,
    required this.defaultVoiceUk,
    this.loadedEnvPath,
    this.userEnvPath,
    this.usingLocalOverride = false,
  });

  /// 默认 AI 接口配置（火山方舟 OpenAI 兼容接口，支持文本与视觉识词）
  static const String defaultBaseUrl =
      'https://ark.cn-beijing.volces.com/api/v3';
  static const String defaultTextModel = 'doubao-seed-2-1-turbo-260628';
  static const String defaultDeepSeekVisionModel =
      'doubao-seed-2-1-turbo-260628';

  final String deepSeekApiKey;
  final String deepSeekBaseUrl;
  final String deepSeekModel;
  final String deepSeekVisionModel;
  final String defaultVoiceUs;
  final String defaultVoiceUk;

  /// 实际读取到的 .env 文件路径（若存在）
  final String? loadedEnvPath;

  /// Windows 下默认用户可写配置路径（例如 %APPDATA%\AZ\.env）
  final String? userEnvPath;

  /// 是否存在用户在应用内保存的本机配置（Windows 为 %APPDATA%\AZ\.env 或旧版 prefs；Android 为本机 prefs）
  final bool usingLocalOverride;

  static const String _prefDeepSeekKey = 'az_local_deepseek_api_key';
  static const String _prefDeepSeekBaseUrl = 'az_local_deepseek_base_url';
  static const String _prefDeepSeekModel = 'az_local_deepseek_model';
  static const String _prefDeepSeekVisionModel =
      'az_local_deepseek_vision_model';

  bool get hasDeepSeekApiKey {
    final trimmed = deepSeekApiKey.trim();
    return trimmed.isNotEmpty &&
        !trimmed.startsWith('your_') &&
        trimmed != 'sk-xxx';
  }

  /// 脱敏展示（仅显示首尾几位，绝不在 UI 或日志中暴露明文 Key）
  String get maskedApiKey {
    final key = deepSeekApiKey.trim();
    if (!hasDeepSeekApiKey) return '未配置';
    if (key.length <= 8) return '****';
    return '${key.substring(0, 4)}****${key.substring(key.length - 4)}';
  }

  /// 解析 Windows 用户可写配置路径：%APPDATA%\AZ\.env
  static String? resolveWindowsUserEnvPath({Map<String, String>? environment}) {
    final env = environment ?? Platform.environment;
    final appData = (env['APPDATA'] ?? '').trim();
    if (appData.isEmpty) return null;
    return p.windows.join(appData, 'AZ', '.env');
  }

  /// 解析当前平台用于写入 .env 的用户可写路径（Windows 返回 %APPDATA%\AZ\.env）
  static Future<String?> resolveWritableUserEnvPath() async {
    if (!Platform.isWindows) return null;
    final fromAppData = resolveWindowsUserEnvPath();
    if (fromAppData != null) return fromAppData;
    try {
      final supportDir = await getApplicationSupportDirectory();
      return p.join(supportDir.path, '.env');
    } catch (_) {
      return null;
    }
  }

  static Future<EnvConfig> load() async {
    final envMap = <String, String>{};
    String? foundPath;
    final userEnvPath = await resolveWritableUserEnvPath();

    final candidates = <String>[];

    // 1. Windows 安装版/便携版统一优先读取用户可写目录 %APPDATA%\AZ\.env
    if (userEnvPath != null) {
      candidates.add(userEnvPath);
    }

    // 2. 开发调试与源码目录（当前目录及向上最多 3 级）
    final cwd = Directory.current.path;
    candidates.add(p.join(cwd, '.env'));

    var parent = Directory.current.parent;
    for (var i = 0; i < 3; i++) {
      candidates.add(p.join(parent.path, '.env'));
      if (parent.path == parent.parent.path) break;
      parent = parent.parent;
    }

    // 3. 便携版兼容：可执行文件同级目录
    try {
      final exeDir = File(Platform.resolvedExecutable).parent.path;
      candidates.add(p.join(exeDir, '.env'));
    } catch (_) {}

    // 4. 应用私有支持目录兜底
    try {
      final supportDir = await getApplicationSupportDirectory();
      candidates.add(p.join(supportDir.path, '.env'));
    } catch (_) {}

    for (final candidate in candidates.toSet()) {
      final file = File(candidate);
      if (file.existsSync()) {
        foundPath = file.path;
        envMap.addAll(parseDotEnv(await file.readAsString()));
        break;
      }
    }

    // 移动端（及旧版桌面端）通过本机 SharedPreferences 保存的覆盖配置（绝不同步）
    String overrideKey = '';
    String overrideBaseUrl = '';
    String overrideModel = '';
    String overrideVisionModel = '';
    try {
      final prefs = await SharedPreferences.getInstance();
      overrideKey = (prefs.getString(_prefDeepSeekKey) ?? '').trim();
      overrideBaseUrl = (prefs.getString(_prefDeepSeekBaseUrl) ?? '').trim();
      overrideModel = (prefs.getString(_prefDeepSeekModel) ?? '').trim();
      overrideVisionModel =
          (prefs.getString(_prefDeepSeekVisionModel) ?? '').trim();
    } catch (_) {}

    final envKey = (envMap['DEEPSEEK_API_KEY'] ?? '').trim();
    final effectiveKey = overrideKey.isNotEmpty ? overrideKey : envKey;

    final hasUserEnvKey =
        userEnvPath != null &&
        foundPath != null &&
        p.equals(foundPath, userEnvPath) &&
        envKey.isNotEmpty;

    final envVisionModel = (envMap['DEEPSEEK_VISION_MODEL'] ?? '').trim();

    return EnvConfig(
      deepSeekApiKey: effectiveKey,
      deepSeekBaseUrl: overrideBaseUrl.isNotEmpty
          ? overrideBaseUrl
          : (envMap['DEEPSEEK_BASE_URL'] ?? defaultBaseUrl).trim(),
      deepSeekModel: overrideModel.isNotEmpty
          ? overrideModel
          : (envMap['DEEPSEEK_MODEL'] ?? defaultTextModel).trim(),
      deepSeekVisionModel: overrideVisionModel.isNotEmpty
          ? overrideVisionModel
          : (envVisionModel.isNotEmpty
                ? envVisionModel
                : defaultDeepSeekVisionModel),
      defaultVoiceUs: (envMap['EDGE_TTS_DEFAULT_VOICE_US'] ?? 'en-US-JennyNeural')
          .trim(),
      defaultVoiceUk: (envMap['EDGE_TTS_DEFAULT_VOICE_UK'] ?? 'en-GB-SoniaNeural')
          .trim(),
      loadedEnvPath: foundPath,
      userEnvPath: userEnvPath,
      usingLocalOverride: overrideKey.isNotEmpty || hasUserEnvKey,
    );
  }

  /// 将 DeepSeek 配置保存到本机：
  /// - Windows：写入用户可写文件 %APPDATA%\AZ\.env（保留文件中其他配置项），并清理旧 prefs 覆盖
  /// - Android / 其他平台：写入本机 SharedPreferences
  static Future<void> saveLocalOverride({
    required String apiKey,
    String? baseUrl,
    String? model,
    String? visionModel,
  }) async {
    final trimmedKey = apiKey.trim();
    final trimmedBaseUrl = (baseUrl ?? '').trim();
    final trimmedModel = (model ?? '').trim();
    final trimmedVisionModel = (visionModel ?? '').trim();

    final userEnvPath = await resolveWritableUserEnvPath();
    if (userEnvPath != null) {
      await upsertDotEnvFile(
        filePath: userEnvPath,
        updates: {
          if (trimmedKey.isNotEmpty) 'DEEPSEEK_API_KEY': trimmedKey,
          if (trimmedBaseUrl.isNotEmpty) 'DEEPSEEK_BASE_URL': trimmedBaseUrl,
          if (trimmedModel.isNotEmpty) 'DEEPSEEK_MODEL': trimmedModel,
          if (trimmedVisionModel.isNotEmpty)
            'DEEPSEEK_VISION_MODEL': trimmedVisionModel,
        },
      );
      // 统一以 %APPDATA%\AZ\.env 为 Windows 端单一可信源，清理可能残留的旧 prefs 覆盖
      await _clearSharedPrefsOverride();
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    if (trimmedKey.isNotEmpty) {
      await prefs.setString(_prefDeepSeekKey, trimmedKey);
    }
    if (trimmedBaseUrl.isNotEmpty) {
      await prefs.setString(_prefDeepSeekBaseUrl, trimmedBaseUrl);
    }
    if (trimmedModel.isNotEmpty) {
      await prefs.setString(_prefDeepSeekModel, trimmedModel);
    }
    if (trimmedVisionModel.isNotEmpty) {
      await prefs.setString(_prefDeepSeekVisionModel, trimmedVisionModel);
    }
  }

  static Future<void> clearLocalOverride() async {
    final userEnvPath = await resolveWritableUserEnvPath();
    if (userEnvPath != null) {
      await upsertDotEnvFile(
        filePath: userEnvPath,
        updates: const {
          'DEEPSEEK_API_KEY': null,
          'DEEPSEEK_BASE_URL': null,
          'DEEPSEEK_MODEL': null,
          'DEEPSEEK_VISION_MODEL': null,
        },
        deleteIfEmpty: true,
      );
    }
    await _clearSharedPrefsOverride();
  }

  static Future<void> _clearSharedPrefsOverride() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefDeepSeekKey);
      await prefs.remove(_prefDeepSeekBaseUrl);
      await prefs.remove(_prefDeepSeekModel);
      await prefs.remove(_prefDeepSeekVisionModel);
    } catch (_) {}
  }

  /// 合并写入指定路径的 .env 文件（updates 值为 null 表示移除该键；保留其他已有键）
  static Future<void> upsertDotEnvFile({
    required String filePath,
    required Map<String, String?> updates,
    bool deleteIfEmpty = false,
  }) async {
    final file = File(filePath);
    final merged = <String, String>{};
    if (file.existsSync()) {
      merged.addAll(parseDotEnv(await file.readAsString()));
    }
    for (final entry in updates.entries) {
      final val = entry.value?.trim();
      if (val == null || val.isEmpty) {
        merged.remove(entry.key);
      } else {
        merged[entry.key] = val;
      }
    }
    if (merged.isEmpty && deleteIfEmpty) {
      if (file.existsSync()) {
        await file.delete();
      }
      return;
    }
    await file.parent.create(recursive: true);
    await file.writeAsString(serializeDotEnv(merged));
  }

  /// 序列化为标准 .env 文本
  static String serializeDotEnv(Map<String, String> values) {
    final buffer = StringBuffer()
      ..writeln('# AZ local configuration (stored only on this machine; never synced)')
      ..writeln();
    for (final entry in values.entries) {
      final raw = entry.value;
      final needsQuote = raw.contains(' ') || raw.contains('#') || raw.contains('=');
      final encoded = needsQuote ? '"${raw.replaceAll('"', '\\"')}"' : raw;
      buffer.writeln('${entry.key}=$encoded');
    }
    return buffer.toString();
  }

  /// 解析标准 .env 文本（忽略注释与空行，支持去引号）
  static Map<String, String> parseDotEnv(String content) {
    final result = <String, String>{};
    for (final rawLine in content.split('\n')) {
      final line = rawLine.trim();
      if (line.isEmpty || line.startsWith('#')) continue;
      final idx = line.indexOf('=');
      if (idx <= 0) continue;
      final key = line.substring(0, idx).trim();
      var value = line.substring(idx + 1).trim();
      if ((value.startsWith('"') && value.endsWith('"')) ||
          (value.startsWith("'") && value.endsWith("'"))) {
        if (value.length >= 2) {
          value = value.substring(1, value.length - 1);
        }
      }
      result[key] = value;
    }
    return result;
  }
}

class EnvConfigNotifier extends AsyncNotifier<EnvConfig> {
  @override
  Future<EnvConfig> build() => EnvConfig.load();

  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(EnvConfig.load);
  }

  Future<void> saveOverride({
    required String apiKey,
    String? baseUrl,
    String? model,
    String? visionModel,
  }) async {
    await EnvConfig.saveLocalOverride(
      apiKey: apiKey,
      baseUrl: baseUrl,
      model: model,
      visionModel: visionModel,
    );
    await reload();
  }

  Future<void> clearOverride() async {
    await EnvConfig.clearLocalOverride();
    await reload();
  }
}

final envConfigProvider = AsyncNotifierProvider<EnvConfigNotifier, EnvConfig>(
  EnvConfigNotifier.new,
);
