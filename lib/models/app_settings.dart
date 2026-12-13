import 'package:flutter/material.dart';

class AppSettings {
  static const String defaultMdrrmoHotline = '0966-768-2770';

  final bool hasCompletedSetup;
  final bool hasRequestedInitialPermissions;
  final int sosCountdownSeconds;
  final bool sirenEnabled;
  final bool sirenUserOverridden;
  final bool askGpsBeforeSending;
  final bool caregiverModeEnabled;
  final bool defaultSosHandoffCall; // false = Pre-filled SMS, true = Direct Call
  final String mdrrmoHotline;
  final ThemeMode themeMode;

  const AppSettings({
    this.hasCompletedSetup = false,
    this.hasRequestedInitialPermissions = false,
    this.sosCountdownSeconds = 5,
    this.sirenEnabled = false,
    this.sirenUserOverridden = false,
    this.askGpsBeforeSending = true,
    this.caregiverModeEnabled = false,
    this.defaultSosHandoffCall = false,
    this.mdrrmoHotline = defaultMdrrmoHotline,
    this.themeMode = ThemeMode.system,
  });

  AppSettings copyWith({
    bool? hasCompletedSetup,
    bool? hasRequestedInitialPermissions,
    int? sosCountdownSeconds,
    bool? sirenEnabled,
    bool? sirenUserOverridden,
    bool? askGpsBeforeSending,
    bool? caregiverModeEnabled,
    bool? defaultSosHandoffCall,
    String? mdrrmoHotline,
    ThemeMode? themeMode,
  }) {
    return AppSettings(
      hasCompletedSetup: hasCompletedSetup ?? this.hasCompletedSetup,
      hasRequestedInitialPermissions:
          hasRequestedInitialPermissions ?? this.hasRequestedInitialPermissions,
      sosCountdownSeconds: sosCountdownSeconds ?? this.sosCountdownSeconds,
      sirenEnabled: sirenEnabled ?? this.sirenEnabled,
      sirenUserOverridden: sirenUserOverridden ?? this.sirenUserOverridden,
      askGpsBeforeSending: askGpsBeforeSending ?? this.askGpsBeforeSending,
      caregiverModeEnabled: caregiverModeEnabled ?? this.caregiverModeEnabled,
      defaultSosHandoffCall:
          defaultSosHandoffCall ?? this.defaultSosHandoffCall,
      mdrrmoHotline: mdrrmoHotline ?? this.mdrrmoHotline,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

sealed class LocationResult {
  const LocationResult();
}

final class LocationLoading extends LocationResult {
  const LocationLoading();
}

final class LocationAvailable extends LocationResult {
  final double latitude;
  final double longitude;

  const LocationAvailable({
    required this.latitude,
    required this.longitude,
  });

  String toPlainText() {
    final latDir = latitude >= 0 ? 'N' : 'S';
    final lonDir = longitude >= 0 ? 'E' : 'W';
    return '${latitude.abs().toStringAsFixed(4)}° $latDir, '
        '${longitude.abs().toStringAsFixed(4)}° $lonDir';
  }

  String toCompactText() {
    return '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';
  }
}

final class LocationUnavailable extends LocationResult {
  final String reason;

  const LocationUnavailable(this.reason);
}