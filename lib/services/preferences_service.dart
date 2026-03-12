import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static final PreferencesService _instance = PreferencesService._internal();
  factory PreferencesService() => _instance;
  PreferencesService._internal();

  static const _keyTheme = 'isDarkMode';
  static const _keyLang  = 'language';

  // ── Tema ──────────────────────────────────────────────
  Future<void> saveTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyTheme, isDark);
  }

  Future<bool> getTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyTheme) ?? false;
  }

  // ── Idioma ────────────────────────────────────────────
  Future<void> saveLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLang, lang);
  }

  Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLang) ?? 'es';
  }

  // ── Guardar todo de una vez ───────────────────────────
  Future<void> saveAll({required bool isDark, required String lang}) async {
    await saveTheme(isDark);
    await saveLanguage(lang);
  }
}