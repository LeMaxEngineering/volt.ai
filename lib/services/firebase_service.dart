import 'dart:convert';
import 'dart:io';
import 'dart:developer' as dev;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../models/diagram_scan.dart';
import '../models/project.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  // Firebase instances are fetched lazily so Firebase.initializeApp has time to run
  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  FirebaseStorage get _storage => FirebaseStorage.instance;
  FirebaseFunctions get _functions => FirebaseFunctions.instance;
  GoogleSignIn get _googleSignIn => _googleSignInInstance ??= GoogleSignIn();

  GoogleSignIn? _googleSignInInstance;

  // Getters
  FirebaseAuth get auth => _auth;
  FirebaseFirestore get firestore => _firestore;
  FirebaseStorage get storage => _storage;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign in with Google
  Future<User?> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        debugPrint('Starting Google Sign-In (web popup)...');
        final googleProvider = GoogleAuthProvider()
          ..addScope('email')
          ..addScope('profile');
        final userCredential = await _auth.signInWithPopup(googleProvider);
        debugPrint(
          'Google Sign-In (web) successful: ${userCredential.user?.email}',
        );
        return userCredential.user;
      }

      debugPrint('Starting Google Sign-In...');
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        debugPrint('Google Sign-In cancelled by user');
        return null;
      }

      debugPrint('Getting Google authentication...');
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      debugPrint('Creating Firebase credential...');
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      debugPrint('Signing in with Firebase credential...');
      final userCredential = await _auth.signInWithCredential(credential);
      debugPrint('Google Sign-In successful: ${userCredential.user?.email}');
      return userCredential.user;
    } catch (e, stackTrace) {
      dev.log(
        'Google sign in failed',
        error: e,
        stackTrace: stackTrace,
        name: 'FirebaseService',
      );
      debugPrint('Google Sign-In error: $e');
      return null;
    }
  }

  Stream<List<DiagramScan>> diagramScansStream(String projectId) {
    final user = currentUser;
    if (user == null) {
      return const Stream.empty();
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('projects')
        .doc(projectId)
        .collection('diagram_scans')
        .orderBy('created_at', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => DiagramScan.fromDoc(doc))
              .toList(growable: false),
        );
  }

  Future<void> deleteDiagramScan({
    required String projectId,
    required String scanId,
    String? fileName,
  }) async {
    final user = currentUser;
    if (user == null) return;

    try {
      final docRef = _firestore
          .collection('users')
          .doc(user.uid)
          .collection('projects')
          .doc(projectId)
          .collection('diagram_scans')
          .doc(scanId);

      await docRef.delete();

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('projects')
          .doc(projectId)
          .update({'diagram_count': FieldValue.increment(-1)});

      if (fileName != null && fileName.isNotEmpty) {
        final storageRef = _storage
            .ref()
            .child('users')
            .child(user.uid)
            .child('projects')
            .child(projectId)
            .child('diagrams')
            .child(fileName);

        try {
          await storageRef.delete();
        } catch (e) {
          dev.log(
            'Failed to delete diagram file',
            error: e,
            name: 'FirebaseService',
          );
        }
      }
    } catch (e) {
      dev.log(
        'Failed to delete diagram scan',
        error: e,
        name: 'FirebaseService',
      );
      rethrow;
    }
  }

  Future<void> updateDiagramManualFields({
    required String projectId,
    required String scanId,
    required Map<String, String> fields,
    String? phaseConfiguration,
  }) async {
    final user = currentUser;
    if (user == null) return;

    final payload = <String, dynamic>{'manual_fields': fields};
    if (phaseConfiguration != null) {
      payload['phase_configuration'] = phaseConfiguration;
    }

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('projects')
        .doc(projectId)
        .collection('diagram_scans')
        .doc(scanId)
        .update(payload);
  }

  // Sign in with Apple
  Future<User?> signInWithApple() async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      final userCredential = await _auth.signInWithCredential(oauthCredential);

      // Update display name if provided (only on first sign in)
      if (appleCredential.givenName != null ||
          appleCredential.familyName != null) {
        final displayName =
            '${appleCredential.givenName ?? ''} ${appleCredential.familyName ?? ''}'
                .trim();
        if (displayName.isNotEmpty &&
            userCredential.user?.displayName == null) {
          await userCredential.user?.updateDisplayName(displayName);
        }
      }

      return userCredential.user;
    } catch (e) {
      dev.log('Apple sign in failed', error: e, name: 'FirebaseService');
      return null;
    }
  }

  // Sign in with Email/Password
  Future<User?> signInWithEmail(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } catch (e) {
      dev.log('Email sign in failed', error: e, name: 'FirebaseService');
      return null;
    }
  }

  // Create account with Email/Password
  Future<User?> createAccountWithEmail(
    String email,
    String password,
    String displayName,
  ) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Set display name
      await userCredential.user?.updateDisplayName(displayName);

      return userCredential.user;
    } catch (e) {
      dev.log(
        'Email account creation failed',
        error: e,
        name: 'FirebaseService',
      );
      return null;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
    } catch (e) {
      dev.log('Sign out failed', error: e, name: 'FirebaseService');
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = currentUser;
    if (user == null || user.email == null) {
      throw StateError('No email user is currently signed in');
    }

    try {
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e, stack) {
      dev.log(
        'Password change failed',
        error: e,
        stackTrace: stack,
        name: 'FirebaseService',
      );
      rethrow;
    }
  }

  // Save calculation to Firestore
  Future<String?> saveCalculation(Map<String, dynamic> calculationData) async {
    try {
      final user = currentUser;
      if (user == null) {
        // Not signed in, return null
        return null;
      }

      final docRef = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('calculations')
          .add({...calculationData, 'timestamp': FieldValue.serverTimestamp()});

      return docRef.id;
    } catch (e) {
      dev.log('Failed to save calculation', error: e, name: 'FirebaseService');
      return null;
    }
  }

  // Get user's saved calculations
  Future<List<Map<String, dynamic>>> getSavedCalculations() async {
    try {
      final user = currentUser;
      if (user == null) return [];

      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('calculations')
          .orderBy('timestamp', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      dev.log('Failed to get calculations', error: e, name: 'FirebaseService');
      return [];
    }
  }

  Future<List<ProjectRecord>> fetchProjects() async {
    final user = currentUser;
    if (user == null) return [];

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('projects')
          .orderBy('created_at', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => ProjectRecord.fromDoc(doc))
          .toList(growable: false);
    } catch (e) {
      dev.log('Failed to fetch projects', error: e, name: 'FirebaseService');
      return [];
    }
  }

  Future<ProjectCalculation?> createProjectCalculation({
    required String projectId,
    required String calcType,
    required Map<String, dynamic> inputs,
    required Map<String, dynamic> results,
    String? status,
  }) async {
    final user = currentUser;
    if (user == null) return null;

    try {
      final projectRef = _firestore
          .collection('users')
          .doc(user.uid)
          .collection('projects')
          .doc(projectId);

      final calcRef = projectRef.collection('calculations').doc();

      final calcData = {
        'project_id': projectId,
        'calc_type': calcType,
        'inputs': inputs,
        'results': results,
        'created_at': FieldValue.serverTimestamp(),
        'status': status,
      };

      await _firestore.runTransaction((transaction) async {
        final projectDoc = await transaction.get(projectRef);
        if (!projectDoc.exists) {
          throw Exception('Project does not exist!');
        }

        final currentCount = projectDoc.data()?['calculation_count'] ?? 0;
        transaction.update(projectRef, {'calculation_count': currentCount + 1});

        transaction.set(calcRef, calcData);
      });

      final newCalcDoc = await calcRef.get();
      return ProjectCalculation.fromDoc(newCalcDoc);
    } catch (e) {
      dev.log(
        'Failed to create project calculation',
        error: e,
        name: 'FirebaseService',
      );
      return null;
    }
  }

  Future<List<ProjectCalculation>> fetchProjectCalculations(
    String projectId,
  ) async {
    final user = currentUser;
    if (user == null) return [];

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('projects')
          .doc(projectId)
          .collection('calculations')
          .orderBy('created_at', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => ProjectCalculation.fromDoc(doc))
          .toList(growable: false);
    } catch (e) {
      dev.log(
        'Failed to fetch project calculations',
        error: e,
        name: 'FirebaseService',
      );
      return [];
    }
  }

  Future<ProjectRecord?> createProject({
    required String name,
    String? code,
    String? location,
  }) async {
    final user = currentUser;
    if (user == null) return null;

    try {
      final docRef = _firestore
          .collection('users')
          .doc(user.uid)
          .collection('projects')
          .doc();

      final payload = {
        'name': name.trim(),
        'code': code?.trim(),
        'location': location?.trim(),
        'calculation_count': 0,
        'diagram_count': 0,
        'owner_email': user.email,
        'created_at': FieldValue.serverTimestamp(),
      }..removeWhere((key, value) => value == null);

      await docRef.set(payload);
      final snapshot = await docRef.get();
      return ProjectRecord.fromDoc(snapshot);
    } catch (e) {
      dev.log('Failed to create project', error: e, name: 'FirebaseService');
      return null;
    }
  }

  Future<String?> uploadDiagram({
    required String projectId,
    required File file,
    required String fileName,
  }) async {
    final user = currentUser;
    if (user == null) return null;

    try {
      final ref = _storage
          .ref()
          .child('users')
          .child(user.uid)
          .child('projects')
          .child(projectId)
          .child('diagrams')
          .child(fileName);

      await ref.putFile(file);
      return await ref.getDownloadURL();
    } catch (e) {
      dev.log('Failed to upload diagram', error: e, name: 'FirebaseService');
      return null;
    }
  }

  Future<String?> uploadDiagramBytes({
    required String projectId,
    required Uint8List data,
    required String fileName,
    String contentType = 'image/png',
  }) async {
    final user = currentUser;
    if (user == null) return null;

    try {
      final ref = _storage
          .ref()
          .child('users')
          .child(user.uid)
          .child('projects')
          .child(projectId)
          .child('diagrams')
          .child(fileName);

      await ref.putData(data, SettableMetadata(contentType: contentType));
      return await ref.getDownloadURL();
    } catch (e) {
      dev.log(
        'Failed to upload diagram bytes',
        error: e,
        name: 'FirebaseService',
      );
      return null;
    }
  }

  Future<DiagramScan?> createDiagramScan({
    required String projectId,
    required String diagramUrl,
    String? thumbnailUrl,
    String? note,
    String? fileName,
  }) async {
    final user = currentUser;
    if (user == null) return null;

    try {
      final docRef = _firestore
          .collection('users')
          .doc(user.uid)
          .collection('projects')
          .doc(projectId)
          .collection('diagram_scans')
          .doc();

      final payload = {
        'project_id': projectId,
        'diagram_url': diagramUrl,
        'thumbnail_url': thumbnailUrl,
        'note': note,
        'file_name': fileName,
        'status': ScanStatus.pending.value,
        'completeness_score': 0.0,
        'entities': [],
        'missing_fields': [],
        'created_at': FieldValue.serverTimestamp(),
      }..removeWhere((key, value) => value == null);

      await docRef.set(payload);

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('projects')
          .doc(projectId)
          .update({'diagram_count': FieldValue.increment(1)});

      final snapshot = await docRef.get();
      return DiagramScan.fromDoc(snapshot);
    } catch (e) {
      dev.log(
        'Failed to create diagram scan',
        error: e,
        name: 'FirebaseService',
      );
      return null;
    }
  }

  Future<List<DiagramScan>> fetchDiagramScans(String projectId) async {
    final user = currentUser;
    if (user == null) return [];

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('projects')
          .doc(projectId)
          .collection('diagram_scans')
          .orderBy('created_at', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => DiagramScan.fromDoc(doc))
          .toList(growable: false);
    } catch (e) {
      dev.log(
        'Failed to fetch diagram scans',
        error: e,
        name: 'FirebaseService',
      );
      return [];
    }
  }

  Future<void> triggerDiagramParsing({
    required String scanId,
    required String projectId,
  }) async {
    try {
      final result = await _functions
          .httpsCallable('parseUnifilarDiagramV2')
          .call({'scanId': scanId, 'projectId': projectId});
      debugPrint('Diagram parsing triggered: ${result.data}');
    } catch (e) {
      dev.log(
        'Failed to trigger diagram parsing',
        error: e,
        name: 'FirebaseService',
      );
      rethrow;
    }
  }

  // Upload motor nameplate image
  Future<String?> uploadNameplateImage(File file, String fileName) async {
    try {
      final user = currentUser;
      if (user == null) return null;

      final ref = _storage
          .ref()
          .child('users')
          .child(user.uid)
          .child('nameplates')
          .child(fileName);

      await ref.putFile(file);
      return await ref.getDownloadURL();
    } catch (e) {
      dev.log('Failed to upload image', error: e, name: 'FirebaseService');
      return null;
    }
  }

  Future<Map<String, dynamic>?> analyzeNameplate(Uint8List imageBytes) async {
    try {
      final callable = _functions.httpsCallable('analyzeNameplate');
      final result = await callable.call({
        'imageBase64': base64Encode(imageBytes),
      });

      final data = Map<String, dynamic>.from(result.data ?? {});
      if (data.containsKey('data')) {
        return Map<String, dynamic>.from(data['data'] as Map);
      }
      return data;
    } catch (e) {
      dev.log('Nameplate analysis failed', error: e, name: 'FirebaseService');
      return null;
    }
  }

  // Call Cloud Function for AI-generated procedure
  Future<String?> generateAIProcedure(Map<String, dynamic> motorData) async {
    try {
      final callable = _functions.httpsCallable('generateMotorProcedure');
      final result = await callable.call({'motorData': motorData});
      final data = Map<String, dynamic>.from(result.data ?? const {});
      final procedure = data['procedure'] as String?;
      if (procedure != null && procedure.trim().isNotEmpty) {
        return procedure;
      }
      dev.log(
        'generateMotorProcedure returned empty payload, using fallback',
        name: 'FirebaseService',
      );
      return _generateLocalProcedure(motorData);
    } catch (e, stack) {
      dev.log(
        'Failed to generate AI procedure via Cloud Function',
        error: e,
        stackTrace: stack,
        name: 'FirebaseService',
      );
      return _generateLocalProcedure(motorData);
    }
  }

  // Local fallback procedure generator
  String _generateLocalProcedure(Map<String, dynamic> data) {
    final hp = data['hp'] ?? 'Unknown';
    final voltage = data['voltage'] ?? 'Unknown';
    final flc = data['flc'] ?? '0';
    final wireSize = data['wireSize'] ?? 'TBD';
    final breakerSize = data['breakerSize'] ?? 'TBD';
    final conduitSize = data['conduitSize'] ?? 'TBD';
    final groundWire = data['groundWire'] ?? 'TBD';
    final temperature = data['temperature'] ?? '75°C';

    return '''
## Installation Procedure - ${hp}HP ${voltage}V Motor

### Applicable NEC Articles
- **Art. 430.6(A)(1)**: Sizing based on motor tables
- **Art. 430.22**: Single branch-circuit conductors
- **Art. 430.52**: Branch-circuit protection devices
- **Art. 430.250**: Full-load current table
- **Art. 250.122**: Equipment grounding conductor

### Installation Steps

**1. Pre-Installation Verification**
- Verify motor nameplate: $hp HP, ${voltage}V, ${flc}A FLC
- Confirm supply system supports the load
- Locate nearest distribution panel

**2. Circuit Calculation**
- **Full-Load Current (FLC)**: ${flc}A (Table 430.250)
- **Required Ampacity**: ${flc}A × 1.25 = ${(double.tryParse(flc.toString()) ?? 0) * 1.25}A (Art. 430.22)
- **Selected Conductor**: $wireSize (capacity ≥ ${(double.tryParse(flc.toString()) ?? 0) * 1.25}A @ $temperature)

**3. Circuit Protection**
- **Breaker**: $breakerSize (250% of FLC, Art. 430.52)
- Verify coordination with motor protection

**4. Conductor Installation**
- Install $wireSize conductor from panel to motor
- Conduit: $conduitSize minimum
- Ground wire: $groundWire (Table 250.122)
- Do not exceed 3% voltage drop (Art. 210.19)

**5. Connections and Testing**
- Connect per motor diagram (star/delta per voltage)
- Tighten terminals to specified torque
- Perform insulation test (megger)
- Verify correct rotation before coupling load

**6. Final Inspection**
- Label circuit at panel: "MOTOR ${hp}HP ${voltage}V"
- Complete NEC 430.7 documentation
- Verify all equipment grounding connections

### Important Notes
- ⚠️ All conductors in same conduit must have same temperature rating
- ⚠️ Equipment grounding conductor must not carry normal operating current
- ⚠️ In wet locations, use appropriate conductors (THWN-2, XHHW-2)
- ⚠️ Motor protection must be within sight of operator (Art. 430.107)

*Procedure generated by VOLT.AI based on NEC 2023*
*Date: ${DateTime.now().toIso8601String().split('T')[0]}*
'''
        .trim();
  }
}
