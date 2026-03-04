import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';
import '../services/firebase_service.dart';
import 'settings_provider.dart';

class UserProfileProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  UserProfile? _profile;
  User? _currentUser;
  bool _isLoading = false;
  SettingsProvider? _settings;

  UserProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isPro => _profile?.isPro ?? false;

  void attachSettings(SettingsProvider settings) {
    _settings = settings;
  }

  void syncWithUser(User? user) {
    if (user == null) {
      _currentUser = null;
      _profile = null;
      _isLoading = false;
      _notifySettings(false);
      notifyListeners();
      return;
    }

    if (_currentUser?.uid == user.uid && _profile != null) {
      return;
    }

    _currentUser = user;
    _isLoading = true;
    notifyListeners();
    _loadProfile(user);
  }

  Future<void> setProStatus(bool isPro) async {
    final user = _currentUser;
    if (user == null) {
      throw StateError(
        'Cannot update premium status without an authenticated user',
      );
    }

    await _firebaseService.updateUserProStatus(userId: user.uid, isPro: isPro);

    if (_profile == null) {
      _profile = UserProfile(
        id: user.uid,
        email: user.email ?? '',
        displayName: user.displayName,
        isPro: isPro,
      );
    } else {
      _profile = _profile!.copyWith(isPro: isPro);
    }

    _notifySettings(isPro);
    notifyListeners();
  }

  Future<void> _loadProfile(User user) async {
    final uid = user.uid;
    try {
      final profile = await _firebaseService.ensureUserProfile(user);
      if (_currentUser?.uid != uid) return;
      _profile = profile;
      _notifySettings(profile.isPro);
    } catch (e) {
      debugPrint('Failed to load user profile: $e');
    } finally {
      if (_currentUser?.uid == uid) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void _notifySettings(bool isPro) {
    final settings = _settings;
    if (settings == null) return;
    settings.syncRemotePro(isPro);
  }
}
