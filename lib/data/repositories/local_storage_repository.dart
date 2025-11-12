import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageRepository {
  Future<void> saveString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  Future<String?> getString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  Future<void> remove(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<String?> getToken() async {
    return getString('access_token');
  }

  Future<void> saveToken(String token) async {
    await saveString('access_token', token);
  }

  Future<void> removeToken() async {
    await remove('access_token');
  }
}
