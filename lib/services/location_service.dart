import 'package:geolocator/geolocator.dart';
import '../models/app_settings.dart';

class LocationService {
  static const Duration _recentLocationMaxAge = Duration(seconds: 30);
  static const Duration _lastKnownMaxAge = Duration(minutes: 15);

  Future<bool> hasLocationPermission() async {
    final permission = await Geolocator.checkPermission();
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  Future<LocationPermission> requestLocationPermission() {
    return Geolocator.requestPermission();
  }

  Future<bool> isLocationEnabled() {
    return Geolocator.isLocationServiceEnabled();
  }

  Future<bool> openLocationSettings() {
    return Geolocator.openLocationSettings();
  }

  Future<bool> openAppSettings() {
    return Geolocator.openAppSettings();
  }

  Future<LocationResult> getCurrentOrLastKnownLocation({
    Duration timeout = const Duration(seconds: 30),
  }) async {
    if (!await hasLocationPermission()) {
      return const LocationUnavailable(
        'Location permission needed. Using my saved address.',
      );
    }

    if (!await isLocationEnabled()) {
      return const LocationUnavailable(
        'Turn on device Location to detect GPS.',
      );
    }

    final now = DateTime.now();
    Position? lastKnown;
    try {
      lastKnown = await Geolocator.getLastKnownPosition();
    } catch (_) {}

    if (lastKnown != null &&
        now.difference(lastKnown.timestamp) <= _recentLocationMaxAge) {
      return LocationAvailable(
        latitude: lastKnown.latitude,
        longitude: lastKnown.longitude,
      );
    }

    try {
      final fresh = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: timeout,
        ),
      );
      return LocationAvailable(
        latitude: fresh.latitude,
        longitude: fresh.longitude,
      );
    } catch (_) {
      if (lastKnown != null &&
          now.difference(lastKnown.timestamp) <= _lastKnownMaxAge) {
        return LocationAvailable(
          latitude: lastKnown.latitude,
          longitude: lastKnown.longitude,
        );
      }
      return const LocationUnavailable(
        'Could not detect GPS signal. Using my saved address.',
      );
    }
  }
}