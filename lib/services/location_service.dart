import 'dart:async';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import '../models/app_settings.dart';
import 'communication_service.dart';

class LocationService {
  static const Duration _recentLocationMaxAge = Duration(seconds: 30);
  static const Duration _lastKnownMaxAge = Duration(minutes: 15);

  Future<LocationPermission> checkPermissionSafe() async {
    try {
      return await Geolocator.checkPermission();
    } catch (_) {
      return LocationPermission.unableToDetermine;
    }
  }

  Future<bool> isLocationEnabledSafe() async {
    try {
      return await Geolocator.isLocationServiceEnabled();
    } catch (_) {
      return false;
    }
  }

  Future<ActionResult> openBestLocationSettings() async {
    try {
      final perm = await checkPermissionSafe();
      if (perm == LocationPermission.deniedForever) {
        final opened = await Geolocator.openAppSettings();
        return opened
            ? const ActionSuccess()
            : const ActionError('Could not open App Settings.');
      }
      final opened = await Geolocator.openLocationSettings();
      return opened
          ? const ActionSuccess()
          : const ActionError('Could not open Location Settings.');
    } catch (_) {
      return const ActionError(
        'Settings screen unavailable on this device. Enable Location from your top quick menu.',
      );
    }
  }

  Future<LocationResult> getCurrentOrLastKnownLocation({
    Duration timeout = const Duration(seconds: 20),
  }) async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        return const LocationUnavailable(
          'Location permission is blocked in Settings. Using your saved address.',
        );
      }

      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        return const LocationUnavailable(
          'Location permission not granted. Using your saved address.',
        );
      }

      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationUnavailable(
          'Phone GPS is turned OFF. Turn on Location or use your saved address.',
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
      } on TimeoutException {
        if (lastKnown != null &&
            now.difference(lastKnown.timestamp) <= _lastKnownMaxAge) {
          return LocationAvailable(
            latitude: lastKnown.latitude,
            longitude: lastKnown.longitude,
          );
        }
        return const LocationUnavailable(
          'GPS signal timed out (weak indoor signal). Using your saved address.',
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
          'GPS unavailable on this device. Using your saved address.',
        );
      }
    } on MissingPluginException {
      return const LocationUnavailable(
        'GPS hardware not supported on this device. Using your saved address.',
      );
    } catch (_) {
      return const LocationUnavailable(
        'Unable to read GPS right now. Using your saved address.',
      );
    }
  }
}