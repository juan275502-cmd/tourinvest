import 'package:shared_preferences/shared_preferences.dart';

class MockSharedPreferences implements SharedPreferences {
  final Map<String, dynamic> _storage = {};

  @override
  Future<bool> clear() async => true;

  bool contains(String key) => _storage.containsKey(key);

  @override
  Set<String> getKeys() => _storage.keys.toSet();

  @override
  dynamic get(String key) => _storage[key];

  @override
  String? getString(String key) => _storage[key] as String?;

  @override
  bool? getBool(String key) => _storage[key] as bool?;

  @override
  double? getDouble(String key) => _storage[key] as double?;

  @override
  int? getInt(String key) => _storage[key] as int?;

  @override
  List<String>? getStringList(String key) => _storage[key] as List<String>?;

  @override
  bool containsKey(String key) => _storage.containsKey(key);

  @override
  Future<bool> reload() async => true;

  @override
  Future<bool> setString(String key, String value) async {
    _storage[key] = value;
    return true;
  }

  @override
  Future<bool> setBool(String key, bool value) async {
    _storage[key] = value;
    return true;
  }

  @override
  Future<bool> setStringList(String key, List<String> value) async {
    _storage[key] = value;
    return true;
  }

  @override
  Future<bool> setDouble(String key, double value) async {
    _storage[key] = value;
    return true;
  }

  @override
  Future<bool> setInt(String key, int value) async {
    _storage[key] = value;
    return true;
  }

  @override
  Future<bool> remove(String key) async {
    _storage.remove(key);
    return true;
  }

  @override
  Future<bool> commit() async => true;
}
