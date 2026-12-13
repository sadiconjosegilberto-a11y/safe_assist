import 'enums.dart';

class UserProfile {
  final int id;
  final String fullName;
  final String contactNumber;
  final String barangay;
  final String purok;
  final String streetOrHousehold;
  final String landmark;
  final MobilityProfile mobilityProfile;
  final String assistanceNotes;

  const UserProfile({
    this.id = 1,
    this.fullName = '',
    this.contactNumber = '',
    this.barangay = '',
    this.purok = '',
    this.streetOrHousehold = '',
    this.landmark = '',
    this.mobilityProfile = MobilityProfile.general,
    this.assistanceNotes = '',
  });

  String formattedLocation() {
    final parts = <String>[
      if (barangay.trim().isNotEmpty) barangay.trim(),
      if (purok.trim().isNotEmpty) purok.trim(),
      if (streetOrHousehold.trim().isNotEmpty) streetOrHousehold.trim(),
      if (landmark.trim().isNotEmpty) 'Near ${landmark.trim()}',
    ];
    return parts.isEmpty ? 'No saved address' : parts.join(', ');
  }

  UserProfile copyWith({
    int? id,
    String? fullName,
    String? contactNumber,
    String? barangay,
    String? purok,
    String? streetOrHousehold,
    String? landmark,
    MobilityProfile? mobilityProfile,
    String? assistanceNotes,
  }) {
    return UserProfile(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      contactNumber: contactNumber ?? this.contactNumber,
      barangay: barangay ?? this.barangay,
      purok: purok ?? this.purok,
      streetOrHousehold: streetOrHousehold ?? this.streetOrHousehold,
      landmark: landmark ?? this.landmark,
      mobilityProfile: mobilityProfile ?? this.mobilityProfile,
      assistanceNotes: assistanceNotes ?? this.assistanceNotes,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'fullName': fullName,
        'contactNumber': contactNumber,
        'barangay': barangay,
        'purok': purok,
        'streetOrHousehold': streetOrHousehold,
        'landmark': landmark,
        'mobilityProfile': mobilityProfile.name,
        'assistanceNotes': assistanceNotes,
      };

  factory UserProfile.fromMap(Map<String, dynamic> map) => UserProfile(
        id: (map['id'] as int?) ?? 1,
        fullName: (map['fullName'] as String?) ?? '',
        contactNumber: (map['contactNumber'] as String?) ?? '',
        barangay: (map['barangay'] as String?) ?? '',
        purok: (map['purok'] as String?) ?? '',
        streetOrHousehold: (map['streetOrHousehold'] as String?) ?? '',
        landmark: (map['landmark'] as String?) ?? '',
        mobilityProfile:
            MobilityProfile.fromName(map['mobilityProfile'] as String?),
        assistanceNotes: (map['assistanceNotes'] as String?) ?? '',
      );
}
