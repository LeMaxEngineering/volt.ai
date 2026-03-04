import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/diagram_scan.dart';
import '../models/project.dart';
import '../services/firebase_service.dart';

class ProjectProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  User? _user;
  bool _isLoading = false;
  List<ProjectRecord> _projects = [];
  final Map<String, List<DiagramScan>> _diagramScans = {};
  final Map<String, List<ProjectCalculation>> _calculations = {};
  final Map<String, bool> _scanLoading = {};
  final Map<String, bool> _calcLoading = {};
  final Set<String> _loadedScanProjects = {};
  final Set<String> _loadedCalcProjects = {};

  bool get isLoading => _isLoading;
  List<ProjectRecord> get projects => List.unmodifiable(_projects);
  bool get hasUser => _user != null;
  List<DiagramScan> diagramScansFor(String projectId) =>
      List.unmodifiable(_diagramScans[projectId] ?? const []);
  List<ProjectCalculation> calculationsFor(String projectId) =>
      List.unmodifiable(_calculations[projectId] ?? const []);
  bool isDiagramLoading(String projectId) => _scanLoading[projectId] ?? false;
  bool isCalcLoading(String projectId) => _calcLoading[projectId] ?? false;
  bool hasLoadedScans(String projectId) =>
      _loadedScanProjects.contains(projectId);
  bool hasLoadedCalcs(String projectId) =>
      _loadedCalcProjects.contains(projectId);

  void updateUser(User? user) {
    if (_user?.uid == user?.uid) {
      _user = user;
      return;
    }

    _user = user;
    _projects = [];
    _diagramScans.clear();
    _calculations.clear();
    _scanLoading.clear();
    _calcLoading.clear();
    _loadedScanProjects.clear();
    _loadedCalcProjects.clear();
    notifyListeners();

    if (_user != null) {
      loadProjects();
    }
  }

  Stream<List<DiagramScan>> diagramScansStream(String projectId) {
    if (_user == null) {
      return Stream.value(const []);
    }
    return _firebaseService.diagramScansStream(projectId);
  }

  Future<void> deleteDiagramScan({
    required String projectId,
    required String scanId,
    String? fileName,
  }) async {
    try {
      await _firebaseService.deleteDiagramScan(
        projectId: projectId,
        scanId: scanId,
        fileName: fileName,
      );

      final scans = _diagramScans[projectId];
      if (scans != null) {
        _diagramScans[projectId] = scans
            .where((scan) => scan.id != scanId)
            .toList(growable: false);
      }

      final projectIndex = _projects.indexWhere((p) => p.id == projectId);
      if (projectIndex != -1) {
        final project = _projects[projectIndex];
        final updatedCount = project.diagramCount > 0
            ? project.diagramCount - 1
            : 0;

        _projects[projectIndex] = ProjectRecord(
          id: project.id,
          name: project.name,
          code: project.code,
          location: project.location,
          calculationCount: project.calculationCount,
          diagramCount: updatedCount,
          createdAt: project.createdAt,
        );
      }

      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> triggerDiagramParsing({
    required String projectId,
    required String scanId,
  }) async {
    if (_user == null) return;

    await _firebaseService.triggerDiagramParsing(
      scanId: scanId,
      projectId: projectId,
    );
  }

  Future<void> updateManualFields({
    required String projectId,
    required String scanId,
    required Map<String, String> fields,
    String? phaseConfiguration,
  }) async {
    if (_user == null) return;

    await _firebaseService.updateDiagramManualFields(
      projectId: projectId,
      scanId: scanId,
      fields: fields,
      phaseConfiguration: phaseConfiguration,
    );
    notifyListeners();
  }

  Future<void> loadProjects() async {
    if (_user == null) {
      _projects = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      _projects = await _firebaseService.fetchProjects();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ProjectRecord?> createProject({
    required String name,
    String? code,
    String? location,
  }) async {
    if (_user == null) return null;

    _isLoading = true;
    notifyListeners();

    try {
      final project = await _firebaseService.createProject(
        name: name,
        code: code,
        location: location,
      );
      if (project != null) {
        _projects = [project, ..._projects];
      }
      return project;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadDiagramScans(String projectId) async {
    if (_user == null) return;

    _scanLoading[projectId] = true;
    notifyListeners();

    try {
      _diagramScans[projectId] = await _firebaseService.fetchDiagramScans(
        projectId,
      );
      _loadedScanProjects.add(projectId);
    } finally {
      _scanLoading[projectId] = false;
      notifyListeners();
    }
  }

  Future<void> loadProjectCalculations(String projectId) async {
    if (_user == null) return;

    _calcLoading[projectId] = true;
    notifyListeners();

    try {
      _calculations[projectId] = await _firebaseService
          .fetchProjectCalculations(projectId);
      _loadedCalcProjects.add(projectId);
    } finally {
      _calcLoading[projectId] = false;
      notifyListeners();
    }
  }

  Future<DiagramScan?> createDiagramScan({
    required String projectId,
    required String diagramUrl,
    String? thumbnailUrl,
  }) async {
    if (_user == null) return null;

    _scanLoading[projectId] = true;
    notifyListeners();

    try {
      final scan = await _firebaseService.createDiagramScan(
        projectId: projectId,
        diagramUrl: diagramUrl,
        thumbnailUrl: thumbnailUrl,
      );
      if (scan != null) {
        final existing = _diagramScans[projectId] ?? [];
        _diagramScans[projectId] = [scan, ...existing];
        _loadedScanProjects.add(projectId);

        final projectIndex = _projects.indexWhere((p) => p.id == projectId);
        if (projectIndex != -1) {
          final project = _projects[projectIndex];
          _projects[projectIndex] = ProjectRecord(
            id: project.id,
            name: project.name,
            code: project.code,
            location: project.location,
            calculationCount: project.calculationCount,
            diagramCount: project.diagramCount + 1,
            createdAt: project.createdAt,
          );
        }
      }
      return scan;
    } finally {
      _scanLoading[projectId] = false;
      notifyListeners();
    }
  }

  Future<void> uploadBlueprintData({
    required String projectId,
    required Uint8List bytes,
    required String fileName,
    String? note,
  }) async {
    if (_user == null) {
      throw Exception('You must be signed in to upload diagrams.');
    }

    _scanLoading[projectId] = true;
    notifyListeners();

    try {
      final contentType = _contentTypeForFileName(fileName);
      final url = await _firebaseService.uploadDiagramBytes(
        projectId: projectId,
        data: bytes,
        fileName: fileName,
        contentType: contentType,
      );
      if (url == null) {
        throw Exception('Failed to upload diagram');
      }

      final scan = await _firebaseService.createDiagramScan(
        projectId: projectId,
        diagramUrl: url,
        fileName: fileName,
        note: note,
      );

      if (scan != null) {
        final existing = _diagramScans[projectId] ?? [];
        _diagramScans[projectId] = [scan, ...existing];
        _loadedScanProjects.add(projectId);

        final projectIndex = _projects.indexWhere((p) => p.id == projectId);
        if (projectIndex != -1) {
          final p = _projects[projectIndex];
          _projects[projectIndex] = ProjectRecord(
            id: p.id,
            name: p.name,
            code: p.code,
            location: p.location,
            calculationCount: p.calculationCount,
            diagramCount: p.diagramCount + 1,
            createdAt: p.createdAt,
          );
        }

        await _firebaseService.triggerDiagramParsing(
          scanId: scan.id,
          projectId: projectId,
        );
      }
    } finally {
      _scanLoading[projectId] = false;
      notifyListeners();
    }
  }

  static String _contentTypeForFileName(String fileName) {
    final ext = fileName.split('.').last.toLowerCase();
    switch (ext) {
      case 'pdf':
        return 'application/pdf';
      case 'png':
        return 'image/png';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'gif':
        return 'image/gif';
      case 'bmp':
        return 'image/bmp';
      case 'webp':
        return 'image/webp';
      case 'tiff':
      case 'tif':
        return 'image/tiff';
      default:
        return 'application/octet-stream';
    }
  }

  Future<ProjectCalculation?> createProjectCalculation({
    required String projectId,
    required String calcType,
    required Map<String, dynamic> inputs,
    required Map<String, dynamic> results,
    String? status,
  }) async {
    if (_user == null) return null;

    _calcLoading[projectId] = true;
    notifyListeners();

    try {
      final calc = await _firebaseService.createProjectCalculation(
        projectId: projectId,
        calcType: calcType,
        inputs: inputs,
        results: results,
        status: status,
      );
      if (calc != null) {
        // Find project and update its calculation count locally
        final projectIndex = _projects.indexWhere((p) => p.id == projectId);
        if (projectIndex != -1) {
          final p = _projects[projectIndex];
          _projects[projectIndex] = ProjectRecord(
            id: p.id,
            name: p.name,
            code: p.code,
            location: p.location,
            calculationCount: p.calculationCount + 1,
            diagramCount: p.diagramCount,
            createdAt: p.createdAt,
          );
        }

        final existing = _calculations[projectId] ?? [];
        _calculations[projectId] = [calc, ...existing];
        _loadedCalcProjects.add(projectId);
      }
      return calc;
    } finally {
      _calcLoading[projectId] = false;
      notifyListeners();
    }
  }
}
