import 'enums.dart';

class EmergencyReport {
  final WhoNeedsHelp whoNeedsHelp;
  final String personName;
  final String barangay;
  final String purok;
  final String street;
  final String landmark;
  final String householdDescription;
  final IncidentType incidentType;
  final List<AssistanceNeed> assistanceNeeds;
  final String extraDetails;
  final int occurredAtMillis;

  EmergencyReport({
    this.whoNeedsHelp = WhoNeedsHelp.me,
    this.personName = '',
    this.barangay = '',
    this.purok = '',
    this.street = '',
    this.landmark = '',
    this.householdDescription = '',
    this.incidentType = IncidentType.medical,
    this.assistanceNeeds = const [],
    this.extraDetails = '',
    int? occurredAtMillis,
  }) : occurredAtMillis =
            occurredAtMillis ?? DateTime.now().millisecondsSinceEpoch;

  EmergencyReport copyWith({
    WhoNeedsHelp? whoNeedsHelp,
    String? personName,
    String? barangay,
    String? purok,
    String? street,
    String? landmark,
    String? householdDescription,
    IncidentType? incidentType,
    List<AssistanceNeed>? assistanceNeeds,
    String? extraDetails,
    int? occurredAtMillis,
  }) {
    return EmergencyReport(
      whoNeedsHelp: whoNeedsHelp ?? this.whoNeedsHelp,
      personName: personName ?? this.personName,
      barangay: barangay ?? this.barangay,
      purok: purok ?? this.purok,
      street: street ?? this.street,
      landmark: landmark ?? this.landmark,
      householdDescription: householdDescription ?? this.householdDescription,
      incidentType: incidentType ?? this.incidentType,
      assistanceNeeds: assistanceNeeds ?? this.assistanceNeeds,
      extraDetails: extraDetails ?? this.extraDetails,
      occurredAtMillis: occurredAtMillis ?? this.occurredAtMillis,
    );
  }
}
