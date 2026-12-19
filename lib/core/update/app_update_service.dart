import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String kAzGithubRepo = 'liquor8486/az';
const String kAzReleasesPageUrl = 'https://github.com/$kAzGithubRepo/releases';
const String kAzLatestReleaseRedirectUrl = '$kAzReleasesPageUrl/latest';
const String kAzLatestReleaseApiUrl =
    'https://api.github.com/repos/$kAzGithubRepo/releases/latest';

typedef AppVersionLoader =
    Future<({String version, String buildNumber})> Function();
typedef InstallerLauncher =
    Future<InstallerLaunchOutcome> Function(String filePath);
typedef StagingDirResolver = Future<Directory> Function(String version);

enum InstallerLaunchOutcome { launched, permissionRequested }

enum AppUpdatePhase {
  idle,
  checking,
  upToDate,
  available,
  downloading,
  verifying,
  installerLaunched,
  permissionRequired,
  error,
}

class UpdateCancelledException implements Exception {
  const UpdateCancelledException();

  @override
  String toString() => '已取消更新下载';
}

class UpdateDownloadException implements Exception {
  const UpdateDownloadException(this.message);
  final String message;

  @override
  String toString() => message;
}

class UpdateChecksumException implements Exception {
  const UpdateChecksumException(this.message);
  final String message;

  @override
  String toString() => message;
}

class UpdateInstallLaunchException implements Exception {
  const UpdateInstallLaunchException(this.message);
  final String message;

  @override
  String toString() => message;
}

class AppUpdateCancelToken {
  bool _cancelled = false;
  void Function()? _onCancel;

  bool get isCancelled => _cancelled;

  void attachOnCancel(void Function() callback) {
    _onCancel = callback;
    if (_cancelled) {
      callback();
    }
  }

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    _onCancel?.call();
  }
}

class VerifiedUpdatePackage {
  const VerifiedUpdatePackage({
    required this.filePath,
    required this.sha256,
    required this.sizeBytes,
  });

  final String filePath;
  final String sha256;
  final int sizeBytes;
}

class AppUpdateInfo {
  const AppUpdateInfo({
    required this.tagName,
    required this.version,
    required this.title,
    required this.notes,
    required this.releaseUrl,
    required this.downloadUrl,
    required this.assetName,
    this.assetSizeBytes,
    this.checksumUrl,
    this.publishedAt,
  });

  final String tagName;
  final String version;
  final String title;
  final String notes;
  final String releaseUrl;
  final String downloadUrl;
  final String assetName;
  final int? assetSizeBytes;
  final String? checksumUrl;
  final DateTime? publishedAt;

  bool get hasDirectInstallerAsset =>
      downloadUrl.isNotEmpty && assetName.isNotEmpty;
}

class AppUpdateState {
  const AppUpdateState({
    required this.phase,
    required this.currentVersion,
    this.currentBuildNumber = '',
    this.autoCheckOnStartup = true,
    this.latest,
    this.checkedAt,
    this.downloadedBytes = 0,
    this.totalBytes = 0,
    this.downloadedFilePath,
    this.verifiedSha256,
    this.statusMessage,
    this.errorMessage,
  });

  final AppUpdatePhase phase;
  final String currentVersion;
  final String currentBuildNumber;
  final bool autoCheckOnStartup;
  final AppUpdateInfo? latest;
  final DateTime? checkedAt;
  final int downloadedBytes;
  final int totalBytes;
  final String? downloadedFilePath;
  final String? verifiedSha256;
  final String? statusMessage;
  final String? errorMessage;

  bool get hasUpdate =>
      latest != null &&
      currentVersion.isNotEmpty &&
      AppUpdateService.compareSemver(latest!.version, currentVersion) > 0;

  double? get downloadProgress {
    if (totalBytes <= 0) return null;
    return (downloadedBytes / totalBytes).clamp(0.0, 1.0);
  }

  AppUpdateState copyWith({
    AppUpdatePhase? phase,
    String? currentVersion,
    String? currentBuildNumber,
    bool? autoCheckOnStartup,
    AppUpdateInfo? latest,
    DateTime? checkedAt,
    int? downloadedBytes,
    int? totalBytes,
    String? downloadedFilePath,
    String? verifiedSha256,
    String? statusMessage,
    String? errorMessage,
    bool clearError = false,
    bool clearStatus = false,
  }) {
    return AppUpdateState(
      phase: phase ?? this.phase,
      currentVersion: currentVersion ?? this.currentVersion,
      currentBuildNumber: currentBuildNumber ?? this.currentBuildNumber,
      autoCheckOnStartup: autoCheckOnStartup ?? this.autoCheckOnStartup,
      latest: latest ?? this.latest,
      checkedAt: checkedAt ?? this.checkedAt,
      downloadedBytes: downloadedBytes ?? this.downloadedBytes,
      totalBytes: totalBytes ?? this.totalBytes,
      downloadedFilePath: downloadedFilePath ?? this.downloadedFilePath,
      verifiedSha256: verifiedSha256 ?? this.verifiedSha256,
      statusMessage: clearStatus ? null : (statusMessage ?? this.statusMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// 应用内更新服务：
/// 1. 从平台包元数据（PackageInfo）动态读取真实版本号
/// 2. 查询 GitHub Releases 最新正式版（忽略 draft / prerelease）
/// 3. 流式下载对应平台安装包（Windows: AZ-Setup-x64.exe / Android: AZ-android.apk）并支持取消
/// 4. 下载该版本 SHA256SUMS.txt 严格核对文件 SHA-256，通过后自动拉起安装程序
class AppUpdateService {
  AppUpdateService({
    this.client,
    AppVersionLoader? versionLoader,
    InstallerLauncher? installerLauncher,
    StagingDirResolver? stagingDirResolver,
  }) : _versionLoader = versionLoader ?? defaultVersionLoader,
       _installerLauncher = installerLauncher ?? defaultInstallerLauncher,
       _stagingDirResolver = stagingDirResolver ?? defaultStagingDirResolver;

  static const MethodChannel _androidUpdaterChannel = MethodChannel(
    'az/updater',
  );

  final http.Client? client;
  final AppVersionLoader _versionLoader;
  final InstallerLauncher _installerLauncher;
  final StagingDirResolver _stagingDirResolver;

  static Future<({String version, String buildNumber})>
  defaultVersionLoader() async {
    final info = await PackageInfo.fromPlatform();
    final rawVer = info.version.trim();
    var buildNum = info.buildNumber.trim();
    if (buildNum.isEmpty && rawVer.contains('+')) {
      buildNum = rawVer.split('+').last.trim();
    }
    return (version: normalizeVersion(rawVer), buildNumber: buildNum);
  }

  static Future<Directory> defaultStagingDirResolver(String version) async {
    final baseDir = Platform.isWindows
        ? Directory.systemTemp
        : await getTemporaryDirectory();
    final dir = Directory(p.join(baseDir.path, 'az_updates', version));
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return dir;
  }

  static Future<InstallerLaunchOutcome> defaultInstallerLauncher(
    String filePath,
  ) async {
    final file = File(filePath);
    if (!file.existsSync()) {
      throw UpdateInstallLaunchException('安装包文件不存在：$filePath');
    }
    try {
      if (Platform.isWindows) {
        await Process.start(
          filePath,
          const [],
          mode: ProcessStartMode.detached,
        );
        return InstallerLaunchOutcome.launched;
      }
      if (Platform.isAndroid) {
        final status = await _androidUpdaterChannel.invokeMethod<String>(
          'installApk',
          {'filePath': filePath},
        );
        if (status == 'permission_requested') {
          return InstallerLaunchOutcome.permissionRequested;
        }
        return InstallerLaunchOutcome.launched;
      }
      throw const UpdateInstallLaunchException('当前平台暂不支持自动拉起安装程序');
    } catch (e) {
      if (e is UpdateInstallLaunchException) rethrow;
      throw UpdateInstallLaunchException('拉起安装程序失败：$e');
    }
  }

  Future<({String version, String buildNumber})> loadInstalledVersion() {
    return _versionLoader();
  }

  Future<InstallerLaunchOutcome> launchInstaller(String filePath) {
    return _installerLauncher(filePath);
  }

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

  /// 解析 SHA256SUMS.txt（支持 `<hex>  <filename>` 或 `<hex> *<filename>`）
  static Map<String, String> parseSha256Sums(String content) {
    final map = <String, String>{};
    final lineRegex = RegExp(r'^([a-fA-F0-9]{64})\s+\*?(.+)$');
    for (final rawLine in content.split(RegExp(r'\r?\n'))) {
      final line = rawLine.trim();
      if (line.isEmpty || line.startsWith('#')) continue;
      final m = lineRegex.firstMatch(line);
      if (m != null) {
        final hash = m.group(1)!.toLowerCase();
        final fileName = p.basename(m.group(2)!.trim()).toLowerCase();
        map[fileName] = hash;
      }
    }
    return map;
  }

  /// 流式计算本地文件 SHA-256（避免大体积 APK 占用过多内存）
  static Future<String> computeFileSha256(File file) async {
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString().toLowerCase();
  }

  /// 解析 GitHub `/releases/latest` JSON，提取平台安装包与 SHA256SUMS.txt 直链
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
    final publishedAt = publishedRaw != null
        ? DateTime.tryParse(publishedRaw)?.toLocal()
        : null;

    String installerUrl = '';
    String installerName = '';
    int? installerSize;
    String? checksumUrl;

    final assets = decoded['assets'];
    if (assets is List) {
      String? fallbackApkUrl;
      String? fallbackApkName;
      int? fallbackApkSize;

      for (final rawAsset in assets) {
        if (rawAsset is! Map<String, dynamic>) continue;
        final name = (rawAsset['name'] as String? ?? '').trim();
        final url = (rawAsset['browser_download_url'] as String? ?? '').trim();
        final size = (rawAsset['size'] as num?)?.toInt();
        if (name.isEmpty || url.isEmpty) continue;

        final lower = name.toLowerCase();
        if (lower == 'sha256sums.txt') {
          checksumUrl = url;
          continue;
        }

        if (isWindows && lower == 'az-setup-x64.exe') {
          installerUrl = url;
          installerName = name;
          installerSize = size;
        } else if (isAndroid) {
          if (lower == 'az-android.apk') {
            installerUrl = url;
            installerName = name;
            installerSize = size;
          } else if (lower.endsWith('.apk') && fallbackApkUrl == null) {
            fallbackApkUrl = url;
            fallbackApkName = name;
            fallbackApkSize = size;
          }
        }
      }

      if (isAndroid && installerUrl.isEmpty && fallbackApkUrl != null) {
        installerUrl = fallbackApkUrl;
        installerName = fallbackApkName!;
        installerSize = fallbackApkSize;
      }
    }

    return AppUpdateInfo(
      tagName: tagName,
      version: version,
      title: title.isEmpty ? tagName : title,
      notes: notes,
      releaseUrl: releaseUrl,
      downloadUrl: installerUrl,
      assetName: installerName,
      assetSizeBytes: installerSize,
      checksumUrl: checksumUrl,
      publishedAt: publishedAt,
    );
  }

  /// 当 GitHub REST API 触发匿名共享 IP 限流 (HTTP 403/429) 时，
  /// 从零限流的 `/releases/latest` 302 Location 头解析最新正式版标签与标准资产直链
  static AppUpdateInfo? parseLatestRedirectLocation(
    String? locationHeader, {
    required bool isWindows,
    required bool isAndroid,
  }) {
    if (locationHeader == null || locationHeader.trim().isEmpty) return null;
    final match = RegExp(r'/releases/tag/([^/?#]+)').firstMatch(locationHeader);
    if (match == null) return null;

    final tagName = Uri.decodeComponent(match.group(1)!).trim();
    if (tagName.contains('-')) {
      // 防御性忽略任何带预发布后缀的标签
      return null;
    }
    final version = normalizeVersion(tagName);
    if (version.isEmpty) return null;

    final assetName = isWindows
        ? 'AZ-Setup-x64.exe'
        : (isAndroid ? 'AZ-android.apk' : '');
    final downloadUrl = assetName.isNotEmpty
        ? '$kAzReleasesPageUrl/download/$tagName/$assetName'
        : '';

    return AppUpdateInfo(
      tagName: tagName,
      version: version,
      title: 'AZ $tagName 正式版',
      notes: '点击「下载更新」将在应用内下载安装包并自动核对 SHA256SUMS.txt 完成安装。',
      releaseUrl: '$kAzReleasesPageUrl/tag/$tagName',
      downloadUrl: downloadUrl,
      assetName: assetName,
      checksumUrl: '$kAzReleasesPageUrl/download/$tagName/SHA256SUMS.txt',
    );
  }

  Future<AppUpdateInfo?> fetchLatestRelease({
    String apiUrl = kAzLatestReleaseApiUrl,
    String redirectUrl = kAzLatestReleaseRedirectUrl,
    String currentVersion = '',
    bool? isWindowsOverride,
    bool? isAndroidOverride,
  }) async {
    final isWin = isWindowsOverride ?? Platform.isWindows;
    final isAnd = isAndroidOverride ?? Platform.isAndroid;
    final ownsClient = client == null;
    final activeClient = client ?? http.Client();
    final uaVer = currentVersion.isEmpty ? 'unknown' : currentVersion;
    try {
      try {
        final resp = await activeClient
            .get(
              Uri.parse(apiUrl),
              headers: {
                'Accept': 'application/vnd.github+json',
                'User-Agent': 'AZ-English-Learning/$uaVer',
              },
            )
            .timeout(const Duration(seconds: 8));
        if (resp.statusCode == 200) {
          return parseLatestReleaseJson(
            resp.body,
            isWindows: isWin,
            isAndroid: isAnd,
          );
        }
        // 非限流状态（如 404 尚无 Release）若不是 403/429/5xx，仍尝试走一次 Web 302 兜底确认
      } catch (_) {
        // API 超时或连接重置时自动降级到零限流的 /releases/latest 302 探测
      }

      final req = http.Request('GET', Uri.parse(redirectUrl))
        ..followRedirects = false
        ..headers['User-Agent'] = 'AZ-English-Learning/$uaVer';
      final streamed = await activeClient
          .send(req)
          .timeout(const Duration(seconds: 10));
      // Drain stream cleanly
      await streamed.stream.drain<void>();

      if (streamed.statusCode >= 300 && streamed.statusCode < 400) {
        final loc = streamed.headers['location'];
        return parseLatestRedirectLocation(
          loc,
          isWindows: isWin,
          isAndroid: isAnd,
        );
      }
      throw HttpException(
        'GitHub Releases 查询失败 (HTTP ${streamed.statusCode})',
      );
    } finally {
      if (ownsClient) {
        activeClient.close();
      }
    }
  }

  /// 流式下载安装包 -> 拉取 Release SHA256SUMS.txt -> 校验文件 SHA-256
  Future<VerifiedUpdatePackage> downloadAndVerifyInstaller({
    required AppUpdateInfo info,
    required AppUpdateCancelToken cancelToken,
    required void Function(int receivedBytes, int totalBytes) onProgress,
    void Function()? onVerifying,
  }) async {
    if (!info.hasDirectInstallerAsset) {
      throw const UpdateDownloadException('未在该发行版资产中找到当前平台的安装包');
    }
    if (info.checksumUrl == null || info.checksumUrl!.isEmpty) {
      throw const UpdateChecksumException(
        '该发行版缺少 SHA256SUMS.txt 校验清单，出于安全原因已中止更新',
      );
    }

    final stagingDir = await _stagingDirResolver(info.version);
    final partFile = File(p.join(stagingDir.path, '${info.assetName}.part'));
    final finalFile = File(p.join(stagingDir.path, info.assetName));

    if (partFile.existsSync()) {
      partFile.deleteSync();
    }

    final ownsClient = client == null;
    final activeClient = client ?? http.Client();
    IOSink? sink;
    cancelToken.attachOnCancel(() {
      if (ownsClient) {
        activeClient.close();
      }
    });

    var received = 0;
    try {
      final request = http.Request('GET', Uri.parse(info.downloadUrl));
      request.headers['User-Agent'] = 'AZ-English-Learning-Updater';
      final response = await activeClient
          .send(request)
          .timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        throw UpdateDownloadException(
          '安装包下载失败（HTTP ${response.statusCode}）',
        );
      }

      final total =
          (response.contentLength != null && response.contentLength! > 0)
          ? response.contentLength!
          : (info.assetSizeBytes ?? 0);

      sink = partFile.openWrite();
      onProgress(0, total);

      await for (final chunk in response.stream) {
        if (cancelToken.isCancelled) {
          throw const UpdateCancelledException();
        }
        sink.add(chunk);
        received += chunk.length;
        onProgress(received, total);
      }

      await sink.flush();
      await sink.close();
      sink = null;

      if (cancelToken.isCancelled) {
        throw const UpdateCancelledException();
      }
      if (received <= 0) {
        throw const UpdateDownloadException('下载得到的安装包为空文件');
      }

      // 阶段二：拉取 SHA256SUMS.txt 并严格比对 SHA-256
      onVerifying?.call();
      final sumsResp = await activeClient
          .get(
            Uri.parse(info.checksumUrl!),
            headers: const {'User-Agent': 'AZ-English-Learning-Updater'},
          )
          .timeout(const Duration(seconds: 12));

      if (sumsResp.statusCode != 200) {
        throw UpdateChecksumException(
          '无法获取 SHA256SUMS.txt 校验文件（HTTP ${sumsResp.statusCode}）',
        );
      }

      final sumsMap = parseSha256Sums(sumsResp.body);
      final expectedHash = sumsMap[info.assetName.toLowerCase()];
      if (expectedHash == null || expectedHash.isEmpty) {
        throw UpdateChecksumException(
          'SHA256SUMS.txt 中缺少 ${info.assetName} 的校验条目',
        );
      }

      final actualHash = await computeFileSha256(partFile);
      if (actualHash != expectedHash) {
        throw UpdateChecksumException(
          'SHA-256 校验失败（期望 ${expectedHash.substring(0, 12)}…，实际 ${actualHash.substring(0, 12)}…），已清除异常文件',
        );
      }

      if (finalFile.existsSync()) {
        finalFile.deleteSync();
      }
      await partFile.rename(finalFile.path);

      return VerifiedUpdatePackage(
        filePath: finalFile.path,
        sha256: actualHash,
        sizeBytes: received,
      );
    } catch (e) {
      try {
        await sink?.close();
      } catch (_) {}
      if (partFile.existsSync()) {
        try {
          partFile.deleteSync();
        } catch (_) {}
      }
      if (cancelToken.isCancelled || e is UpdateCancelledException) {
        throw const UpdateCancelledException();
      }
      if (e is UpdateDownloadException || e is UpdateChecksumException) {
        rethrow;
      }
      throw UpdateDownloadException('下载过程中断：$e');
    } finally {
      if (ownsClient) {
        activeClient.close();
      }
    }
  }

  /// 在桌面端调用系统默认浏览器打开外部链接（供查看发行说明或开源仓库使用）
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
  static const String _prefAutoCheckKey = 'az_auto_check_update';
  static const String _prefLastCheckedMsKey = 'az_update_last_checked_ms';

  Future<void>? _initFuture;
  AppUpdateCancelToken? _cancelToken;

  @override
  AppUpdateState build() {
    ref.onDispose(() {
      _cancelToken?.cancel();
    });
    return const AppUpdateState(
      phase: AppUpdatePhase.idle,
      currentVersion: '',
    );
  }

  Future<void> _ensureInitialized() {
    return _initFuture ??= _loadInitialMetadata();
  }

  Future<void> _loadInitialMetadata() async {
    final service = ref.read(appUpdateServiceProvider);
    var ver = '';
    var buildNum = '';
    try {
      final loaded = await service.loadInstalledVersion();
      ver = loaded.version;
      buildNum = loaded.buildNumber;
    } catch (_) {}

    var autoCheck = true;
    DateTime? lastChecked;
    try {
      final prefs = await SharedPreferences.getInstance();
      autoCheck = prefs.getBool(_prefAutoCheckKey) ?? true;
      final savedMs = prefs.getInt(_prefLastCheckedMsKey);
      if (savedMs != null && savedMs > 0) {
        lastChecked = DateTime.fromMillisecondsSinceEpoch(savedMs);
      }
    } catch (_) {}

    state = state.copyWith(
      currentVersion: ver,
      currentBuildNumber: buildNum,
      autoCheckOnStartup: autoCheck,
      checkedAt: lastChecked ?? state.checkedAt,
    );
  }

  /// 应用启动入口：读取包版本与本地偏好，若开启自动检查则静默检查更新
  Future<void> initializeOnStartup() async {
    await _ensureInitialized();
    if (state.autoCheckOnStartup) {
      await checkForUpdates(silent: true);
    }
  }

  Future<void> setAutoCheckOnStartup(bool enabled) async {
    await _ensureInitialized();
    state = state.copyWith(autoCheckOnStartup: enabled);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefAutoCheckKey, enabled);
    } catch (_) {}
  }

  Future<void> _persistCheckedAt(DateTime dt) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_prefLastCheckedMsKey, dt.millisecondsSinceEpoch);
    } catch (_) {}
  }

  Future<void> checkForUpdates({bool silent = false}) async {
    await _ensureInitialized();
    if (state.phase == AppUpdatePhase.checking ||
        state.phase == AppUpdatePhase.downloading ||
        state.phase == AppUpdatePhase.verifying) {
      return;
    }

    if (!silent) {
      state = state.copyWith(
        phase: AppUpdatePhase.checking,
        clearError: true,
        clearStatus: true,
      );
    }

    try {
      final service = ref.read(appUpdateServiceProvider);
      final latest = await service.fetchLatestRelease(
        currentVersion: state.currentVersion,
      );
      final now = DateTime.now();
      await _persistCheckedAt(now);

      if (latest == null || state.currentVersion.isEmpty) {
        state = state.copyWith(
          phase: AppUpdatePhase.upToDate,
          checkedAt: now,
          clearError: true,
          clearStatus: true,
        );
        return;
      }

      final hasNewer =
          AppUpdateService.compareSemver(
            latest.version,
            state.currentVersion,
          ) >
          0;
      state = state.copyWith(
        phase: hasNewer ? AppUpdatePhase.available : AppUpdatePhase.upToDate,
        latest: latest,
        checkedAt: now,
        downloadedBytes: 0,
        totalBytes: latest.assetSizeBytes ?? 0,
        clearError: true,
        clearStatus: true,
      );
    } catch (e) {
      final now = DateTime.now();
      if (silent) {
        if (state.phase == AppUpdatePhase.checking) {
          state = state.copyWith(phase: AppUpdatePhase.idle, clearError: true);
        }
        return;
      }
      await _persistCheckedAt(now);
      state = state.copyWith(
        phase: AppUpdatePhase.error,
        errorMessage: '检查更新失败，请确认网络连接后重试（$e）',
        checkedAt: now,
      );
    }
  }

  /// 应用内下载对应平台安装包 -> 校验 SHA-256 -> 自动拉起安装向导
  Future<void> downloadAndInstallUpdate() async {
    await _ensureInitialized();
    final info = state.latest;
    if (info == null ||
        state.phase == AppUpdatePhase.downloading ||
        state.phase == AppUpdatePhase.verifying) {
      return;
    }

    final service = ref.read(appUpdateServiceProvider);

    // 若此前已下载并通过了同一版本 SHA-256 校验（例如 Android 刚授予未知应用安装权限后点继续安装）
    if (state.downloadedFilePath != null &&
        state.verifiedSha256 != null &&
        File(state.downloadedFilePath!).existsSync()) {
      final currentHash = await AppUpdateService.computeFileSha256(
        File(state.downloadedFilePath!),
      );
      if (currentHash == state.verifiedSha256) {
        await _launchVerifiedFile(service, state.downloadedFilePath!);
        return;
      }
    }

    final token = AppUpdateCancelToken();
    _cancelToken = token;

    state = state.copyWith(
      phase: AppUpdatePhase.downloading,
      downloadedBytes: 0,
      totalBytes: info.assetSizeBytes ?? 0,
      clearError: true,
      statusMessage: '正在下载 ${info.assetName}…',
    );

    var lastUiTickMs = 0;
    try {
      final verified = await service.downloadAndVerifyInstaller(
        info: info,
        cancelToken: token,
        onProgress: (received, total) {
          final nowMs = DateTime.now().millisecondsSinceEpoch;
          if (received == total || nowMs - lastUiTickMs >= 70) {
            lastUiTickMs = nowMs;
            state = state.copyWith(
              phase: AppUpdatePhase.downloading,
              downloadedBytes: received,
              totalBytes: total,
            );
          }
        },
        onVerifying: () {
          state = state.copyWith(
            phase: AppUpdatePhase.verifying,
            statusMessage: '下载完成，正在比对 SHA256SUMS.txt 校验文件完整性…',
          );
        },
      );

      state = state.copyWith(
        downloadedBytes: verified.sizeBytes,
        totalBytes: verified.sizeBytes,
        downloadedFilePath: verified.filePath,
        verifiedSha256: verified.sha256,
      );

      await _launchVerifiedFile(service, verified.filePath);
    } on UpdateCancelledException {
      state = state.copyWith(
        phase: AppUpdatePhase.available,
        downloadedBytes: 0,
        statusMessage: '已取消下载，可随时重新下载更新',
        clearError: true,
      );
    } catch (e) {
      state = state.copyWith(
        phase: AppUpdatePhase.error,
        errorMessage: '$e',
        clearStatus: true,
      );
    } finally {
      if (identical(_cancelToken, token)) {
        _cancelToken = null;
      }
    }
  }

  Future<void> _launchVerifiedFile(
    AppUpdateService service,
    String filePath,
  ) async {
    try {
      final outcome = await service.launchInstaller(filePath);
      if (outcome == InstallerLaunchOutcome.permissionRequested) {
        state = state.copyWith(
          phase: AppUpdatePhase.permissionRequired,
          statusMessage:
              'SHA-256 校验通过！请在系统设置中允许安装未知来源应用，返回后点击「继续安装」即可（无需重复下载）。',
          clearError: true,
        );
      } else {
        state = state.copyWith(
          phase: AppUpdatePhase.installerLaunched,
          statusMessage: 'SHA-256 校验通过，已自动拉起安装程序。',
          clearError: true,
        );
      }
    } catch (e) {
      state = state.copyWith(
        phase: AppUpdatePhase.error,
        errorMessage: '$e',
        clearStatus: true,
      );
    }
  }

  void cancelDownload() {
    _cancelToken?.cancel();
  }
}

final appUpdateServiceProvider = Provider<AppUpdateService>(
  (ref) => AppUpdateService(),
);

final appUpdateProvider = NotifierProvider<AppUpdateNotifier, AppUpdateState>(
  AppUpdateNotifier.new,
);
