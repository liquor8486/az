import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 本地配置管理（从磁盘 .env 与移动端本地存储加载，绝不写死 Key、绝不打包进资源）。
class EnvConfig {
  const EnvConfig({
    required this.deepSeekApiKey,
    required this.deepSeekBaseUrl,
    required this.deepSeekModel,
    required this.defaultVoiceUs,
    required this.defaultVoiceUk,
    this.loadedEnvPath,
    this.usingLocalOverride = false,
  });

  final String deepSeekApiKey;
  final String deepSeekBaseUrl;
  final String deepSeekModel;
  final String defaultVoiceUs;
  final String defaultVoiceUk;
  final String? loadedEnvPath;
  final bool usingLocalOverride;

  static const String _prefDeepSeekKey = 'az_local_deepseek_api_key';
  static const String _prefDeepSeekBaseUrl = 'az_local_deepseek_base_url';
  static const String _prefDeepSeekModel = 'az_local_deepseek_model';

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

  static Future<EnvConfig> load() async {
    final envMap = <String, String>{};
    String? foundPath;

    final candidates = <String>[];
    final cwd = Directory.current.path;
    candidates.add(p.join(cwd, '.env'));

    // 向上最多查找 3 级目录（兼容从子目录启动）
    var parent = Directory.current.parent;
    for (var i = 0; i < 3; i++) {
      candidates.add(p.join(parent.path, '.env'));
      if (parent.path == parent.parent.path) break;
      parent = parent.parent;
    }

    // 桌面端打包后的可执行文件同级目录
    try {
      final exeDir = File(Platform.resolvedExecutable).parent.path;
      candidates.add(p.join(exeDir, '.env'));
    } catch (_) {}

    // 应用私有支持目录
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

    // 支持在移动端/设置页本地保存 Key 覆盖（同样只留在设备本地）
    String overrideKey = '';
    String overrideBaseUrl = '';
    String overrideModel = '';
    try {
      final prefs = await SharedPreferences.getInstance();
      overrideKey = (prefs.getString(_prefDeepSeekKey) ?? '').trim();
      overrideBaseUrl = (prefs.getString(_prefDeepSeekBaseUrl) ?? '').trim();
      overrideModel = (prefs.getString(_prefDeepSeekModel) ?? '').trim();
    } catch (_) {}

    final envKey = (envMap['DEEPSEEK_API_KEY'] ?? '').trim();
    final effectiveKey = overrideKey.isNotEmpty ? overrideKey : envKey;

    return EnvConfig(
      deepSeekApiKey: effectiveKey,
      deepSeekBaseUrl: overrideBaseUrl.isNotEmpty
          ? overrideBaseUrl
          : (envMap['DEEPSEEK_BASE_URL'] ?? 'https://api.deepseek.com/v1')
                .trim(),
      deepSeekModel: overrideModel.isNotEmpty
          ? overrideModel
          : (envMap['DEEPSEEK_MODEL'] ?? 'deepseek-chat').trim(),
      defaultVoiceUs: (envMap['EDGE_TTS_DEFAULT_VOICE_US'] ?? 'en-US-JennyNeural')
          .trim(),
      defaultVoiceUk: (envMap['EDGE_TTS_DEFAULT_VOICE_UK'] ?? 'en-GB-SoniaNeural')
          .trim(),
      loadedEnvPath: foundPath,
      usingLocalOverride: overrideKey.isNotEmpty,
    );
  }

  static Future<void> saveLocalOverride({
    required String apiKey,
    String? baseUrl,
    String? model,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final trimmedKey = apiKey.trim();
    if (trimmedKey.isEmpty) {
      await prefs.remove(_prefDeepSeekKey);
    } else {
      await prefs.setString(_prefDeepSeekKey, trimmedKey);
    }
    if (baseUrl != null && baseUrl.trim().isNotEmpty) {
      await prefs.setString(_prefDeepSeekBaseUrl, baseUrl.trim());
    }
    if (model != null && model.trim().isNotEmpty) {
      await prefs.setString(_prefDeepSeekModel, model.trim());
    }
  }

  static Future<void> clearLocalOverride() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefDeepSeekKey);
    await prefs.remove(_prefDeepSeekBaseUrl);
    await prefs.remove(_prefDeepSeekModel);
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
  }) async {
    await EnvConfig.saveLocalOverride(
      apiKey: apiKey,
      baseUrl: baseUrl,
      model: model,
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
