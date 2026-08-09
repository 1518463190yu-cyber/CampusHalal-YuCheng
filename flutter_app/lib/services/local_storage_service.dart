import 'package:shared_preferences/shared_preferences.dart';

/// 本地缓存服务 - 购物车、用户信息、主题、定位等
class LocalStorageService {
  LocalStorageService._();

  static final LocalStorageService instance = LocalStorageService._();
  static SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // ===== Keys =====
  static const String _keyOnboarded = 'app_onboarded';
  static const String _keyUserId = 'user_id';
  static const String _keyUserName = 'user_name';
  static const String _keyPhone = 'user_phone';
  static const String _keyTheme = 'theme_mode';
  static const String _keyLocation = 'location_enabled';
  static const String _keyCart = 'cart_cache_v1';
  static const String _keyPushToken = 'fcm_token';

  // ===== Onboarding =====
  Future<void> setOnboarded(bool v) =>
      _prefs!.setBool(_keyOnboarded, v);
  bool isOnboarded() => _prefs?.getBool(_keyOnboarded) ?? false;

  // ===== User =====
  Future<void> saveUserId(String id) => _prefs!.setString(_keyUserId, id);
  String? getUserId() => _prefs?.getString(_keyUserId);

  Future<void> saveUserName(String name) =>
      _prefs!.setString(_keyUserName, name);
  String? getUserName() => _prefs?.getString(_keyUserName);

  Future<void> savePhone(String p) => _prefs!.setString(_keyPhone, p);
  String? getPhone() => _prefs?.getString(_keyPhone);

  Future<void> clearUser() async {
    await _prefs!.remove(_keyUserId);
    await _prefs!.remove(_keyUserName);
    await _prefs!.remove(_keyPhone);
    await _prefs!.remove(_keyCart);
  }

  // ===== Location =====
  Future<void> setLocationEnabled(bool v) =>
      _prefs!.setBool(_keyLocation, v);
  bool isLocationEnabled() => _prefs?.getBool(_keyLocation) ?? false;

  // ===== Cart Cache (stringified) =====
  Future<void> saveCart(String json) => _prefs!.setString(_keyCart, json);
  String? getCartCache() => _prefs?.getString(_keyCart);
  Future<void> clearCart() => _prefs!.remove(_keyCart);

  // ===== FCM =====
  Future<void> setPushToken(String token) =>
      _prefs!.setString(_keyPushToken, token);
  String? getPushToken() => _prefs?.getString(_keyPushToken);
}
