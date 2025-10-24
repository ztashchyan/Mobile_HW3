import 'package:shared_preferences/shared_preferences.dart';

abstract class StorageRepository {
  Future<void> write(String key, String value);
  Future<String?> read(String key);
}

class SharedPrefsStorageRepository implements StorageRepository {
  @override
  Future<void> write(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  @override
  Future<String?> read(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }
}
