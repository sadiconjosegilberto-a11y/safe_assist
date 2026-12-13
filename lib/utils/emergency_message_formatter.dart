import '../models/app_settings.dart';
import '../models/emergency_report.dart';
import '../models/enums.dart';
import '../models/user_profile.dart';
import 'date_time_utils.dart';

class EmergencyMessageFormatter {
  static String formatSosMessage({
    required UserProfile profile,
    required bool caregiverMode,
    required LocationResult? locationResult,
    required bool includeGps,
  }) {
    final buffer = StringBuffer()
      ..writeln('EMERGENCY HELP NEEDED (SafeAssist)');

    final whoText = caregiverMode
        ? 'Someone else'
        : (profile.fullName.trim().isNotEmpty ? profile.fullName : 'Me');
    buffer.writeln('Who: $whoText');

    if (profile.contactNumber.trim().isNotEmpty) {
      buffer.writeln('Callback #: ${profile.contactNumber}');
    }

    final availableGps =
        (includeGps && locationResult is LocationAvailable) ? locationResult : null;

    if (caregiverMode) {
      buffer.writeln(
        availableGps != null
            ? 'Where: See GPS coordinates'
            : 'Where: Location not specified',
      );
    } else {
      buffer.writeln('Where: ${profile.formattedLocation()}');
    }

    if (availableGps != null) {
      buffer.writeln('GPS: ${availableGps.toCompactText()}');
    }

    if (!caregiverMode) {
      final needsList = <String>[
        if (profile.mobilityProfile != MobilityProfile.general)
          profile.mobilityProfile.displayName,
        if (profile.assistanceNotes.trim().isNotEmpty) profile.assistanceNotes,
      ];
      if (needsList.isNotEmpty) {
        buffer.writeln('Needs: ${needsList.join(' | ')}');
      }
    }

    return buffer.toString().trim();
  }

  static String formatPreparedReport({
    required EmergencyReport report,
    required UserProfile profile,
    LocationResult? locationResult,
    bool includeGps = false,
  }) {
    final buffer = StringBuffer()..writeln('EMERGENCY REPORT (SafeAssist)');

    final whoBuffer = StringBuffer(report.whoNeedsHelp.label);
    if (report.whoNeedsHelp == WhoNeedsHelp.me &&
        profile.fullName.trim().isNotEmpty) {
      whoBuffer.write(' (${profile.fullName})');
    } else if (report.personName.trim().isNotEmpty) {
      whoBuffer.write(' (${report.personName})');
    }
    buffer.writeln('Who: $whoBuffer');

    if (report.whoNeedsHelp == WhoNeedsHelp.me &&
        profile.contactNumber.trim().isNotEmpty) {
      buffer.writeln('Callback #: ${profile.contactNumber}');
    }

    final locationParts = <String>[
      if (report.barangay.trim().isNotEmpty) report.barangay.trim(),
      if (report.purok.trim().isNotEmpty) report.purok.trim(),
      if (report.street.trim().isNotEmpty) report.street.trim(),
      if (report.landmark.trim().isNotEmpty) 'Near ${report.landmark.trim()}',
      if (report.householdDescription.trim().isNotEmpty)
        report.householdDescription.trim(),
    ];
    final whereText = locationParts.isEmpty
        ? 'Unknown / Not specified'
        : locationParts.join(', ');
    buffer.writeln('Where: $whereText');

    final availableGps =
        (includeGps && locationResult is LocationAvailable) ? locationResult : null;
    if (availableGps != null) {
      buffer.writeln('GPS: ${availableGps.toCompactText()}');
    }

    buffer.writeln('What: ${report.incidentType.label}');
    buffer.writeln('When: ${DateTimeUtils.formatTimestamp(report.occurredAtMillis)}');

    final needsText = report.assistanceNeeds.isEmpty
        ? 'Not specified'
        : report.assistanceNeeds.map((e) => e.label).join(', ');
    buffer.writeln('Assistance Needs: $needsText');

    if (report.extraDetails.trim().isNotEmpty) {
      buffer.writeln('Extra Details: ${report.extraDetails}');
    }

    return buffer.toString().trim();
  }
}