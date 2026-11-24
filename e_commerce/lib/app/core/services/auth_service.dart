import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Sesi autentikasi lokal untuk simulasi Login Sesi 04 dan route guard Sesi 08.
/// Ini belum menggantikan autentikasi backend/Firebase.
class AuthService extends GetxService {
  static AuthService get to => Get.find<AuthService>();

  static const String _keyIsLoggedIn = 'auth_is_logged_in';
  static const String _keyUserEmail = 'auth_user_email';

  late SharedPreferences _prefs;

  final RxBool isLoggedIn = false.obs;
  final RxString currentUserEmail = ''.obs;

  /// Route yang dicegat middleware dan harus dibuka setelah login.
  String? redirectRoute;

  Future<AuthService> init({SharedPreferences? prefs}) async {
    _prefs = prefs ?? await SharedPreferences.getInstance();
    isLoggedIn.value = _prefs.getBool(_keyIsLoggedIn) ?? false;
    currentUserEmail.value = _prefs.getString(_keyUserEmail) ?? '';
    return this;
  }

  /// Menandai sesi login. Email disimpan, password tidak pernah disimpan.
  Future<void> login({
    required String email,
    bool rememberMe = true,
  }) async {
    isLoggedIn.value = true;
    currentUserEmail.value = email.trim();

    if (rememberMe) {
      await _prefs.setBool(_keyIsLoggedIn, true);
      await _prefs.setString(_keyUserEmail, email.trim());
    } else {
      await _prefs.remove(_keyIsLoggedIn);
      await _prefs.remove(_keyUserEmail);
    }
  }

  Future<void> logout() async {
    isLoggedIn.value = false;
    currentUserEmail.value = '';
    redirectRoute = null;
    await _prefs.remove(_keyIsLoggedIn);
    await _prefs.remove(_keyUserEmail);
  }

  String? consumeRedirectRoute() {
    final route = redirectRoute;
    redirectRoute = null;
    return route;
  }
}
