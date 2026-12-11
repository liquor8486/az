import 'dart:convert';

import 'package:az/core/update/app_update_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('AppUpdateService semver & release parsing', () {
    test('compares semantic versions accurately', () {
      expect(AppUpdateService.compareSemver('v0.2.0', '0.1.0'), greaterThan(0));
      expect(AppUpdateService.compareSemver('0.1.1', '0.1.0'), greaterThan(0));
      expect(AppUpdateService.compareSemver('1.0.0', '0.9.9'), greaterThan(0));
      expect(AppUpdateService.compareSemver('v0.1.0', '0.1.0+1'), 0);
      expect(AppUpdateService.compareSemver('0.1.0', '0.2.0'), lessThan(0));
    });

    test('parses GitHub release JSON and selects platform-specific assets', () {
      final payload = jsonEncode({
        'tag_name': 'v0.2.0',
        'name': 'AZ v0.2.0 — Phase 1 基础入门',
        'body': '- 新增 26 字母与 48 国际音标互动卡片',
        'html_url': 'https://github.com/liquor8486/az/releases/tag/v0.2.0',
        'draft': false,
        'prerelease': false,
        'published_at': '2026-12-15T08:00:00Z',
        'assets': [
          {
            'name': 'AZ-windows-x64.zip',
            'browser_download_url':
                'https://github.com/liquor8486/az/releases/download/v0.2.0/AZ-windows-x64.zip',
          },
          {
            'name': 'AZ-Setup-x64.exe',
            'browser_download_url':
                'https://github.com/liquor8486/az/releases/download/v0.2.0/AZ-Setup-x64.exe',
          },
          {
            'name': 'AZ-android.apk',
            'browser_download_url':
                'https://github.com/liquor8486/az/releases/download/v0.2.0/AZ-android.apk',
          },
        ],
      });

      final winInfo = AppUpdateService.parseLatestReleaseJson(
        payload,
        isWindows: true,
        isAndroid: false,
      );
      expect(winInfo, isNotNull);
      expect(winInfo!.version, '0.2.0');
      expect(winInfo.downloadUrl, endsWith('AZ-Setup-x64.exe'));

      final androidInfo = AppUpdateService.parseLatestReleaseJson(
        payload,
        isWindows: false,
        isAndroid: true,
      );
      expect(androidInfo, isNotNull);
      expect(androidInfo!.downloadUrl, endsWith('AZ-android.apk'));
    });

    test('ignores prerelease and draft releases', () {
      final pre = jsonEncode({
        'tag_name': 'v0.3.0-beta.1',
        'draft': false,
        'prerelease': true,
      });
      expect(
        AppUpdateService.parseLatestReleaseJson(
          pre,
          isWindows: true,
          isAndroid: false,
        ),
        isNull,
      );
    });

    test('fetches latest release via mock HTTP client cleanly', () async {
      final mockClient = MockClient((request) async {
        expect(request.headers['Accept'], 'application/vnd.github+json');
        return http.Response(
          jsonEncode({
            'tag_name': 'v0.2.0',
            'name': 'AZ v0.2.0',
            'body': 'New version',
            'html_url': 'https://github.com/liquor8486/az/releases/tag/v0.2.0',
            'draft': false,
            'prerelease': false,
            'assets': [],
          }),
          200,
        );
      });

      final service = AppUpdateService(client: mockClient);
      final latest = await service.fetchLatestRelease(
        isWindowsOverride: true,
        isAndroidOverride: false,
      );
      expect(latest, isNotNull);
      expect(latest!.tagName, 'v0.2.0');
      expect(AppUpdateService.compareSemver(latest.version, '0.1.0'), greaterThan(0));
    });
  });
}
