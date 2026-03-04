import 'package:cloud_firestore/cloud_firestore.dart';

class ProjectRecord {
  final String id;
  final String name;
  final String? code;
  final String? location;
  final int calculationCount;
  final int diagramCount;
  final DateTime? createdAt;

  const ProjectRecord({
    required this.id,
    required this.name,
    this.code,
    this.location,
    this.calculationCount = 0,
    this.diagramCount = 0,
    this.createdAt,
  });

  factory ProjectRecord.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final createdAt = data['created_at'];
    return ProjectRecord(
      id: doc.id,
      name: (data['name'] as String?)?.trim() ?? 'Untitled Project',
      code: (data['code'] as String?)?.trim(),
      location: (data['location'] as String?)?.trim(),
      calculationCount: (data['calculation_count'] as num?)?.toInt() ?? 0,
      diagramCount: (data['diagram_count'] as num?)?.toInt() ?? 0,
      createdAt: createdAt is Timestamp ? createdAt.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'code': code,
      'location': location,
      'calculation_count': calculationCount,
      'diagram_count': diagramCount,
      'created_at': createdAt,
    }..removeWhere((key, value) => value == null);
  }
}

class ProjectCalculation {
  final String id;
  final String projectId;
  final String calcType; // 'motor', 'feeder', 'voltage_drop'
  final Map<String, dynamic> inputs;
  final Map<String, dynamic> results;
  final DateTime? createdAt;
  final String? status; // 'PASS', 'FAIL'

  const ProjectCalculation({
    required this.id,
    required this.projectId,
    required this.calcType,
    required this.inputs,
    required this.results,
    this.createdAt,
    this.status,
  });

  factory ProjectCalculation.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    final createdAt = data['created_at'];
    return ProjectCalculation(
      id: doc.id,
      projectId: data['project_id'] ?? '',
      calcType: data['calc_type'] ?? 'unknown',
      inputs: Map<String, dynamic>.from(data['inputs'] ?? {}),
      results: Map<String, dynamic>.from(data['results'] ?? {}),
      createdAt: createdAt is Timestamp ? createdAt.toDate() : null,
      status: data['status'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'project_id': projectId,
      'calc_type': calcType,
      'inputs': inputs,
      'results': results,
      'created_at': FieldValue.serverTimestamp(),
      'status': status,
    }..removeWhere((key, value) => value == null);
  }
}
