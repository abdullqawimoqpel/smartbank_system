import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:crypto/crypto.dart';

/// خدمة إدارة الأجهزة الموثوقة
class DeviceAuthorizationService {
  final FlutterSecureStorage _storage;

  DeviceAuthorizationService({
    required FlutterSecureStorage storage,
  })  : _storage = storage;

  Future<bool> authorizeDevice(String userId) async {
    final deviceId = await _getDeviceId();
    final authorized = await getAuthorizedDevices(userId);
    if (authorized.contains(deviceId)) return true;
    if (authorized.isEmpty) {
      await _addAuthorizedDevice(userId, deviceId);
      return true;
    }
    return false;
  }

  Future<List<String>> getAuthorizedDevices(String userId) async {
    final stored = await _storage.read(key: 'authorized_devices_$userId');
    if (stored == null) return [];
    return List<String>.from(jsonDecode(stored));
  }

  Future<void> addAuthorizedDevice(String userId, String deviceName) async {
    final deviceId = await _getDeviceId();
    await _addAuthorizedDevice(userId, deviceId);
  }

  Future<void> removeAuthorizedDevice(String userId, String deviceId) async {
    final devices = await getAuthorizedDevices(userId);
    devices.remove(deviceId);
    await _saveAuthorizedDevices(userId, devices);
  }

  Future<String> _getDeviceId() async {
    // Simulating device ID since generic device_info_service might not be available or fully implemented
    // In a real app, use device_info_plus to get persistent HW ID.
    final info = {'device': 'mobile', 'os': 'android'}; // Placeholder
    return sha256.convert(utf8.encode(jsonEncode(info))).toString();
  }

  Future<void> _addAuthorizedDevice(String userId, String deviceId) async {
    final devices = await getAuthorizedDevices(userId);
    devices.add(deviceId);
    await _saveAuthorizedDevices(userId, devices);
  }

  Future<void> _saveAuthorizedDevices(String userId, List<String> devices) async {
    await _storage.write(key: 'authorized_devices_$userId', value: jsonEncode(devices));
  }
}
