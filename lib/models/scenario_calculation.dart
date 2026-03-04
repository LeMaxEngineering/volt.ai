class ScenarioBranchInput {
  const ScenarioBranchInput({
    required this.hp,
    required this.distanceFt,
    this.powerFactor = 0.85,
    this.efficiency = 0.90,
  });

  final double hp;
  final double distanceFt;
  final double powerFactor;
  final double efficiency;
}

class ScenarioBranchResult {
  const ScenarioBranchResult({
    required this.index,
    required this.hp,
    required this.distanceFt,
    required this.flc,
    required this.requiredAmpacity,
    required this.wireSize,
    required this.breakerSize,
    required this.conduitSize,
    required this.groundWire,
    required this.voltageDropVolts,
    required this.voltageDropPercent,
    required this.voltageDropOk,
  });

  final int index;
  final double hp;
  final double distanceFt;
  final double flc;
  final double requiredAmpacity;
  final String wireSize;
  final String breakerSize;
  final String conduitSize;
  final String groundWire;
  final double voltageDropVolts;
  final double voltageDropPercent;
  final bool voltageDropOk;
}

class ScenarioResult {
  const ScenarioResult({
    required this.voltage,
    required this.phase,
    required this.material,
    required this.necEdition,
    required this.branches,
    required this.totalFLC,
    required this.feederRequiredAmpacity,
    required this.feederWireSize,
    required this.feederBreakerSize,
    required this.feederConduitSize,
    required this.feederGroundWire,
    required this.totalKW,
    required this.totalKVA,
    required this.generatedAt,
  });

  final int voltage;
  final int phase;
  final String material;
  final String necEdition;
  final List<ScenarioBranchResult> branches;

  final double totalFLC;
  final double feederRequiredAmpacity;
  final String feederWireSize;
  final String feederBreakerSize;
  final String feederConduitSize;
  final String feederGroundWire;
  final double totalKW;
  final double totalKVA;
  final DateTime generatedAt;

  int get motorCount => branches.length;
  bool get allVoltageDropOk => branches.every((b) => b.voltageDropOk);
}
