import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/app_settings.dart';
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
  ValueListenable<bool> get sirenPlayingListenable => _sirenService.isPlaying;
  bool get isSirenPlaying => _sirenService.isPlaying.value;

  String get formattedSosMessage => EmergencyMessageFormatter.formatSosMessage(
        profile: _repo.userProfile,
        caregiverMode: _repo.appSettings.caregiverModeEnabled,
        locationResult: _locationResult,
        includeGps: _includeGps,
      );

  List<String> get smsRecipients {
    final hotline = _repo.appSettings.mdrrmoHotline.trim();
    final primaryContact = _repo.emergencyContacts
        .where((c) => c.isPrimary && c.phoneNumber.trim().isNotEmpty)
        .map((c) => c.phoneNumber.trim())
        .firstOrNull;
    return [
      if (hotline.isNotEmpty) hotline,
      if (primaryContact != null) primaryContact,
    ];
  }

  void startCountdown({required VoidCallback onFinished}) {
    _timer?.cancel();
    _totalSeconds = _repo.appSettings.sosCountdownSeconds;
    _remainingSeconds = _totalSeconds;
    _isCountingDown = true;
    _includeGps = true;

    if (_repo.appSettings.sirenEnabled) {
      _sirenService.startSiren();
    }
    refreshLocation();
    notifyListeners();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 1) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        timer.cancel();
        _remainingSeconds = 0;
        _isCountingDown = false;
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

  void toggleIncludeGps(bool value) {
    _includeGps = value;
    notifyListeners();
  }

  Future<void> refreshLocation() async {
    _locationResult = const LocationLoading();
    notifyListeners();
    _locationResult = await _locationService.getCurrentOrLastKnownLocation();
    notifyListeners();
  }

  Future<void> stopSiren() async {
    await _sirenService.stopSiren();
    notifyListeners();
  }

  Future<void> toggleTestSiren() async {
    if (_sirenService.isPlaying.value) {
      await _sirenService.stopSiren();
    } else {
      await _sirenService.startSiren();
    }
    notifyListeners();
  }

  Future<ActionResult> sendPreFilledSms() {
    return CommunicationService.openSmsApp(smsRecipients, formattedSosMessage);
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