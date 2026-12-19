import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:az/core/update/app_update_service.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AppUpdateService semver, release parsing & SHA-256 verification', () {
    test('compares semantic versions accurately', () {
      expect(AppUpdateService.compareSemver('v0.2.0', '0.1.0'), greaterThan(0));
      expect(AppUpdateService.compareSemver('0.1.1', '0.1.0'), greaterThan(0));
      expect(AppUpdateService.compareSemver('1.0.0', '0.9.9'), greaterThan(0));
      expect(AppUpdateService.compareSemver('v0.1.1', '0.1.1+2'), 0);
      expect(AppUpdateService.compareSemver('0.1.0', '0.1.1'), lessThan(0));
    });

    test('parses GitHub release JSON, platform installers and SHA256SUMS.txt', () {
      final payload = jsonEncode({
        'tag_name': 'v0.1.1',
        'name': 'AZ v0.1.1 — 独立设置页与应用内更新',
        'body': '- 新增独立设置页与应用内更新下载校验',
        'html_url': 'https://github.com/liquor8486/az/releases/tag/v0.1.1',
        'draft': false,
        'prerelease': false,
        'published_at': '2026-12-14T08:00:00Z',
        'assets': [
          {
            'name': 'AZ-windows-x64.zip',
            'size': 21000000,
            'browser_download_url':
                'https://github.com/liquor8486/az/releases/download/v0.1.1/AZ-windows-x64.zip',
          },
          {
            'name': 'AZ-Setup-x64.exe',
            'size': 17500000,
            'browser_download_url':
                'https://github.com/liquor8486/az/releases/download/v0.1.1/AZ-Setup-x64.exe',
          },
          {
            'name': 'AZ-android.apk',
            'size': 83000000,
            'browser_download_url':
                'https://github.com/liquor8486/az/releases/download/v0.1.1/AZ-android.apk',
          },
          {
            'name': 'SHA256SUMS.txt',
            'size': 249,
            'browser_download_url':
                'https://github.com/liquor8486/az/releases/download/v0.1.1/SHA256SUMS.txt',
          },
        ],
      });

      final winInfo = AppUpdateService.parseLatestReleaseJson(
        payload,
        isWindows: true,
        isAndroid: false,
      );
      expect(winInfo, isNotNull);
      expect(winInfo!.version, '0.1.1');
      expect(winInfo.assetName, 'AZ-Setup-x64.exe');
      expect(winInfo.assetSizeBytes, 17500000);
      expect(winInfo.downloadUrl, endsWith('AZ-Setup-x64.exe'));
      expect(winInfo.checksumUrl, endsWith('SHA256SUMS.txt'));

      final androidInfo = AppUpdateService.parseLatestReleaseJson(
        payload,
        isWindows: false,
        isAndroid: true,
      );
      expect(androidInfo, isNotNull);
      expect(androidInfo!.assetName, 'AZ-android.apk');
      expect(androidInfo.assetSizeBytes, 83000000);
      expect(androidInfo.downloadUrl, endsWith('AZ-android.apk'));
      expect(androidInfo.checksumUrl, endsWith('SHA256SUMS.txt'));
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

    test('falls back to /releases/latest 302 redirect when GitHub API returns 403 rate limit', () async {
      final mockClient = MockClient.streaming((request, _) async {
        if (request.url.host == 'api.github.com') {
          return http.StreamedResponse(
            Stream.value(utf8.encode('{"message":"API rate limit exceeded"}')),
            403,
          );
        }
        if (request.url.path.endsWith('/releases/latest')) {
          return http.StreamedResponse(
            const Stream.empty(),
            302,
            headers: const {
              'location': 'https://github.com/liquor8486/az/releases/tag/v0.1.1',
            },
          );
        }
        return http.StreamedResponse(const Stream.empty(), 404);
      });

      final service = AppUpdateService(client: mockClient);
      final winLatest = await service.fetchLatestRelease(
        isWindowsOverride: true,
        isAndroidOverride: false,
      );
      expect(winLatest, isNotNull);
      expect(winLatest!.tagName, 'v0.1.1');
      expect(winLatest.version, '0.1.1');
      expect(winLatest.assetName, 'AZ-Setup-x64.exe');
      expect(
        winLatest.downloadUrl,
        'https://github.com/liquor8486/az/releases/download/v0.1.1/AZ-Setup-x64.exe',
      );
      expect(
        winLatest.checksumUrl,
        'https://github.com/liquor8486/az/releases/download/v0.1.1/SHA256SUMS.txt',
      );
    });

    test('parses SHA256SUMS.txt entries cleanly', () {
      const sampleSums = '''
50b8d96fdbb53092175241884738cde49d1941188614d0bab955c8c92dbd0961  AZ-Setup-x64.exe
acea271ac09293ac21740aeb9d854b58812e6c55fd6a79a6bde421d5b44b4597 *AZ-windows-x64.zip
4151308e65579898edfdddd730b37c3ac0b11f864b08a80db0f861a057e2c7b5  AZ-android.apk
''';
      final parsed = AppUpdateService.parseSha256Sums(sampleSums);
      expect(
        parsed['az-setup-x64.exe'],
        '50b8d96fdbb53092175241884738cde49d1941188614d0bab955c8c92dbd0961',
      );
      expect(
        parsed['az-windows-x64.zip'],
        'acea271ac09293ac21740aeb9d854b58812e6c55fd6a79a6bde421d5b44b4597',
      );
      expect(
        parsed['az-android.apk'],
        '4151308e65579898edfdddd730b37c3ac0b11f864b08a80db0f861a057e2c7b5',
      );
    });

    test('streams download, reports progress, verifies SHA-256 and launches installer', () async {
      final tempDir = await Directory.systemTemp.createTemp('az_upd_ok_');
      try {
        final fakeBinary = utf8.encode('MZ-FAKE-AZ-INSTALLER-PAYLOAD-0.1.1');
        final expectedSha = sha256.convert(fakeBinary).toString();

        final mockClient = MockClient.streaming((request, bodyStream) async {
          if (request.url.path.endsWith('/releases/latest')) {
            final json = jsonEncode({
              'tag_name': 'v0.1.1',
              'name': 'AZ v0.1.1',
              'body': 'In-app update',
              'html_url': 'https://github.com/liquor8486/az/releases/tag/v0.1.1',
              'draft': false,
              'prerelease': false,
              'assets': [
                {
                  'name': 'AZ-Setup-x64.exe',
                  'size': fakeBinary.length,
                  'browser_download_url':
                      'https://example.com/download/AZ-Setup-x64.exe',
                },
                {
                  'name': 'SHA256SUMS.txt',
                  'size': 90,
                  'browser_download_url':
                      'https://example.com/download/SHA256SUMS.txt',
                },
              ],
            });
            return http.StreamedResponse(
              Stream.value(utf8.encode(json)),
              200,
            );
          }
          if (request.url.path.endsWith('AZ-Setup-x64.exe')) {
            final mid = fakeBinary.length ~/ 2;
            final chunks = Stream<List<int>>.fromIterable([
              fakeBinary.sublist(0, mid),
              fakeBinary.sublist(mid),
            ]);
            return http.StreamedResponse(
              chunks,
              200,
              contentLength: fakeBinary.length,
            );
          }
          if (request.url.path.endsWith('SHA256SUMS.txt')) {
            final sums = '$expectedSha  AZ-Setup-x64.exe\n';
            return http.StreamedResponse(
              Stream.value(utf8.encode(sums)),
              200,
            );
          }
          return http.StreamedResponse(const Stream.empty(), 404);
        });

        String? launchedPath;
        SharedPreferences.setMockInitialValues({});

        final service = AppUpdateService(
          client: mockClient,
          versionLoader: () async => (version: '0.1.0', buildNumber: '1'),
          stagingDirResolver: (_) async => tempDir,
          installerLauncher: (path) async {
            launchedPath = path;
            return InstallerLaunchOutcome.launched;
          },
        );

        final container = ProviderContainer(
          overrides: [appUpdateServiceProvider.overrideWithValue(service)],
        );
        addTearDown(container.dispose);

        final notifier = container.read(appUpdateProvider.notifier);
        await notifier.initializeOnStartup();

        // Wait for Windows/platform override check manually for deterministic platform selection
        final info = await service.fetchLatestRelease(
          isWindowsOverride: true,
          isAndroidOverride: false,
        );
        expect(info, isNotNull);

        final progressTicks = <int>[];
        final verified = await service.downloadAndVerifyInstaller(
          info: info!,
          cancelToken: AppUpdateCancelToken(),
          onProgress: (received, total) {
            progressTicks.add(received);
            expect(total, fakeBinary.length);
          },
        );

        expect(progressTicks.last, fakeBinary.length);
        expect(verified.sha256, expectedSha);
        expect(File(verified.filePath).existsSync(), isTrue);

        await service.launchInstaller(verified.filePath);
        expect(launchedPath, verified.filePath);
      } finally {
        await tempDir.delete(recursive: true);
      }
    });

    test('rejects corrupted installer when SHA-256 mismatches and deletes temp file', () async {
      final tempDir = await Directory.systemTemp.createTemp('az_upd_bad_');
      try {
        final badBinary = utf8.encode('TAMPERED-BINARY-CONTENT');
        const wrongSha =
            '0000000000000000000000000000000000000000000000000000000000000000';

        final mockClient = MockClient.streaming((request, _) async {
          if (request.url.path.endsWith('AZ-Setup-x64.exe')) {
            return http.StreamedResponse(
              Stream.value(badBinary),
              200,
              contentLength: badBinary.length,
            );
          }
          if (request.url.path.endsWith('SHA256SUMS.txt')) {
            return http.StreamedResponse(
              Stream.value(utf8.encode('$wrongSha  AZ-Setup-x64.exe\n')),
              200,
            );
          }
          return http.StreamedResponse(const Stream.empty(), 404);
        });

        final service = AppUpdateService(
          client: mockClient,
          stagingDirResolver: (_) async => tempDir,
        );

        const info = AppUpdateInfo(
          tagName: 'v0.1.1',
          version: '0.1.1',
          title: 'AZ v0.1.1',
          notes: '',
          releaseUrl: 'https://example.com/release',
          downloadUrl: 'https://example.com/AZ-Setup-x64.exe',
          assetName: 'AZ-Setup-x64.exe',
          checksumUrl: 'https://example.com/SHA256SUMS.txt',
        );

        await expectLater(
          () => service.downloadAndVerifyInstaller(
            info: info,
            cancelToken: AppUpdateCancelToken(),
            onProgress: (_, _) {},
          ),
          throwsA(isA<UpdateChecksumException>()),
        );

        expect(tempDir.listSync(), isEmpty);
      } finally {
        await tempDir.delete(recursive: true);
      }
    });

    test('supports mid-stream cancellation and cleans up partial file', () async {
      final tempDir = await Directory.systemTemp.createTemp('az_upd_cancel_');
      try {
        final cancelToken = AppUpdateCancelToken();
        final streamCtrl = StreamController<List<int>>();

        final mockClient = MockClient.streaming((request, _) async {
          return http.StreamedResponse(
            streamCtrl.stream,
            200,
            contentLength: 1000,
          );
        });

        final service = AppUpdateService(
          client: mockClient,
          stagingDirResolver: (_) async => tempDir,
        );

        const info = AppUpdateInfo(
          tagName: 'v0.1.1',
          version: '0.1.1',
          title: 'AZ v0.1.1',
          notes: '',
          releaseUrl: 'https://example.com/release',
          downloadUrl: 'https://example.com/AZ-Setup-x64.exe',
          assetName: 'AZ-Setup-x64.exe',
          checksumUrl: 'https://example.com/SHA256SUMS.txt',
        );

        final future = service.downloadAndVerifyInstaller(
          info: info,
          cancelToken: cancelToken,
          onProgress: (received, _) {
            if (received > 0) {
              cancelToken.cancel();
              streamCtrl.add([4, 5, 6]);
              streamCtrl.close();
            }
          },
        );

        streamCtrl.add([1, 2, 3]);
        await expectLater(future, throwsA(isA<UpdateCancelledException>()));
        expect(tempDir.listSync(), isEmpty);
      } finally {
        await tempDir.delete(recursive: true);
      }
    });
  });
}
