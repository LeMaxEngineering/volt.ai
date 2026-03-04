class MotorCalculation {
  final double hp;
  final int voltage;
  final int phase;
  final String material;
  final String insulationType;
  final String conduitType;
  final String necEdition;
  
  // Calculated values
  double? flc;
  double? requiredAmpacity;
  String? wireSize;
  String? breakerSize;
  String? conduitSize;
  String? groundWire;
  String? aiProcedure;

  MotorCalculation({
    required this.hp,
    required this.voltage,
    required this.phase,
    required this.material,
    required this.insulationType,
    required this.conduitType,
    required this.necEdition,
    this.flc,
    this.requiredAmpacity,
    this.wireSize,
    this.breakerSize,
    this.conduitSize,
    this.groundWire,
    this.aiProcedure,
  });

  Map<String, dynamic> toJson() {
    return {
      'hp': hp,
      'voltage': voltage,
      'phase': phase,
      'material': material,
      'insulation_type': insulationType,
      'conduit_type': conduitType,
      'nec_edition': necEdition,
      'flc': flc,
      'required_ampacity': requiredAmpacity,
      'wire_size': wireSize,
      'breaker_size': breakerSize,
      'conduit_size': conduitSize,
      'ground_wire': groundWire,
      'ai_procedure': aiProcedure,
    };
  }

  factory MotorCalculation.fromJson(Map<String, dynamic> json) {
    return MotorCalculation(
      hp: (json['hp'] as num).toDouble(),
      voltage: json['voltage'] as int,
      phase: json['phase'] as int,
      material: json['material'] as String,
      insulationType: json['insulation_type'] as String,
      conduitType: json['conduit_type'] as String,
      necEdition: json['nec_edition'] as String,
      flc: json['flc'] != null ? (json['flc'] as num).toDouble() : null,
      requiredAmpacity: json['required_ampacity'] != null 
          ? (json['required_ampacity'] as num).toDouble() 
          : null,
      wireSize: json['wire_size'] as String?,
      breakerSize: json['breaker_size'] as String?,
      conduitSize: json['conduit_size'] as String?,
      groundWire: json['ground_wire'] as String?,
      aiProcedure: json['ai_procedure'] as String?,
    );
  }
}
