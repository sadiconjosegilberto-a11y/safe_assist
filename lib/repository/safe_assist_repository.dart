import 'package:path_provider/path_provider.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../data/database_helper.dart';
import '../data/settings_storage.dart';
import '../models/app_settings.dart';
import '../models/emergency_contact.dart';
import '../models/user_profile.dart';

class SafeAssistRepository extends ChangeNotifier {
  final DatabaseHelper _db;
  final SettingsStorage _settingsStorage;

  UserProfile _userProfile = const UserProfile();
  List<EmergencyContact> _emergencyContacts = const [];
  AppSettings _appSettings = const AppSettings();

  UserProfile get userProfile => _userProfile;
  List<EmergencyContact> get emergencyContacts => _emergencyContacts;
  AppSettings get appSettings => _appSettings;

  SafeAssistRepository({
    DatabaseHelper? db,
    SettingsStorage? settingsStorage,
  })  : _db = db ?? DatabaseHelper.instance,
        _settingsStorage = settingsStorage ?? SettingsStorage();

  Future<void> initialize() async {
    _userProfile = await _db.getProfile();
    _emergencyContacts = await _db.getContacts();
    _appSettings = await _settingsStorage.load();
    notifyListeners();
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    final normalized = profile.copyWith(id: 1);
    await _db.upsertProfile(normalized);
    _userProfile = normalized;

    if (!_appSettings.sirenUserOverridden) {
      final autoSiren = normalized.mobilityProfile.defaultSirenEnabled;
      await _settingsStorage.setSirenEnabled(autoSiren, userOverridden: false);
      _appSettings = _appSettings.copyWith(sirenEnabled: autoSiren);
    }
    notifyListeners();
  }

  Future<void> addOrUpdateContact(EmergencyContact contact) async {
    await _db.insertOrUpdateContact(contact);
    _emergencyContacts = await _db.getContacts();
    notifyListeners();
  }

  Future<void> deleteContact(EmergencyContact contact) async {
    if (contact.id == null) return;
    await _db.deleteContact(contact.id!);
    _emergencyContacts = await _db.getContacts();
    notifyListeners();
  }

  Future<void> pinPrimaryContact(int contactId) async {
    await _db.pinPrimaryContact(contactId);
    _emergencyContacts = await _db.getContacts();
    notifyListeners();
  }

  Future<void> clearPrimaryContacts() async {
    await _db.clearPrimaryContacts();
    _emergencyContacts = await _db.getContacts();
    notifyListeners();
  }

  Future<void> setHasCompletedSetup(bool completed) async {
    await _settingsStorage.setHasCompletedSetup(completed);
    _appSettings = _appSettings.copyWith(hasCompletedSetup: completed);
    notifyListeners();
  }

  Future<void> setHasRequestedInitialPermissions(bool requested) async {
    await _settingsStorage.setHasRequestedInitialPermissions(requested);
    _appSettings =
        _appSettings.copyWith(hasRequestedInitialPermissions: requested);
    notifyListeners();
  }

  Future<void> setSosCountdownSeconds(int seconds) async {
    await _settingsStorage.setSosCountdownSeconds(seconds);
    _appSettings = _appSettings.copyWith(sosCountdownSeconds: seconds);
    notifyListeners();
  }

  Future<void> setSirenEnabled(bool enabled) async {
    await _settingsStorage.setSirenEnabled(enabled, userOverridden: true);
    _appSettings = _appSettings.copyWith(
      sirenEnabled: enabled,
      sirenUserOverridden: true,
    );
    notifyListeners();
  }

  Future<void> setAskGpsBeforeSending(bool ask) async {
    await _settingsStorage.setAskGpsBeforeSending(ask);
    _appSettings = _appSettings.copyWith(askGpsBeforeSending: ask);
    notifyListeners();
  }

  Future<void> setCaregiverModeEnabled(bool enabled) async {
    await _settingsStorage.setCaregiverModeEnabled(enabled);
    _appSettings = _appSettings.copyWith(caregiverModeEnabled: enabled);
    notifyListeners();
  }

  Future<void> setDefaultSosHandoffCall(bool directCall) async {
    await _settingsStorage.setDefaultSosHandoffCall(directCall);
    _appSettings = _appSettings.copyWith(defaultSosHandoffCall: directCall);
    notifyListeners();
  }

  Future<void> setMdrrmoHotline(String hotline) async {
    await _settingsStorage.setMdrrmoHotline(hotline);
    final cleaned = hotline.trim().isEmpty
        ? AppSettings.defaultMdrrmoHotline
        : hotline.trim();
    _appSettings = _appSettings.copyWith(mdrrmoHotline: cleaned);
    notifyListeners();
  }

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  Future<File> _themePrefFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}${Platform.pathSeparator}safe_assist_theme_mode.txt');
  }

  Future<void> loadThemeMode() async {
    try {
      final file = await _themePrefFile();
      if (await file.exists()) {
        final raw = (await file.readAsString()).trim();
        _themeMode = switch (raw) {
          'light' => ThemeMode.light,
          'dark' => ThemeMode.dark,
          _ => ThemeMode.system,
        };
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    try {
      final file = await _themePrefFile();
      final value = switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      };
      await file.writeAsString(value);
    } catch (_) {}
  }
}