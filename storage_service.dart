import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static SharedPreferences? _prefs;

  static Future<SharedPreferences> get instance async {
    if (_prefs == null) _prefs = await SharedPreferences.getInstance();
    return _prefs!;
  }
  final SharedPreferences _p;
  StorageService._(this._p);

  static Future<StorageService> get shared async {
    final p = await instance;
    return StorageService._(p);
  }

  static Future<SharedPreferences> get _get async => await instance;

  static Future<double?> getDouble(String key) async => (await _get).getDouble(key);
  static Future<int?> getInt(String key) async => (await _get).getInt(key);
  static Future<String?> getString(String key) async => (await _get).getString(key);
  static Future<bool> setDouble(String key, double value) async => await (await _get).setDouble(key, value);
  static Future<bool> setString(String key, String value) async => await (await _get).setString(key, value);
  static Future<bool> setInt(String key, int value) async => await (await _get).setInt(key, value);
  static Future<bool> remove(String key) async => await (await _get).remove(key);
  static Future<void> clearAll() async => await (await _get).clear();

  static Future<SharedPreferences> get prefs async => await instance;
  static Future<double?> getDoubleSync(String key) async => (await instance).getDouble(key);
  static Future<String?> getStringSync(String key) async => (await instance).getString(key);
  static Future<bool> setDoubleSync(String key, double value) async => (await instance).setDouble(key, value);
  static Future<bool> setStringSync(String key, String value) async => (await instance).setString(key, value);
  static Future<void> clearAllSync() async => await (await instance).clear();

}