import 'package:shared_preferences/shared_preferences.dart';

/// Thin abstraction over [SharedPreferences] for local persistence.
class LocalStorageService {
  SharedPreferences? _preferences;

  LocalStorageService({SharedPreferences? preferences})
      : _preferences = preferences;

  Future<SharedPreferences> _getPrefs() async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  Future<String?> getString(String key) async {
    final prefs = await _getPrefs();
    return prefs.getString(key);
  }

  Future<bool> setString(String key, String value) async {
    final prefs = await _getPrefs();
    return prefs.setString(key, value);
  }

  Future<bool> remove(String key) async {
    final prefs = await _getPrefs();
    return prefs.remove(key);
  }
}
