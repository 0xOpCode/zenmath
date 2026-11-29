import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class ReleaseInfo {
  final String tagName;
  final String version;
  final String body;
  final String apkDownloadUrl;
  final int apkSizeBytes;
  final String htmlUrl;
  final DateTime? publishedAt;

  const ReleaseInfo({
    required this.tagName,
    required this.version,
    required this.body,
    required this.apkDownloadUrl,
    required this.apkSizeBytes,
    required this.htmlUrl,
    required this.publishedAt,
  });
}

class UpdateService {
  static const String latestReleaseApiUrl =
      'https://api.github.com/repos/0xOpCode/zenmath/releases/latest';

  static String _normalizeVersion(String raw) {
    var cleaned = raw.trim();
    if (cleaned.startsWith('v') || cleaned.startsWith('V')) {
      cleaned = cleaned.substring(1);
    }
    final plusIndex = cleaned.indexOf('+');
    if (plusIndex != -1) {
      cleaned = cleaned.substring(0, plusIndex);
    }
    final dashIndex = cleaned.indexOf('-');
    if (dashIndex != -1) {
      cleaned = cleaned.substring(0, dashIndex);
    }
    return cleaned.trim();
  }

  static int compareVersions(String a, String b) {
    final normA = _normalizeVersion(a);
    final normB = _normalizeVersion(b);
    if (normA.isEmpty && normB.isEmpty) return 0;

    final partsA = normA.split('.').map((p) => int.tryParse(p) ?? 0).toList();
    final partsB = normB.split('.').map((p) => int.tryParse(p) ?? 0).toList();

    final maxLen =
        partsA.length > partsB.length ? partsA.length : partsB.length;
    for (var i = 0; i < maxLen; i++) {
      final valA = i < partsA.length ? partsA[i] : 0;
      final valB = i < partsB.length ? partsB[i] : 0;
      if (valA < valB) return -1;
      if (valA > valB) return 1;
    }
    return 0;
  }

  static ReleaseInfo? parseReleaseJson(
    Map<String, dynamic> json, {
    required String currentVersion,
  }) {
    final tagName = (json['tag_name'] as String?)?.trim() ?? '';
    if (tagName.isEmpty) return null;

    final remoteVersion = _normalizeVersion(tagName);
    if (remoteVersion.isEmpty) return null;

    if (compareVersions(remoteVersion, currentVersion) <= 0) {
      return null;
    }

    final assets = json['assets'];
    if (assets is! List) return null;

    String? apkUrl;
    int apkSize = 0;
    for (final asset in assets) {
      if (asset is! Map<String, dynamic>) continue;
      final name = (asset['name'] as String?)?.toLowerCase() ?? '';
      final url = (asset['browser_download_url'] as String?)?.trim() ?? '';
      if (url.isNotEmpty &&
          (name.endsWith('.apk') || url.toLowerCase().endsWith('.apk'))) {
        apkUrl = url;
        apkSize = (asset['size'] as num?)?.toInt() ?? 0;
        break;
      }
    }

    if (apkUrl == null) return null;

    final publishedRaw = json['published_at'] as String?;
    final publishedAt =
        publishedRaw != null ? DateTime.tryParse(publishedRaw) : null;

    return ReleaseInfo(
      tagName: tagName,
      version: remoteVersion,
      body: (json['body'] as String?) ?? '',
      apkDownloadUrl: apkUrl,
      apkSizeBytes: apkSize,
      htmlUrl: (json['html_url'] as String?) ?? '',
      publishedAt: publishedAt,
    );
  }

  static Future<ReleaseInfo?> checkForUpdate({
    required String currentVersion,
  }) async {
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 8);
    try {
      final uri = Uri.parse(latestReleaseApiUrl);
      final request = await client.getUrl(uri).timeout(
        const Duration(seconds: 8),
      );
      request.headers.set(
        HttpHeaders.acceptHeader,
        'application/vnd.github+json',
      );
      request.headers.set(HttpHeaders.userAgentHeader, 'ZenMath-Android');

      final response = await request.close().timeout(
        const Duration(seconds: 8),
      );
      if (response.statusCode != 200) {
        return null;
      }

      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 8));
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) return null;

      return parseReleaseJson(decoded, currentVersion: currentVersion);
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  static Future<String> downloadApk(
    String url, {
    void Function(double progress)? onProgress,
  }) async {
    final tempDir = await getTemporaryDirectory();
    await for (final entity in tempDir.list()) {
      if (entity is File) {
        final name = entity.uri.pathSegments.isNotEmpty
            ? entity.uri.pathSegments.last
            : '';
        if (name.startsWith('zenmath_update_') && name.endsWith('.apk')) {
          try {
            await entity.delete();
          } catch (_) {
            // Ignore cleanup errors for stale files.
          }
        }
      }
    }

    final targetFile = File(
      '${tempDir.path}/zenmath_update_${DateTime.now().millisecondsSinceEpoch}.apk',
    );

    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 15);
    IOSink? sink;
    try {
      final request = await client.getUrl(Uri.parse(url));
      request.headers.set(HttpHeaders.userAgentHeader, 'ZenMath-Android');
      final response = await request.close();
      if (response.statusCode != 200) {
        throw HttpException(
          'Failed to download APK (HTTP ${response.statusCode})',
          uri: Uri.parse(url),
        );
      }

      final totalBytes = response.contentLength;
      var receivedBytes = 0;
      sink = targetFile.openWrite();

      await for (final chunk in response) {
        sink.add(chunk);
        receivedBytes += chunk.length;
        if (totalBytes > 0 && onProgress != null) {
          onProgress((receivedBytes / totalBytes).clamp(0.0, 1.0));
        }
      }

      await sink.flush();
      await sink.close();
      sink = null;

      if (!await targetFile.exists() || await targetFile.length() <= 0) {
        throw const FileSystemException('Downloaded APK file is empty');
      }

      onProgress?.call(1.0);
      return targetFile.path;
    } catch (_) {
      await sink?.close();
      if (await targetFile.exists()) {
        try {
          await targetFile.delete();
        } catch (_) {}
      }
      rethrow;
    } finally {
      client.close(force: true);
    }
  }
}
