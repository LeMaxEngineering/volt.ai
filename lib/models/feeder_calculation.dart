class FeederCalculation {
  final double loadKva;
  final int voltage;
  final int phase;
  final String material;
  final String insulationType;
  final String conduitType;
  final String necEdition;
  final bool isContinuous;
  final String demandCategory;

  // Calculated values
  double? requiredAmpacity;
  String? wireSize;
  String? breakerSize;
  String? conduitSize;
  String? groundWire;
  String? aiProcedure;

  FeederCalculation({
    required this.loadKva,
    required this.voltage,
    required this.phase,
    required this.material,
    required this.insulationType,
    required this.conduitType,
    required this.necEdition,
    this.isContinuous = true,
    this.demandCategory = 'general',
    this.requiredAmpacity,
    this.wireSize,
    this.breakerSize,
    this.conduitSize,
    this.groundWire,
    this.aiProcedure,
  });

  Map<String, dynamic> toJson() {
    return {
      'load_kva': loadKva,
      'voltage': voltage,
      'phase': phase,
      'material': material,
      'insulation_type': insulationType,
      'conduit_type': conduitType,
      'nec_edition': necEdition,
      'is_continuous': isContinuous,
      'demand_category': demandCategory,
      'required_ampacity': requiredAmpacity,
      'wire_size': wireSize,
      'breaker_size': breakerSize,
      'conduit_size': conduitSize,
      'ground_wire': groundWire,
      'ai_procedure': aiProcedure,
      'calculation_type': 'feeder',
    };
  }
}
