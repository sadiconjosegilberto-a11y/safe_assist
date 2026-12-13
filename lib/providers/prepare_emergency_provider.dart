import 'package:flutter/foundation.dart';
import '../models/app_settings.dart';
import '../models/emergency_report.dart';
import '../models/enums.dart';
import '../repository/safe_assist_repository.dart';
import '../services/communication_service.dart';
import '../services/location_service.dart';
import '../utils/emergency_message_formatter.dart';

class PrepareEmergencyProvider extends ChangeNotifier {
  final SafeAssistRepository _repo;
  final LocationService _locationService;

  late EmergencyReport _report;
  bool _includeGps = false;
  LocationResult _locationResult = const LocationLoading();
  int _gpsErrorEventId = 0;

  PrepareEmergencyProvider({
    required SafeAssistRepository repo,
    LocationService? locationService,
  })  : _repo = repo,
        _locationService = locationService ?? LocationService() {
    resetFromProfile();
  }

  EmergencyReport get report => _report;
  bool get includeGps => _includeGps;
  LocationResult get locationResult => _locationResult;
  int get gpsErrorEventId => _gpsErrorEventId;

  String get formattedReport => EmergencyMessageFormatter.formatPreparedReport(
        report: _report,
        profile: _repo.userProfile,
        locationResult: _locationResult,
        includeGps: _includeGps,
      );

  List<AssistanceNeed> _profileInitialNeeds() {
    final profile = _repo.userProfile;
    return <AssistanceNeed>[
      if (profile.mobilityProfile == MobilityProfile.mobility)
        AssistanceNeed.mobilitySupport,
      if (profile.mobilityProfile == MobilityProfile.senior)
        AssistanceNeed.medicalCare,
    ];
  }

  void resetFromProfile() {
    final profile = _repo.userProfile;
    final caregiver = _repo.appSettings.caregiverModeEnabled;

    _includeGps = caregiver;
    _report = EmergencyReport(
      whoNeedsHelp:
          caregiver ? WhoNeedsHelp.someoneElse : WhoNeedsHelp.me,
      personName: caregiver ? '' : profile.fullName,
      barangay: caregiver ? '' : profile.barangay,
      purok: caregiver ? '' : profile.purok,
      street: caregiver ? '' : profile.streetOrHousehold,
      landmark: caregiver ? '' : profile.landmark,
      incidentType: IncidentType.medical,
      assistanceNeeds: caregiver ? const [] : _profileInitialNeeds(),
      extraDetails: caregiver ? '' : profile.assistanceNotes,
      occurredAtMillis: DateTime.now().millisecondsSinceEpoch,
    );
    notifyListeners();
    if (_includeGps) {
      refreshLocation();
    }
  }

  void setWhoNeedsHelp(WhoNeedsHelp who) {
    final profile = _repo.userProfile;
    if (who == WhoNeedsHelp.me) {
      _report = _report.copyWith(
        whoNeedsHelp: who,
        personName: profile.fullName,
        barangay: profile.barangay,
        purok: profile.purok,
        street: profile.streetOrHousehold,
        landmark: profile.landmark,
        assistanceNeeds: _profileInitialNeeds(),
        extraDetails: profile.assistanceNotes,
      );
    } else {
      // Never carry over the user's personal profile data for Family or Someone else
      _report = _report.copyWith(
        whoNeedsHelp: who,
        personName: '',
        barangay: '',
        purok: '',
        street: '',
        landmark: '',
        assistanceNeeds: const [],
        extraDetails: '',
      );
    }
    notifyListeners();
  }

  Future<void> toggleIncludeGps(bool enabled) async {
    _includeGps = enabled;
    notifyListeners();
    if (enabled) {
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

  void setPersonName(String value) {
    _report = _report.copyWith(personName: value);
    notifyListeners();
  }

  void setBarangay(String value) {
    _report = _report.copyWith(barangay: value, purok: '');
    notifyListeners();
  }

  void setPurok(String value) {
    _report = _report.copyWith(purok: value);
    notifyListeners();
  }

  void setStreet(String value) {
    _report = _report.copyWith(street: value);
    notifyListeners();
  }

  void setLandmark(String value) {
    _report = _report.copyWith(landmark: value);
    notifyListeners();
  }

  void setIncidentType(IncidentType type) {
    _report = _report.copyWith(incidentType: type);
    notifyListeners();
  }

  void toggleAssistanceNeed(AssistanceNeed need) {
    final updated = List<AssistanceNeed>.from(_report.assistanceNeeds);
    if (updated.contains(need)) {
      updated.remove(need);
    } else {
      updated.add(need);
    }
    _report = _report.copyWith(assistanceNeeds: updated);
    notifyListeners();
  }

  void setExtraDetails(String value) {
    _report = _report.copyWith(extraDetails: value);
    notifyListeners();
  }

  void setOccurredAtMillis(int millis) {
    _report = _report.copyWith(occurredAtMillis: millis);
    notifyListeners();
  }

  Future<ActionResult> copyReportText() {
    return CommunicationService.copyToClipboard(formattedReport);
  }

  Future<ActionResult> callMdrrmo() {
    return CommunicationService.openDialer(_repo.appSettings.mdrrmoHotline);
  }
}