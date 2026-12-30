import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Thin JSON layer over shared_preferences. Corrupt data never crashes the
/// app; the caller just gets null and starts fresh.
class Storage {
  Storage(this._prefs);

  final SharedPreferences _prefs;

  static Future<Storage> open() async =>
      Storage(await SharedPreferences.getInstance());

  Map<String, dynamic>? readMap(String key) {
    final Object? value = _decode(key);
    return value is Map<String, dynamic> ? value : null;
  }

  List<dynamic>? readList(String key) {
    final Object? value = _decode(key);
    return value is List<dynamic> ? value : null;
  }

  /// Parses each stored entry, skipping any that are damaged.
  List<T> readItems<T>(String key, T Function(Map<String, dynamic>) parse) {
    final List<T> result = <T>[];
    for (final dynamic entry in readList(key) ?? <dynamic>[]) {
      try {
        result.add(parse(entry as Map<String, dynamic>));
      } catch (_) {
        // Skip damaged entry.
      }
    }
    return result;
  }

  Object? _decode(String key) {
    try {
      final String? raw = _prefs.getString(key);
      return raw == null ? null : jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  Future<void> write(String key, Object value) =>
      _prefs.setString(key, jsonEncode(value));

  bool has(String key) => _prefs.containsKey(key);

  Future<void> clearAll() => _prefs.clear();
}
