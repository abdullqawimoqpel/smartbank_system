import 'dart:io';
import 'dart:convert';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../utils/logger.dart';

/// خدمة جمع معلومات الجهاز والتطبيق.
class DeviceInfoService {
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
  String? _cachedDeviceInfo;

  /// الحصول على معلومات الجهاز بشكل نصي (مبسط).
  Future<String> getDeviceInfo() async {
    if (_cachedDeviceInfo != null) return _cachedDeviceInfo!;

    try {
      if (Platform.isAndroid) {
        final androidInfo = await _deviceInfo.androidInfo;
        _cachedDeviceInfo = {
          'platform': 'android',
          'version': androidInfo.version.release,
          'sdk': androidInfo.version.sdkInt,
          'manufacturer': androidInfo.manufacturer,
          'model': androidInfo.model,
          'device': androidInfo.device,
        }.toString();
      } else if (Platform.isIOS) {
        final iosInfo = await _deviceInfo.iosInfo;
        _cachedDeviceInfo = {
          'platform': 'ios',
          'version': iosInfo.systemVersion,
          'model': iosInfo.model,
          'name': iosInfo.name,
        }.toString();
      } else {
        _cachedDeviceInfo = 'unknown';
      }
    } catch (e, s) {
      AppLogger.e('Error getting device info', error: e, stackTrace: s);
      _cachedDeviceInfo = 'unknown';
    }

    return _cachedDeviceInfo!;
  }

  /// الحصول على معلومات مفصلة عن الجهاز والتطبيق (Map).
  Future<Map<String, dynamic>> getDetailedDeviceInfo() async {
    final packageInfo = await PackageInfo.fromPlatform();
    final baseInfo = await getDeviceInfo();

    return {
      'appName': packageInfo.appName,
      'packageName': packageInfo.packageName,
      'version': packageInfo.version,
      'buildNumber': packageInfo.buildNumber,
      'device': baseInfo,
    };
  }

  /// التحقق مما إذا كان الجهاز محاكياً (Emulator).
  Future<bool> isEmulator() async {
    try {
      if (Platform.isAndroid) {
        final androidInfo = await _deviceInfo.androidInfo;
        return androidInfo.isPhysicalDevice == false;
      } else if (Platform.isIOS) {
        final iosInfo = await _deviceInfo.iosInfo;
        return iosInfo.isPhysicalDevice == false;
      }
    } catch (e) {
      AppLogger.e('Error checking emulator', error: e);
    }
    return false;
  }
}
