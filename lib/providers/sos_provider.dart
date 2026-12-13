import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/app_settings.dart';
import '../models/emergency_contact.dart';
import '../repository/safe_assist_repository.dart';
import '../services/communication_service.dart';
import '../services/location_service.dart';
import '../services/siren_service.dart';
import '../utils/emergency_message_formatter.dart';

class SosProvider extends ChangeNotifier {
  final SafeAssistRepository _repo;
  final LocationService _locationService;
  final SirenService _sirenService;

  Timer? _timer;
  int _remainingSeconds = 5;
  int _totalSeconds = 5;
  bool _isCountingDown = false;
  bool _includeGps = true;
  LocationResult _locationResult = const LocationLoading();
  int _gpsErrorEventId = 0;

  SosProvider({
    required SafeAssistRepository repo,
    required LocationService locationService,
    required SirenService sirenService,
  })  : _repo = repo,
        _locationService = locationService,
        _sirenService = sirenService;

  int get remainingSeconds => _remainingSeconds;
  int get totalSeconds => _totalSeconds;
  bool get isCountingDown => _isCountingDown;
  bool get includeGps => _includeGps;
  LocationResult get locationResult => _locationResult;
  int get gpsErrorEventId => _gpsErrorEventId;
  ValueListenable<bool> get sirenPlayingListenable => _sirenService.isPlaying;
  bool get isSirenPlaying => _sirenService.isPlaying.value;

  EmergencyContact? get primaryContact =>
      _repo.emergencyContacts
          .where((c) => c.isPrimary && c.phoneNumber.trim().isNotEmpty)
          .firstOrNull ??
      _repo.emergencyContacts
          .where((c) => c.phoneNumber.trim().isNotEmpty)
          .firstOrNull;

  String get formattedSosMessage => EmergencyMessageFormatter.formatSosMessage(
        profile: _repo.userProfile,
        caregiverMode: _repo.appSettings.caregiverModeEnabled,
        locationResult: _locationResult,
        includeGps: _includeGps,
      );

  void startCountdown({required VoidCallback onFinished}) {
    _timer?.cancel();
    _totalSeconds = _repo.appSettings.sosCountdownSeconds;
    _includeGps = true;
    refreshLocation();

    if (_totalSeconds <= 0) {
      _remainingSeconds = 0;
      _isCountingDown = false;
      if (_repo.appSettings.sirenEnabled) {
        _sirenService.startSiren().then((_) => notifyListeners());
      }
      notifyListeners();
      Future.microtask(onFinished);
      return;
    }

    _remainingSeconds = _totalSeconds;
    _isCountingDown = true;
    notifyListeners();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 1) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        timer.cancel();
        _remainingSeconds = 0;
        _isCountingDown = false;
        if (_repo.appSettings.sirenEnabled) {
          _sirenService.startSiren().then((_) => notifyListeners());
        }
        notifyListeners();
        onFinished();
      }
    });
  }

  Future<void> cancelCountdown() async {
    _timer?.cancel();
    _isCountingDown = false;
    await _sirenService.stopSiren();
    notifyListeners();
  }

  Future<void> toggleIncludeGps(bool value) async {
    _includeGps = value;
    notifyListeners();
    if (value && _locationResult is! LocationAvailable) {
      await refreshLocation();
    }
  }

  Future<void> refreshLocation() async {
    _locationResult = const LocationLoading();
    notifyListeners();
    final result = await _locationService.getCurrentOrLastKnownLocation();
    _locationResult = result;
    if (result is LocationUnavailable) {
      _includeGps = false;
      _gpsErrorEventId++;
    }
    notifyListeners();
  }

  Future<ActionResult> openLocationSettings() {
    return _locationService.openBestLocationSettings();
  }

  Future<void> stopSiren() async {
    await _sirenService.stopSiren();
    notifyListeners();
  }

  Future<ActionResult> toggleTestSiren() async {
    if (_sirenService.isPlaying.value) {
      await _sirenService.stopSiren();
      notifyListeners();
      return const ActionSuccess();
    } else {
      final res = await _sirenService.startSiren();
      notifyListeners();
      return res;
    }
  }

  Future<ActionResult> sendPreFilledSms() {
    final hotline = _repo.appSettings.mdrrmoHotline.trim();
    return CommunicationService.openSmsApp(
      [if (hotline.isNotEmpty) hotline],
      formattedSosMessage,
    );
  }

  Future<ActionResult> sendSmsToPrimaryContact() {
    final contact = primaryContact;
    if (contact == null) {
      return Future.value(
        const ActionError('No trusted contact assigned.'),
      );
    }
    return CommunicationService.openSmsApp(
      [contact.phoneNumber.trim()],
      formattedSosMessage,
    );
  }

  Future<ActionResult> callMdrrmo() {
    return CommunicationService.openDialer(_repo.appSettings.mdrrmoHotline);
  }

  Future<ActionResult> copySosText() {
    return CommunicationService.copyToClipboard(formattedSosMessage);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}