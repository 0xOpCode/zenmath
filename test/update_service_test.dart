import 'package:flutter_test/flutter_test.dart';
import 'package:zenmath/core/services/update_service.dart';
import 'package:zenmath/providers/settings_provider.dart';

void main() {
  group('UpdateService.compareVersions', () {
    test('compares standard semantic versions numerically', () {
      expect(UpdateService.compareVersions('1.0.15', '1.0.14'), 1);
      expect(UpdateService.compareVersions('1.0.14', '1.0.15'), -1);
      expect(UpdateService.compareVersions('1.0.14', '1.0.14'), 0);
      expect(UpdateService.compareVersions('1.0.10', '1.0.9'), 1);
      expect(UpdateService.compareVersions('2.0.0', '1.9.99'), 1);
    });

    test('strips v prefix and build/prerelease metadata', () {
      expect(UpdateService.compareVersions('v1.0.15', '1.0.14'), 1);
      expect(UpdateService.compareVersions('V1.0.14+2', '1.0.14'), 0);
      expect(UpdateService.compareVersions('v1.2.0-beta.1', '1.2.0'), 0);
    });

    test('handles differing segment counts', () {
      expect(UpdateService.compareVersions('1.2', '1.2.0'), 0);
      expect(UpdateService.compareVersions('1.2.1', '1.2'), 1);
      expect(UpdateService.compareVersions('1.2', '1.2.1'), -1);
    });
  });

  group('UpdateService.parseReleaseJson', () {
    Map<String, dynamic> buildRelease({
      String tagName = 'v1.0.15',
      String body = 'Bug fixes',
      List<Map<String, dynamic>>? assets,
    }) {
      return {
        'tag_name': tagName,
        'body': body,
        'html_url': 'https://github.com/0xOpCode/zenmath/releases/tag/$tagName',
        'published_at': '2026-11-29T00:00:00Z',
        'assets': assets ??
            [
              {
                'name': 'app-release.apk',
                'size': 12345678,
                'browser_download_url':
                    'https://github.com/0xOpCode/zenmath/releases/download/$tagName/app-release.apk',
              },
            ],
      };
    }

    test('returns ReleaseInfo for newer release with apk asset', () {
      final info = UpdateService.parseReleaseJson(
        buildRelease(tagName: 'v1.0.15'),
        currentVersion: '1.0.14',
      );
      expect(info, isNotNull);
      expect(info!.tagName, 'v1.0.15');
      expect(info.version, '1.0.15');
      expect(info.apkSizeBytes, 12345678);
      expect(info.apkDownloadUrl, endsWith('app-release.apk'));
      expect(info.publishedAt, isNotNull);
    });

    test('returns null when remote version is equal or older', () {
      expect(
        UpdateService.parseReleaseJson(
          buildRelease(tagName: 'v1.0.14'),
          currentVersion: '1.0.14',
        ),
        isNull,
      );
      expect(
        UpdateService.parseReleaseJson(
          buildRelease(tagName: 'v1.0.13'),
          currentVersion: '1.0.14',
        ),
        isNull,
      );
    });

    test('returns null when apk asset is missing', () {
      final info = UpdateService.parseReleaseJson(
        buildRelease(
          tagName: 'v1.0.15',
          assets: [
            {
              'name': 'checksums.txt',
              'size': 256,
              'browser_download_url':
                  'https://github.com/0xOpCode/zenmath/releases/download/v1.0.15/checksums.txt',
            },
          ],
        ),
        currentVersion: '1.0.14',
      );
      expect(info, isNull);
    });

    test('returns null for empty or malformed tag_name', () {
      expect(
        UpdateService.parseReleaseJson(
          buildRelease(tagName: ''),
          currentVersion: '1.0.14',
        ),
        isNull,
      );
      expect(
        UpdateService.parseReleaseJson(
          buildRelease(tagName: 'v'),
          currentVersion: '1.0.14',
        ),
        isNull,
      );
    });
  });

  group('AppSettings update preferences', () {
    test('defaults and copyWith clear flags work', () {
      final initial = AppSettings();
      expect(initial.autoCheckUpdates, isTrue);
      expect(initial.silentAutoUpdate, isFalse);
      expect(initial.skippedUpdateTag, isNull);
      expect(initial.updateSnoozedUntilMs, isNull);
      expect(initial.isUpdateSnoozed, isFalse);

      final updated = initial.copyWith(
        autoCheckUpdates: false,
        silentAutoUpdate: true,
        skippedUpdateTag: 'v1.0.15',
        updateSnoozedUntilMs:
            DateTime.now().add(const Duration(days: 1)).millisecondsSinceEpoch,
      );
      expect(updated.autoCheckUpdates, isFalse);
      expect(updated.silentAutoUpdate, isTrue);
      expect(updated.skippedUpdateTag, 'v1.0.15');
      expect(updated.isUpdateSnoozed, isTrue);

      final cleared = updated.copyWith(
        clearSkippedUpdateTag: true,
        clearUpdateSnoozedUntilMs: true,
      );
      expect(cleared.skippedUpdateTag, isNull);
      expect(cleared.updateSnoozedUntilMs, isNull);
      expect(cleared.isUpdateSnoozed, isFalse);
    });
  });
}
