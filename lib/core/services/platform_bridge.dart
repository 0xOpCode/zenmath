import 'package:flutter/services.dart';

class PlatformBridge {
  static const MethodChannel _channel = MethodChannel(
    'com.akashiverse.zenmath/platform',
  );

  static const String _fallbackVersion = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '1.0.14',
  );

  static Future<bool> openUrl(String url) async {
    try {
      final result = await _channel.invokeMethod<bool>('openUrl', {
        'url': url,
      });
      return result ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  static Future<
      ({
        String versionName,
        int versionCode,
        int sdkInt,
        bool isSelfInstaller,
      })> getAppInfo() async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'getAppInfo',
      );
      if (result == null) {
        return (
          versionName: _fallbackVersion,
          versionCode: 14,
          sdkInt: 0,
          isSelfInstaller: false,
        );
      }
      final rawVersionName = result['versionName'] as String?;
      return (
        versionName: (rawVersionName != null && rawVersionName.isNotEmpty)
            ? rawVersionName
            : _fallbackVersion,
        versionCode: (result['versionCode'] as num?)?.toInt() ?? 14,
        sdkInt: (result['sdkInt'] as num?)?.toInt() ?? 0,
        isSelfInstaller: result['isSelfInstaller'] as bool? ?? false,
      );
    } on MissingPluginException {
      return (
        versionName: _fallbackVersion,
        versionCode: 14,
        sdkInt: 0,
        isSelfInstaller: false,
      );
    } on PlatformException {
      return (
        versionName: _fallbackVersion,
        versionCode: 14,
        sdkInt: 0,
        isSelfInstaller: false,
      );
    }
  }

  static Future<bool> canRequestPackageInstalls() async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'canRequestPackageInstalls',
      );
      return result ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  static Future<void> openInstallPermissionSettings() async {
    try {
      await _channel.invokeMethod<bool>('openInstallPermissionSettings');
    } on MissingPluginException {
      // Ignore on unsupported platforms.
    } on PlatformException {
      // Ignore on platform error.
    }
  }

  static Future<String> installApk(
    String apkPath, {
    bool commitOnStop = false,
  }) async {
    final result = await _channel.invokeMethod<String>('installApk', {
      'apkPath': apkPath,
      'commitOnStop': commitOnStop,
    });
    return result ?? 'failed';
  }
}
