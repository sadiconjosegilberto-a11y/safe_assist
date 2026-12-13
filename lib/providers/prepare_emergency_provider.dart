import 'package:flutter/foundation.dart';
import '../models/emergency_report.dart';
import '../models/enums.dart';
import '../repository/safe_assist_repository.dart';
import '../services/communication_service.dart';
import '../utils/emergency_message_formatter.dart';

class PrepareEmergencyProvider extends ChangeNotifier {
  final SafeAssistRepository _repo;
  late EmergencyReport _report;

  PrepareEmergencyProvider({required SafeAssistRepository repo})
      : _repo = repo {
    resetFromProfile();
  }

  EmergencyReport get report => _report;

  String get formattedReport => EmergencyMessageFormatter.formatPreparedReport(
        report: _report,
        profile: _repo.userProfile,
      );

  void resetFromProfile() {
    final profile = _repo.userProfile;
    final caregiver = _repo.appSettings.caregiverModeEnabled;
    final initialNeeds = <AssistanceNeed>[
      if (!caregiver && profile.mobilityProfile == MobilityProfile.mobility)
        AssistanceNeed.mobilitySupport,
      if (!caregiver && profile.mobilityProfile == MobilityProfile.senior)
        AssistanceNeed.medicalCare,
    ];

    _report = EmergencyReport(
      whoNeedsHelp:
          caregiver ? WhoNeedsHelp.someoneElse : WhoNeedsHelp.me,
      personName: caregiver ? '' : profile.fullName,
      barangay: caregiver ? '' : profile.barangay,
      purok: caregiver ? '' : profile.purok,
      street: caregiver ? '' : profile.streetOrHousehold,
      landmark: caregiver ? '' : profile.landmark,
      incidentType: IncidentType.medical,
      assistanceNeeds: initialNeeds,
      extraDetails: caregiver ? '' : profile.assistanceNotes,
      occurredAtMillis: DateTime.now().millisecondsSinceEpoch,
    );
    notifyListeners();
  }

  void setWhoNeedsHelp(WhoNeedsHelp who) {
    final profile = _repo.userProfile;
    if (who == WhoNeedsHelp.me) {
      _report = _report.copyWith(
        whoNeedsHelp: who,
        personName: profile.fullName,
        barangay:
            _report.barangay.isEmpty ? profile.barangay : _report.barangay,
        purok: _report.purok.isEmpty ? profile.purok : _report.purok,
        street: _report.street.isEmpty
            ? profile.streetOrHousehold
            : _report.street,
        landmark:
            _report.landmark.isEmpty ? profile.landmark : _report.landmark,
      );
    } else {
      _report = _report.copyWith(
        whoNeedsHelp: who,
        personName:
            _report.personName == profile.fullName ? '' : _report.personName,
      );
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