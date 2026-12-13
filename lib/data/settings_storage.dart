import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_settings.dart';

class SettingsStorage {
  static const _kHasCompletedSetup = 'has_completed_setup';
  static const _kHasRequestedInitialPermissions =
      'has_requested_initial_permissions';
  static const _kSosCountdownSeconds = 'sos_countdown_seconds';
  static const _kSirenEnabled = 'siren_enabled';
  static const _kSirenUserOverridden = 'siren_user_overridden';
  static const _kAskGpsBeforeSending = 'ask_gps_before_sending';
  static const _kCaregiverModeEnabled = 'caregiver_mode_enabled';
  static const _kDefaultSosHandoffCall = 'default_sos_handoff_call';
  static const _kMdrrmoHotline = 'mdrrmo_hotline';
  static const _kThemeMode = 'theme_mode';

  Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    final savedSec = prefs.getInt(_kSosCountdownSeconds);
    final validSec =
        (savedSec != null && [0, 3, 5, 10].contains(savedSec)) ? savedSec : 5;
    final savedHotline = prefs.getString(_kMdrrmoHotline) ?? '';
    final savedTheme = prefs.getString(_kThemeMode) ?? 'system';
    final themeMode = switch (savedTheme) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    return AppSettings(
      hasCompletedSetup: prefs.getBool(_kHasCompletedSetup) ?? false,
      hasRequestedInitialPermissions:
          prefs.getBool(_kHasRequestedInitialPermissions) ?? false,
      sosCountdownSeconds: validSec,
      sirenEnabled: prefs.getBool(_kSirenEnabled) ?? false,
      sirenUserOverridden: prefs.getBool(_kSirenUserOverridden) ?? false,
      askGpsBeforeSending: prefs.getBool(_kAskGpsBeforeSending) ?? true,
      caregiverModeEnabled: prefs.getBool(_kCaregiverModeEnabled) ?? false,
      defaultSosHandoffCall: prefs.getBool(_kDefaultSosHandoffCall) ?? false,
      mdrrmoHotline: savedHotline.trim().isNotEmpty
          ? savedHotline
          : AppSettings.defaultMdrrmoHotline,
      themeMode: themeMode,
    );
  }

  Future<void> setHasCompletedSetup(bool completed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kHasCompletedSetup, completed);
  }

  Future<void> setHasRequestedInitialPermissions(bool requested) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kHasRequestedInitialPermissions, requested);
  }

  Future<void> setSosCountdownSeconds(int seconds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kSosCountdownSeconds, seconds.clamp(0, 10));
  }

  Future<void> setSirenEnabled(bool enabled, {bool userOverridden = true}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kSirenEnabled, enabled);
    if (userOverridden) {
      await prefs.setBool(_kSirenUserOverridden, true);
    }
  }

  Future<void> setAskGpsBeforeSending(bool ask) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kAskGpsBeforeSending, ask);
  }

  Future<void> setCaregiverModeEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kCaregiverModeEnabled, enabled);
  }

  Future<void> setDefaultSosHandoffCall(bool directCall) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDefaultSosHandoffCall, directCall);
  }

  Future<void> setMdrrmoHotline(String hotline) async {
    final prefs = await SharedPreferences.getInstance();
    final cleaned = hotline.trim().isEmpty
        ? AppSettings.defaultMdrrmoHotline
        : hotline.trim();
    await prefs.setString(_kMdrrmoHotline, cleaned);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString(_kThemeMode, value);
  }
}