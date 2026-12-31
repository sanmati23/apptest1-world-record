import 'package:geolocator/geolocator.dart';

enum GpsStatus {
  ready,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
}

class LocationService {
  /// Checks GPS service availability and location permission, requesting
  /// permission if not yet granted.
  static Future<GpsStatus> checkAndRequestStatus() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return GpsStatus.serviceDisabled;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return GpsStatus.permissionDenied;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return GpsStatus.permissionDeniedForever;
    }

    return GpsStatus.ready;
  }

  static Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  static Future<bool> openAppSettings() => Geolocator.openAppSettings();

  /// Captures the current high-accuracy GPS position if permissions and
  /// location services are ready; otherwise returns null.
  static Future<Position?> getCurrentPosition() async {
    final status = await checkAndRequestStatus();
    if (status != GpsStatus.ready) {
      return null;
    }
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
  }
}
