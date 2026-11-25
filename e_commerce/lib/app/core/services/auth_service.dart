import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mengelola autentikasi akun StrideStore melalui Firebase Authentication.
/// SharedPreferences hanya menyimpan preferensi Remember Me, bukan sesi login.
class AuthService extends GetxService {
  AuthService({FirebaseAuth? firebaseAuth})
      : _auth = firebaseAuth ?? FirebaseAuth.instance;

  static AuthService get to => Get.find<AuthService>();

  static const String rememberMePreferenceKey = 'firebase_auth_remember_me';
  static const String _persistencePolicyVersionKey =
      'firebase_auth_persistence_policy_version';
  static const int _persistencePolicyVersion = 2;

  final FirebaseAuth _auth;
  StreamSubscription<User?>? _authSubscription;
  late SharedPreferences _prefs;

  final RxBool isLoggedIn = false.obs;
  final RxString currentUserEmail = ''.obs;
  final RxString currentUserName = ''.obs;
  final RxString currentUserId = ''.obs;

  /// Route yang dicegat middleware dan harus dibuka setelah autentikasi.
  String? redirectRoute;

  User? get currentUser => _auth.currentUser;

  Future<AuthService> init({SharedPreferences? prefs}) async {
    _prefs = prefs ?? await SharedPreferences.getInstance();

    if (kIsWeb) {
      final shouldRemember =
          _prefs.getBool(rememberMePreferenceKey) ?? false;
      final policyVersion =
          _prefs.getInt(_persistencePolicyVersionKey) ?? 0;

      // Migrasi satu kali dari implementasi sebelumnya yang mungkin telah
      // meninggalkan sesi LOCAL. Mulai bersih agar pilihan Remember Me yang
      // baru benar-benar menentukan perilaku sesi.
      if (policyVersion < _persistencePolicyVersion) {
        await _auth.setPersistence(Persistence.NONE);
        await _auth.authStateChanges().first;
        if (_auth.currentUser != null) {
          await _auth.signOut();
        }
        await _prefs.setBool(rememberMePreferenceKey, false);
        await _prefs.setInt(
          _persistencePolicyVersionKey,
          _persistencePolicyVersion,
        );
      } else {
        // Terapkan persistensi saat startup, sebelum membaca status login.
        // NONE menyimpan sesi hanya di memori; LOCAL menyimpannya lintas reload.
        await _auth.setPersistence(
          shouldRemember ? Persistence.LOCAL : Persistence.NONE,
        );
        await _auth.authStateChanges().first;

        // Defense in depth: status login tidak boleh bertahan jika preferensi
        // Remember Me tidak aktif.
        if (!shouldRemember && _auth.currentUser != null) {
          await _auth.signOut();
        }
      }
    } else {
      // Firebase native secara default mempertahankan sesi pada restart.
      await _auth.authStateChanges().first;
    }

    _syncUser(_auth.currentUser);
    _authSubscription = _auth.authStateChanges().listen(_syncUser);
    return this;
  }

  void _syncUser(User? user) {
    isLoggedIn.value = user != null;
    currentUserEmail.value = user?.email ?? '';
    currentUserName.value = user?.displayName ?? '';
    currentUserId.value = user?.uid ?? '';
  }

  /// Login hanya berhasil jika kredensial diterima oleh Firebase.
  Future<UserCredential> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    if (kIsWeb) {
      await _auth.setPersistence(
        rememberMe ? Persistence.LOCAL : Persistence.NONE,
      );
    }

    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    await _prefs.setBool(rememberMePreferenceKey, rememberMe);
    _syncUser(credential.user);
    return credential;
  }

  /// Registrasi Firebase otomatis membuat sesi login sementara.
  Future<UserCredential> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (kIsWeb) {
      await _auth.setPersistence(Persistence.NONE);
    }

    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;
    final cleanName = name.trim();
    if (user != null && cleanName.isNotEmpty) {
      try {
        await user.updateDisplayName(cleanName);
        await user.reload();
      } catch (error) {
        // Akun sudah dibuat; kegagalan update nama tidak membatalkan akun.
        debugPrint('Firebase display-name update failed: $error');
      }
    }

    await _prefs.setBool(rememberMePreferenceKey, false);
    _syncUser(_auth.currentUser ?? user);
    return credential;
  }

  Future<void> sendPasswordResetEmail({required String email}) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> logout() async {
    redirectRoute = null;
    await _auth.signOut();
    await _prefs.setBool(rememberMePreferenceKey, false);
    _syncUser(null);
  }

  String? consumeRedirectRoute() {
    final route = redirectRoute;
    redirectRoute = null;
    return route;
  }

  /// Mengubah FirebaseAuthException menjadi pesan yang mudah dipahami.
  static String messageFromError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return 'Email ini sudah terdaftar. Silakan login.';
        case 'invalid-email':
          return 'Format alamat email tidak valid.';
        case 'weak-password':
          return 'Password terlalu lemah. Gunakan minimal 6 karakter.';
        case 'operation-not-allowed':
          return 'Login Email/Password belum diaktifkan di Firebase Console.';
        case 'user-disabled':
          return 'Akun ini dinonaktifkan. Hubungi administrator.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
        case 'INVALID_LOGIN_CREDENTIALS':
          return 'Email atau password tidak sesuai.';
        case 'too-many-requests':
          return 'Terlalu banyak percobaan. Coba lagi beberapa saat.';
        case 'network-request-failed':
          return 'Koneksi internet bermasalah. Periksa jaringan lalu coba lagi.';
        case 'requires-recent-login':
          return 'Silakan login ulang sebelum melakukan tindakan ini.';
        case 'channel-error':
          return 'Permintaan autentikasi tidak lengkap. Periksa kembali form.';
        default:
          return error.message ?? 'Autentikasi gagal. Silakan coba lagi.';
      }
    }

    return 'Terjadi kesalahan. Periksa koneksi internet dan coba lagi.';
  }

  @override
  void onClose() {
    _authSubscription?.cancel();
    super.onClose();
  }
}
