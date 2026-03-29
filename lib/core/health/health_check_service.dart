import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/datasources/local/database_helper.dart';
import '../connectivity/connectivity_service.dart';

class HealthCheckService {
  final DatabaseHelper _dbHelper;
  final ConnectivityService _connectivity;
  final FirebaseFirestore _firestore;

  HealthCheckService({
    required DatabaseHelper dbHelper,
    required ConnectivityService connectivity,
    required FirebaseFirestore firestore,
  })  : _dbHelper = dbHelper,
        _connectivity = connectivity,
        _firestore = firestore;

  Future<HealthStatus> performHealthCheck() async {
    final checks = <HealthCheck>[];
    checks.add(await _checkDatabase());
    checks.add(await _checkConnectivity());
    checks.add(await _checkFirebase());
    final isHealthy = checks.every((c) => c.isHealthy);
    return HealthStatus(isHealthy: isHealthy, checks: checks, timestamp: DateTime.now());
  }

  Future<HealthCheck> _checkDatabase() async {
    try {
      final db = await _dbHelper.database;
      await db.rawQuery('SELECT 1');
      return HealthCheck(name: 'Database', isHealthy: true, details: 'Connected successfully');
    } catch (e) {
      return HealthCheck(name: 'Database', isHealthy: false, details: e.toString());
    }
  }

  Future<HealthCheck> _checkConnectivity() async {
    final status = _connectivity.currentStatus;
    return HealthCheck(
      name: 'Connectivity',
      isHealthy: status.hasConnection,
      details: status.connectionType,
    );
  }

  Future<HealthCheck> _checkFirebase() async {
    try {
      await _firestore.collection('health').doc('check').set({'timestamp': FieldValue.serverTimestamp()});
      return HealthCheck(name: 'Firebase', isHealthy: true, details: 'Connected successfully');
    } catch (e) {
      return HealthCheck(name: 'Firebase', isHealthy: false, details: e.toString());
    }
  }
}

class HealthStatus {
  final bool isHealthy;
  final List<HealthCheck> checks;
  final DateTime timestamp;
  HealthStatus({required this.isHealthy, required this.checks, required this.timestamp});
}

class HealthCheck {
  final String name;
  final bool isHealthy;
  final String details;
  HealthCheck({required this.name, required this.isHealthy, required this.details});
}
