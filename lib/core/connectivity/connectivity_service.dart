import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:rxdart/rxdart.dart';
import '../utils/logger.dart';

/// خدمة مراقبة حالة الاتصال بالإنترنت.
class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  final BehaviorSubject<ConnectivityStatus> _statusSubject =
      BehaviorSubject<ConnectivityStatus>.seeded(ConnectivityStatus(lastChecked: DateTime.now()));

  ConnectivityService() {
    _connectivity.onConnectivityChanged.listen((results) {
      final hasConnection = !results.contains(ConnectivityResult.none);
      final isWifi = results.contains(ConnectivityResult.wifi);
      final isMobile = results.contains(ConnectivityResult.mobile);

      _statusSubject.add(ConnectivityStatus(
        hasConnection: hasConnection,
        isWifi: isWifi,
        isMobile: isMobile,
        lastChecked: DateTime.now(),
      ));
    });

    _checkInitialStatus();
  }

  Future<void> _checkInitialStatus() async {
    final results = await _connectivity.checkConnectivity();
    final hasConnection = !results.contains(ConnectivityResult.none);
    final isWifi = results.contains(ConnectivityResult.wifi);
    final isMobile = results.contains(ConnectivityResult.mobile);

    _statusSubject.add(ConnectivityStatus(
      hasConnection: hasConnection,
      isWifi: isWifi,
      isMobile: isMobile,
      lastChecked: DateTime.now(),
    ));
  }

  /// تيار للتغييرات في حالة الاتصال.
  Stream<ConnectivityStatus> get statusStream => _statusSubject.stream;

  /// الحالة الحالية للاتصال.
  ConnectivityStatus get currentStatus => _statusSubject.value;

  void dispose() {
    _statusSubject.close();
  }
}

/// حالة الاتصال الحالية.
class ConnectivityStatus {
  final bool hasConnection;
  final bool isWifi;
  final bool isMobile;
  final DateTime lastChecked;

  ConnectivityStatus({
    this.hasConnection = false,
    this.isWifi = false,
    this.isMobile = false,
    required this.lastChecked,
  });

  String get connectionType {
    if (!hasConnection) return 'Offline';
    if (isWifi) return 'WiFi';
    if (isMobile) return 'Mobile Data';
    return 'Unknown';
  }

  @override
  String toString() {
    return 'Connectivity: $connectionType (Last checked: $lastChecked)';
  }
}
