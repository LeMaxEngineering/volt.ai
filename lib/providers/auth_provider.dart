import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/firebase_service.dart';

class AuthProvider extends ChangeNotifier {
  User? _user;
  late final StreamSubscription<User?> _subscription;

  AuthProvider() {
    _user = FirebaseService().currentUser;
    debugPrint('AuthProvider initialized with user: ${_user?.email ?? "none"}');
    _subscription = FirebaseService().authStateChanges.listen((user) {
      debugPrint('Auth state changed: ${user?.email ?? "signed out"}');
      _user = user;
      notifyListeners();
    });
  }

  User? get user => _user;
  bool get isLoggedIn => _user != null;

  Future<User?> signInWithEmail(String email, String password) async {
    final user = await FirebaseService().signInWithEmail(email, password);
    return user;
  }

  Future<void> signOut() async {
    await FirebaseService().signOut();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
