enum MobilityProfile {
  mobility('Needs mobility support', true),
  senior('Senior / health support', false),
  general('No special mobility help', false),
  other('Other assistance', false);

  final String displayName;
  final bool defaultSirenEnabled;

  const MobilityProfile(this.displayName, this.defaultSirenEnabled);

  static MobilityProfile fromName(String? name) {
    return MobilityProfile.values.firstWhere(
      (e) => e.name.toUpperCase() == name?.toUpperCase(),
      orElse: () => MobilityProfile.general,
    );
  }
}

enum WhoNeedsHelp {
  me('Me'),
  familyMember('Family'),
  someoneElse('Someone else');

  final String label;

  const WhoNeedsHelp(this.label);

  static WhoNeedsHelp fromName(String? name) {
    return WhoNeedsHelp.values.firstWhere(
      (e) => e.name.toUpperCase() == name?.replaceAll('_', '').toUpperCase(),
      orElse: () => WhoNeedsHelp.me,
    );
  }
}

enum IncidentType {
  medical('Medical emergency'),
  flood('Flood'),
  fire('Fire'),
  landslide('Landslide'),
  other('Other');

  final String label;

  const IncidentType(this.label);

  static IncidentType fromName(String? name) {
    return IncidentType.values.firstWhere(
      (e) => e.name.toUpperCase() == name?.toUpperCase(),
      orElse: () => IncidentType.medical,
    );
  }
}

enum AssistanceNeed {
  medicalCare('Medical care'),
  rescue('Rescue'),
  evacuation('Evacuation'),
  foodAndWater('Food & water'),
  mobilitySupport('Mobility support');

  final String label;

  const AssistanceNeed(this.label);

  static AssistanceNeed? fromName(String? name) {
    if (name == null) return null;
    final normalized = name.replaceAll('_', '').toUpperCase();
    for (final value in AssistanceNeed.values) {
      if (value.name.toUpperCase() == normalized) return value;
    }
    return null;
  }
}
