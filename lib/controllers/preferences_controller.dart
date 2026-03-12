import 'package:flutter/material.dart';
import '../services/preferences_service.dart';

class PreferencesController extends ChangeNotifier {
  final _svc = PreferencesService();

  bool _isDark = false;
  String _language = 'es';

  bool get isDark => _isDark;
  String get language => _language;

  Future<void> loadPreferences() async {
    _isDark   = await _svc.getTheme();
    _language = await _svc.getLanguage();
    notifyListeners();
  }

  void setTheme(bool val) {
    _isDark = val;
    notifyListeners(); // refleja el cambio inmediatamente en la UI
  }

  void setLanguage(String lang) {
    _language = lang;
    notifyListeners();
  }

  Future<void> savePreferences() async {
    await _svc.saveAll(isDark: _isDark, lang: _language);
  }
}