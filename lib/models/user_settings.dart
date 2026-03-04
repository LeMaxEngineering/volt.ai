class UserSettings {
  final String necEdition;
  final String conductorMaterial;
  final bool hasAcceptedDisclaimer;

  UserSettings({
    required this.necEdition,
    required this.conductorMaterial,
    required this.hasAcceptedDisclaimer,
  });

  UserSettings copyWith({
    String? necEdition,
    String? conductorMaterial,
    bool? hasAcceptedDisclaimer,
  }) {
    return UserSettings(
      necEdition: necEdition ?? this.necEdition,
      conductorMaterial: conductorMaterial ?? this.conductorMaterial,
      hasAcceptedDisclaimer: hasAcceptedDisclaimer ?? this.hasAcceptedDisclaimer,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nec_edition': necEdition,
      'conductor_material': conductorMaterial,
      'has_accepted_disclaimer': hasAcceptedDisclaimer,
    };
  }

  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      necEdition: json['nec_edition'] as String? ?? 'NEC 2023',
      conductorMaterial: json['conductor_material'] as String? ?? 'Copper (Cu)',
      hasAcceptedDisclaimer: json['has_accepted_disclaimer'] as bool? ?? false,
    );
  }

  factory UserSettings.defaults() {
    return UserSettings(
      necEdition: 'NEC 2023',
      conductorMaterial: 'Copper (Cu)',
      hasAcceptedDisclaimer: false,
    );
  }
}
