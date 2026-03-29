import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';

/// خدمة التحقق من إصدار التطبيق وإجبار التحديث
class VersionCheckService {
  final FirebaseRemoteConfig _remoteConfig;
  final PackageInfo _packageInfo;

  VersionCheckService({
    required FirebaseRemoteConfig remoteConfig,
    required PackageInfo packageInfo,
  })  : _remoteConfig = remoteConfig,
        _packageInfo = packageInfo;

  /// التحقق من الإصدار الحالي مع الحد الأدنى المطلوب
  Future<VersionStatus> checkVersion() async {
    final currentVersion = _packageInfo.version;
    final minVersion = _remoteConfig.getString('min_version');
    final latestVersion = _remoteConfig.getString('latest_version');
    final updateUrl = _remoteConfig.getString('update_url');

    final current = Version(currentVersion);
    final min = Version(minVersion);
    final latest = Version(latestVersion);

    if (current < min) {
      return ForceUpdateStatus(
        current: currentVersion,
        required: minVersion,
        updateUrl: updateUrl,
        message: _remoteConfig.getString('force_update_message'),
      );
    } else if (current < latest) {
      return OptionalUpdateStatus(
        current: currentVersion,
        latest: latestVersion,
        updateUrl: updateUrl,
        message: _remoteConfig.getString('optional_update_message'),
      );
    }
    return UpToDateStatus(currentVersion);
  }

  /// عرض حوار التحديث (يستدعى من الواجهة)
  Future<void> showUpdateDialog(BuildContext context) async {
    final status = await checkVersion();
    if (status is ForceUpdateStatus) {
      _showForceUpdateDialog(context, status);
    } else if (status is OptionalUpdateStatus) {
      _showOptionalUpdateDialog(context, status);
    }
  }

  void _showForceUpdateDialog(BuildContext context, ForceUpdateStatus status) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Update Required'),
        content: Text(status.message),
        actions: [
          ElevatedButton(
            onPressed: () async {
              await launchUrl(Uri.parse(status.updateUrl));
            },
            child: const Text('Update Now'),
          ),
        ],
      ),
    );
  }

  void _showOptionalUpdateDialog(BuildContext context, OptionalUpdateStatus status) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Update Available'),
        content: Text(status.message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Later'),
          ),
          ElevatedButton(
            onPressed: () async {
              await launchUrl(Uri.parse(status.updateUrl));
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }
}

class Version implements Comparable<Version> {
  final List<int> parts;
  Version(String version) : parts = version.isNotEmpty ? version.split('.').map((e) => int.tryParse(e) ?? 0).toList() : [0, 0, 0];

  @override
  int compareTo(Version other) {
    for (int i = 0; i < max(parts.length, other.parts.length); i++) {
      int self = i < parts.length ? parts[i] : 0;
      int competitor = i < other.parts.length ? other.parts[i] : 0;
      if (self != competitor) return self.compareTo(competitor);
    }
    return 0;
  }

  bool operator <(Version other) => compareTo(other) < 0;
  bool operator >(Version other) => compareTo(other) > 0;
  bool operator <=(Version other) => compareTo(other) <= 0;
  bool operator >=(Version other) => compareTo(other) >= 0;
  
  static int max(int a, int b) => a > b ? a : b;
}

abstract class VersionStatus {
  final String current;
  const VersionStatus(this.current);
}

class UpToDateStatus extends VersionStatus {
  UpToDateStatus(String current) : super(current);
}

class OptionalUpdateStatus extends VersionStatus {
  final String latest;
  final String updateUrl;
  final String message;
  OptionalUpdateStatus({
    required String current,
    required this.latest,
    required this.updateUrl,
    required this.message,
  }) : super(current);
}

class ForceUpdateStatus extends VersionStatus {
  final String required;
  final String updateUrl;
  final String message;
  ForceUpdateStatus({
    required String current,
    required this.required,
    required this.updateUrl,
    required this.message,
  }) : super(current);
}
