class EmergencyContact {
  final int? id;
  final String name;
  final String relationshipOrRole;
  final String phoneNumber;
  final bool isPrimary;

  const EmergencyContact({
    this.id,
    required this.name,
    required this.relationshipOrRole,
    required this.phoneNumber,
    this.isPrimary = false,
  });

  EmergencyContact copyWith({
    int? id,
    String? name,
    String? relationshipOrRole,
    String? phoneNumber,
    bool? isPrimary,
  }) {
    return EmergencyContact(
      id: id ?? this.id,
      name: name ?? this.name,
      relationshipOrRole: relationshipOrRole ?? this.relationshipOrRole,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'relationshipOrRole': relationshipOrRole,
        'phoneNumber': phoneNumber,
        'isPrimary': isPrimary ? 1 : 0,
      };

  factory EmergencyContact.fromMap(Map<String, dynamic> map) =>
      EmergencyContact(
        id: map['id'] as int?,
        name: (map['name'] as String?) ?? '',
        relationshipOrRole: (map['relationshipOrRole'] as String?) ?? '',
        phoneNumber: (map['phoneNumber'] as String?) ?? '',
        isPrimary: ((map['isPrimary'] as int?) ?? 0) == 1,
      );
}
