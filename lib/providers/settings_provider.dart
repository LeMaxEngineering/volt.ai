import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_settings.dart';

class SettingsProvider extends ChangeNotifier {
  UserSettings _settings = UserSettings.defaults();
  bool _isLoading = true;

  UserSettings get settings => _settings;
  bool get isLoading => _isLoading;
  bool get hasAcceptedDisclaimer => _settings.hasAcceptedDisclaimer;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final settingsJson = prefs.getString('user_settings');
      
      if (settingsJson != null) {
        _settings = UserSettings.fromJson(json.decode(settingsJson));
      }
    } catch (e) {
      debugPrint('Error loading settings: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_settings', json.encode(_settings.toJson()));
    } catch (e) {
      debugPrint('Error saving settings: $e');
    }
  }

  Future<void> updateNecEdition(String edition) async {
    _settings = _settings.copyWith(necEdition: edition);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> updateConductorMaterial(String material) async {
    _settings = _settings.copyWith(conductorMaterial: material);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> acceptDisclaimer() async {
    _settings = _settings.copyWith(hasAcceptedDisclaimer: true);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> resetSettings() async {
    _settings = UserSettings.defaults();
    await _saveSettings();
    notifyListeners();
  }
}
