import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../core/utils/logger.dart';

/// خدمة الحصول على الموقع الحالي وتحويله إلى عنوان
class LocationService {
  /// التحقق من صلاحيات الموقع وطلبها إذا لزم الأمر
  Future<bool> checkPermissions() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return false;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return false;
      }
      if (permission == LocationPermission.deniedForever) return false;
      return true;
    } catch (e, s) {
      AppLogger.e('Error checking location permissions', error: e, stackTrace: s);
      return false;
    }
  }

  /// الحصول على الموقع الحالي (إذا كان مسموحاً)
  Future<Position?> getCurrentLocation() async {
    try {
      final hasPermission = await checkPermissions();
      if (!hasPermission) return null;
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e, s) {
      AppLogger.e('Error getting current location', error: e, stackTrace: s);
      return null;
    }
  }

  /// تحويل الإحداثيات إلى عنوان نصي
  Future<String?> getAddressFromLatLng(Position position) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        return '${place.street}, ${place.locality}, ${place.country}';
      }
      return null;
    } catch (e, s) {
      AppLogger.e('Error getting address from lat/lng', error: e, stackTrace: s);
      return null;
    }
  }

  /// حساب المسافة بين موقعين (بالكيلومترات)
  double calculateDistance(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) {
    return Geolocator.distanceBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    ) / 1000;
  }
}
