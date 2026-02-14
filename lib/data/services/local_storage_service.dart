import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/config/app_config.dart';
import '../../core/errors/exceptions.dart';

/// Local storage service for persisting data
class LocalStorageService {
  SharedPreferences? _prefs;

  /// Initialize shared preferences
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// Ensure preferences are initialized
  Future<SharedPreferences> get _preferences async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  // ============ String ============

  /// Save string value
  Future<bool> setString(String key, String value) async {
    final prefs = await _preferences;
    return prefs.setString(key, value);
  }

  /// Get string value
  Future<String?> getString(String key) async {
    final prefs = await _preferences;
    return prefs.getString(key);
  }

  // ============ Int ============

  /// Save int value
  Future<bool> setInt(String key, int value) async {
    final prefs = await _preferences;
    return prefs.setInt(key, value);
  }

  /// Get int value
  Future<int?> getInt(String key) async {
    final prefs = await _preferences;
    return prefs.getInt(key);
  }

  // ============ Double ============

  /// Save double value
  Future<bool> setDouble(String key, double value) async {
    final prefs = await _preferences;
    return prefs.setDouble(key, value);
  }

  /// Get double value
  Future<double?> getDouble(String key) async {
    final prefs = await _preferences;
    return prefs.getDouble(key);
  }

  // ============ Bool ============

  /// Save bool value
  Future<bool> setBool(String key, bool value) async {
    final prefs = await _preferences;
    return prefs.setBool(key, value);
  }

  /// Get bool value
  Future<bool?> getBool(String key) async {
    final prefs = await _preferences;
    return prefs.getBool(key);
  }

  // ============ String List ============

  /// Save string list
  Future<bool> setStringList(String key, List<String> value) async {
    final prefs = await _preferences;
    return prefs.setStringList(key, value);
  }

  /// Get string list
  Future<List<String>?> getStringList(String key) async {
    final prefs = await _preferences;
    return prefs.getStringList(key);
  }

  // ============ JSON Object ============

  /// Save JSON object
  Future<bool> setJson(String key, Map<String, dynamic> value) async {
    try {
      final prefs = await _preferences;
      return prefs.setString(key, jsonEncode(value));
    } catch (e) {
      throw CacheException(message: 'Failed to save JSON: $e');
    }
  }

  /// Get JSON object
  Future<Map<String, dynamic>?> getJson(String key) async {
    try {
      final prefs = await _preferences;
      final jsonString = prefs.getString(key);
      if (jsonString == null) return null;
      return jsonDecode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      throw CacheException(message: 'Failed to read JSON: $e');
    }
  }

  // ============ JSON List ============

  /// Save JSON list
  Future<bool> setJsonList(String key, List<Map<String, dynamic>> value) async {
    try {
      final prefs = await _preferences;
      return prefs.setString(key, jsonEncode(value));
    } catch (e) {
      throw CacheException(message: 'Failed to save JSON list: $e');
    }
  }

  /// Get JSON list
  Future<List<Map<String, dynamic>>?> getJsonList(String key) async {
    try {
      final prefs = await _preferences;
      final jsonString = prefs.getString(key);
      if (jsonString == null) return null;
      final decoded = jsonDecode(jsonString) as List;
      return decoded.cast<Map<String, dynamic>>();
    } catch (e) {
      throw CacheException(message: 'Failed to read JSON list: $e');
    }
  }

  // ============ Generic Object ============

  /// Save object (with custom serialization)
  Future<bool> setObject<T>(
    String key,
    T object,
    Map<String, dynamic> Function(T) toJson,
  ) async {
    try {
      final prefs = await _preferences;
      return prefs.setString(key, jsonEncode(toJson(object)));
    } catch (e) {
      throw CacheException(message: 'Failed to save object: $e');
    }
  }

  /// Get object (with custom deserialization)
  Future<T?> getObject<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    try {
      final prefs = await _preferences;
      final jsonString = prefs.getString(key);
      if (jsonString == null) return null;
      return fromJson(jsonDecode(jsonString) as Map<String, dynamic>);
    } catch (e) {
      throw CacheException(message: 'Failed to read object: $e');
    }
  }

  /// Save object list (with custom serialization)
  Future<bool> setObjectList<T>(
    String key,
    List<T> objects,
    Map<String, dynamic> Function(T) toJson,
  ) async {
    try {
      final prefs = await _preferences;
      final jsonList = objects.map((e) => toJson(e)).toList();
      return prefs.setString(key, jsonEncode(jsonList));
    } catch (e) {
      throw CacheException(message: 'Failed to save object list: $e');
    }
  }

  /// Get object list (with custom deserialization)
  Future<List<T>?> getObjectList<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    try {
      final prefs = await _preferences;
      final jsonString = prefs.getString(key);
      if (jsonString == null) return null;
      final decoded = jsonDecode(jsonString) as List;
      return decoded
          .cast<Map<String, dynamic>>()
          .map((e) => fromJson(e))
          .toList();
    } catch (e) {
      throw CacheException(message: 'Failed to read object list: $e');
    }
  }

  // ============ Utility Methods ============

  /// Check if key exists
  Future<bool> containsKey(String key) async {
    final prefs = await _preferences;
    return prefs.containsKey(key);
  }

  /// Remove value by key
  Future<bool> remove(String key) async {
    final prefs = await _preferences;
    return prefs.remove(key);
  }

  /// Remove multiple keys
  Future<void> removeAll(List<String> keys) async {
    final prefs = await _preferences;
    for (final key in keys) {
      await prefs.remove(key);
    }
  }

  /// Clear all data
  Future<bool> clear() async {
    final prefs = await _preferences;
    return prefs.clear();
  }

  /// Get all keys
  Future<Set<String>> getKeys() async {
    final prefs = await _preferences;
    return prefs.getKeys();
  }

  // ============ App-Specific Helpers ============

  /// Save auth token
  Future<bool> setAuthToken(String token) async {
    return setString(AppConfig.tokenCacheKey, token);
  }

  /// Get auth token
  Future<String?> getAuthToken() async {
    return getString(AppConfig.tokenCacheKey);
  }

  /// Clear auth token
  Future<bool> clearAuthToken() async {
    return remove(AppConfig.tokenCacheKey);
  }

  /// Save refresh token
  Future<bool> setRefreshToken(String token) async {
    return setString(AppConfig.refreshTokenCacheKey, token);
  }

  /// Get refresh token
  Future<String?> getRefreshToken() async {
    return getString(AppConfig.refreshTokenCacheKey);
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await getAuthToken();
    return token != null && token.isNotEmpty;
  }

  /// Set onboarding complete flag
  Future<bool> setOnboardingComplete() async {
    return setBool(AppConfig.onboardingCompleteKey, true);
  }

  /// Check if onboarding is complete
  Future<bool> isOnboardingComplete() async {
    return await getBool(AppConfig.onboardingCompleteKey) ?? false;
  }

  /// Clear user session data
  Future<void> clearSession() async {
    await removeAll([
      AppConfig.tokenCacheKey,
      AppConfig.refreshTokenCacheKey,
      AppConfig.userCacheKey,
    ]);
  }
}
