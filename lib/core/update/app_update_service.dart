import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

/// 当前应用版本号（构建时可通过 --dart-define=AZ_APP_VERSION=x.y.z 覆盖）
const String kAzAppVersion = String.fromEnvironment(
  'AZ_APP_VERSION',
  defaultValue: '0.1.0',
);

const String kAzGithubRepo = 'liquor8486/az';
const String kAzReleasesPageUrl = 'https://github.com/$kAzGithubRepo/releases';
const String kAzLatestReleaseApiUrl =
    'https://api.github.com/repos/$kAzGithubRepo/releases/latest';

enum AppUpdatePhase { idle, checking, upToDate, available, error }

class AppUpdateInfo {
  const AppUpdateInfo({
    required this.tagName,
    required this.version,
    required this.title,
    required this.notes,
    required this.releaseUrl,
    required this.downloadUrl,
    this.publishedAt,
  });

  final String tagName;
  final String version;
  final String title;
  final String notes;
  final String releaseUrl;
  final String downloadUrl;
  final DateTime? publishedAt;
}

class AppUpdateState {
  const AppUpdateState({
    required this.phase,
    required this.currentVersion,
    this.latest,
    this.errorMessage,
    this.checkedAt,
  });

  final AppUpdatePhase phase;
  final String currentVersion;
  final AppUpdateInfo? latest;
  final String? errorMessage;
  final DateTime? checkedAt;

  bool get hasUpdate => phase == AppUpdatePhase.available && latest != null;

  AppUpdateState copyWith({
    AppUpdatePhase? phase,
    String? currentVersion,
    AppUpdateInfo? latest,
    String? errorMessage,
    DateTime? checkedAt,
    bool clearError = false,
  }) {
    return AppUpdateState(
      phase: phase ?? this.phase,
      currentVersion: currentVersion ?? this.currentVersion,
      latest: latest ?? this.latest,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      checkedAt: checkedAt ?? this.checkedAt,
    );
  }
}

/// 通过 GitHub Releases API 查询最新版本（只读请求，不上传任何用户数据）。
class AppUpdateService {
  AppUpdateService({this.client});

  final http.Client? client;

  /// 标准化语义版本号（去除前导 v、+build 与 -prerelease 后缀）
  static String normalizeVersion(String raw) {
    var cleaned = raw.trim();
    if (cleaned.startsWith('v') || cleaned.startsWith('V')) {
      cleaned = cleaned.substring(1);
    }
    final plusIdx = cleaned.indexOf('+');
    if (plusIdx >= 0) cleaned = cleaned.substring(0, plusIdx);
    final dashIdx = cleaned.indexOf('-');
    if (dashIdx >= 0) cleaned = cleaned.substring(0, dashIdx);
    return cleaned.trim();
  }

  /// 比较两个语义版本号：a > b 返回正数，a == b 返回 0，a < b 返回负数
  static int compareSemver(String a, String b) {
    final pa = normalizeVersion(a)
        .split('.')
        .map((s) => int.tryParse(s) ?? 0)
        .toList();
    final pb = normalizeVersion(b)
        .split('.')
        .map((s) => int.tryParse(s) ?? 0)
        .toList();
    final maxLen = pa.length > pb.length ? pa.length : pb.length;
    for (var i = 0; i < maxLen; i++) {
      final va = i < pa.length ? pa[i] : 0;
      final vb = i < pb.length ? pb[i] : 0;
      if (va != vb) return va.compareTo(vb);
    }
    return 0;
  }

  /// 解析 GitHub `/releases/latest` JSON，并按当前平台挑选最合适的安装包直链
  static AppUpdateInfo? parseLatestReleaseJson(
    String jsonBody, {
    required bool isWindows,
    required bool isAndroid,
  }) {
    final decoded = jsonDecode(jsonBody);
    if (decoded is! Map<String, dynamic>) return null;
    if (decoded['draft'] == true || decoded['prerelease'] == true) {
      return null;
    }

    final tagName = (decoded['tag_name'] as String? ?? '').trim();
    final version = normalizeVersion(tagName);
    if (version.isEmpty) return null;

    final title = (decoded['name'] as String? ?? tagName).trim();
    final notes = (decoded['body'] as String? ?? '').trim();
    final releaseUrl =
        (decoded['html_url'] as String? ?? kAzReleasesPageUrl).trim();
    final publishedRaw = decoded['published_at'] as String?;
    final publishedAt =
        publishedRaw != null ? DateTime.tryParse(publishedRaw)?.toLocal() : null;

    String downloadUrl = releaseUrl;
    final assets = decoded['assets'];
    if (assets is List) {
      String? preferredUrl;
      String? fallbackUrl;
      for (final rawAsset in assets) {
        if (rawAsset is! Map<String, dynamic>) continue;
        final name = (rawAsset['name'] as String? ?? '').trim();
        final url = (rawAsset['browser_download_url'] as String? ?? '').trim();
        if (name.isEmpty || url.isEmpty) continue;

        if (isWindows) {
          if (name.toLowerCase() == 'az-setup-x64.exe') {
            preferredUrl = url;
          } else if (name.toLowerCase() == 'az-windows-x64.zip') {
            fallbackUrl ??= url;
          }
        } else if (isAndroid) {
          if (name.toLowerCase().endsWith('.apk')) {
            preferredUrl = url;
          }
        }
      }
      downloadUrl = preferredUrl ?? fallbackUrl ?? releaseUrl;
    }

    return AppUpdateInfo(
      tagName: tagName,
      version: version,
      title: title.isEmpty ? tagName : title,
      notes: notes,
      releaseUrl: releaseUrl,
      downloadUrl: downloadUrl,
      publishedAt: publishedAt,
    );
  }

  Future<AppUpdateInfo?> fetchLatestRelease({
    String apiUrl = kAzLatestReleaseApiUrl,
    bool? isWindowsOverride,
    bool? isAndroidOverride,
  }) async {
    final ownsClient = this.client == null;
    final client = this.client ?? http.Client();
    try {
      final resp = await client
          .get(
            Uri.parse(apiUrl),
            headers: const {
              'Accept': 'application/vnd.github+json',
              'User-Agent': 'AZ-English-Learning/$kAzAppVersion',
            },
          )
          .timeout(const Duration(seconds: 8));
      if (resp.statusCode != 200) {
        throw HttpException('GitHub API HTTP ${resp.statusCode}');
      }
      return parseLatestReleaseJson(
        resp.body,
        isWindows: isWindowsOverride ?? Platform.isWindows,
        isAndroid: isAndroidOverride ?? Platform.isAndroid,
      );
    } finally {
      if (ownsClient) {
        client.close();
      }
    }
  }

  /// 在桌面端直接调用系统默认浏览器打开链接（移动端返回 false 交由 UI 复制链接）
  static Future<bool> openExternalUrl(String url) async {
    try {
      if (Platform.isWindows) {
        await Process.start('cmd', ['/c', 'start', '', url], runInShell: false);
        return true;
      }
      if (Platform.isMacOS) {
        await Process.start('open', [url]);
        return true;
      }
      if (Platform.isLinux) {
        await Process.start('xdg-open', [url]);
        return true;
      }
    } catch (_) {}
    return false;
  }
}

class AppUpdateNotifier extends Notifier<AppUpdateState> {
  @override
  AppUpdateState build() {
    return const AppUpdateState(
      phase: AppUpdatePhase.idle,
      currentVersion: kAzAppVersion,
    );
  }

  Future<void> checkForUpdates({bool silent = false}) async {
    if (state.phase == AppUpdatePhase.checking) return;
    if (!silent) {
      state = state.copyWith(
        phase: AppUpdatePhase.checking,
        clearError: true,
      );
    }

    try {
      final service = ref.read(appUpdateServiceProvider);
      final latest = await service.fetchLatestRelease();
      final now = DateTime.now();

      if (latest == null) {
        state = state.copyWith(
          phase: AppUpdatePhase.upToDate,
          checkedAt: now,
          clearError: true,
        );
        return;
      }

      final hasNewer =
          AppUpdateService.compareSemver(latest.version, state.currentVersion) >
          0;
      state = state.copyWith(
        phase: hasNewer ? AppUpdatePhase.available : AppUpdatePhase.upToDate,
        latest: latest,
        checkedAt: now,
        clearError: true,
      );
    } catch (e) {
      if (silent) {
        // 启动静默检查失败时不打扰用户
        if (state.phase == AppUpdatePhase.checking) {
          state = state.copyWith(phase: AppUpdatePhase.idle, clearError: true);
        }
        return;
      }
      state = state.copyWith(
        phase: AppUpdatePhase.error,
        errorMessage: '检查更新失败，请检查网络连接后重试',
        checkedAt: DateTime.now(),
      );
    }
  }
}

final appUpdateServiceProvider = Provider<AppUpdateService>(
  (ref) => AppUpdateService(),
);

final appUpdateProvider = NotifierProvider<AppUpdateNotifier, AppUpdateState>(
  AppUpdateNotifier.new,
);
