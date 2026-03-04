import 'package:cloud_firestore/cloud_firestore.dart';

class DiagramScan {
  final String id;
  final String projectId;
  final String diagramUrl;
  final String? thumbnailUrl;
  final String? note;
  final String? fileName;
  final ScanStatus status;
  final double completenessScore;
  final List<ExtractedEntity> entities;
  final List<String> missingFields;
  final Map<String, String> manualFields;
  final String? phaseConfiguration;
  final DateTime? createdAt;
  final DateTime? processedAt;

  const DiagramScan({
    required this.id,
    required this.projectId,
    required this.diagramUrl,
    this.thumbnailUrl,
    this.note,
    this.fileName,
    required this.status,
    this.completenessScore = 0.0,
    this.entities = const [],
    this.missingFields = const [],
    this.manualFields = const {},
    this.phaseConfiguration,
    this.createdAt,
    this.processedAt,
  });

  factory DiagramScan.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return DiagramScan(
      id: doc.id,
      projectId: data['project_id'] as String? ?? '',
      diagramUrl: data['diagram_url'] as String? ?? '',
      thumbnailUrl: data['thumbnail_url'] as String?,
      note: data['note'] as String?,
      fileName: data['file_name'] as String?,
      status: ScanStatus.fromString(data['status'] as String? ?? 'pending'),
      completenessScore:
          (data['completeness_score'] as num?)?.toDouble() ?? 0.0,
      entities:
          (data['entities'] as List<dynamic>?)
              ?.map((e) => ExtractedEntity.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      missingFields:
          (data['missing_fields'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      manualFields:
          (data['manual_fields'] as Map<String, dynamic>?)?.map(
            (key, value) => MapEntry(key, value?.toString() ?? ''),
          ) ??
          {},
      phaseConfiguration: data['phase_configuration'] as String?,
      createdAt: (data['created_at'] as Timestamp?)?.toDate(),
      processedAt: (data['processed_at'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'project_id': projectId,
      'diagram_url': diagramUrl,
      'thumbnail_url': thumbnailUrl,
      'note': note,
      'file_name': fileName,
      'status': status.value,
      'completeness_score': completenessScore,
      'entities': entities.map((e) => e.toMap()).toList(),
      'missing_fields': missingFields,
      'manual_fields': manualFields,
      'phase_configuration': phaseConfiguration,
      'created_at': createdAt,
      'processed_at': processedAt,
    }..removeWhere((key, value) => value == null);
  }

  DiagramScan copyWith({
    String? id,
    String? projectId,
    String? diagramUrl,
    String? thumbnailUrl,
    String? note,
    String? fileName,
    ScanStatus? status,
    double? completenessScore,
    List<ExtractedEntity>? entities,
    List<String>? missingFields,
    Map<String, String>? manualFields,
    String? phaseConfiguration,
    DateTime? createdAt,
    DateTime? processedAt,
  }) {
    return DiagramScan(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      diagramUrl: diagramUrl ?? this.diagramUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      note: note ?? this.note,
      fileName: fileName ?? this.fileName,
      status: status ?? this.status,
      completenessScore: completenessScore ?? this.completenessScore,
      entities: entities ?? this.entities,
      missingFields: missingFields ?? this.missingFields,
      manualFields: manualFields ?? this.manualFields,
      phaseConfiguration: phaseConfiguration ?? this.phaseConfiguration,
      createdAt: createdAt ?? this.createdAt,
      processedAt: processedAt ?? this.processedAt,
    );
  }
}

enum ScanStatus {
  pending,
  processing,
  completed,
  needsReview,
  failed;

  String get value => name;

  static ScanStatus fromString(String value) {
    return ScanStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ScanStatus.pending,
    );
  }
}

class ExtractedEntity {
  final String type;
  final Map<String, dynamic> attributes;
  final Map<String, dynamic>? calculations;
  final BoundingBox? bbox;
  final double confidence;
  final bool verified;

  const ExtractedEntity({
    required this.type,
    required this.attributes,
    this.calculations,
    this.bbox,
    this.confidence = 0.0,
    this.verified = false,
  });

  factory ExtractedEntity.fromMap(Map<String, dynamic> map) {
    return ExtractedEntity(
      type: map['type'] as String? ?? 'unknown',
      attributes: Map<String, dynamic>.from(map['attributes'] as Map? ?? {}),
      calculations: map['calculations'] != null
          ? Map<String, dynamic>.from(map['calculations'] as Map)
          : null,
      bbox: map['bbox'] != null
          ? BoundingBox.fromMap(map['bbox'] as Map<String, dynamic>)
          : null,
      confidence: (map['confidence'] as num?)?.toDouble() ?? 0.0,
      verified: map['verified'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'attributes': attributes,
      'calculations': calculations,
      'bbox': bbox?.toMap(),
      'confidence': confidence,
      'verified': verified,
    }..removeWhere((key, value) => value == null);
  }

  ExtractedEntity copyWith({
    String? type,
    Map<String, dynamic>? attributes,
    BoundingBox? bbox,
    double? confidence,
    bool? verified,
  }) {
    return ExtractedEntity(
      type: type ?? this.type,
      attributes: attributes ?? this.attributes,
      bbox: bbox ?? this.bbox,
      confidence: confidence ?? this.confidence,
      verified: verified ?? this.verified,
    );
  }
}

class BoundingBox {
  final double x;
  final double y;
  final double width;
  final double height;

  const BoundingBox({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  factory BoundingBox.fromMap(Map<String, dynamic> map) {
    return BoundingBox(
      x: (map['x'] as num?)?.toDouble() ?? 0.0,
      y: (map['y'] as num?)?.toDouble() ?? 0.0,
      width: (map['width'] as num?)?.toDouble() ?? 0.0,
      height: (map['height'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {'x': x, 'y': y, 'width': width, 'height': height};
  }
}
