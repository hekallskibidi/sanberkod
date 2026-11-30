import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../../../routes/app_pages.dart';

class LoginController extends GetxController {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController emailController;
  late final TextEditingController passwordController;

  final isPasswordHidden = true.obs;
  final isLoading = false.obs;
  final rememberMe = false.obs;

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );
  static final RegExp _passwordDigitRegex = RegExp(r'[0-9]');

  @override
  void onInit() {
    super.onInit();
    emailController = TextEditingController();
    passwordController = TextEditingController();

    final arguments = Get.arguments;
    if (arguments is String) {
      emailController.text = arguments;
    } else if (arguments is Map && arguments['email'] is String) {
      emailController.text = arguments['email'] as String;
    }

    // Hindari pengguna yang sudah terautentikasi kembali ke formulir Login.
    // Jika ada tujuan yang disimpan middleware, lanjutkan ke tujuan tersebut.
    if (Get.isRegistered<AuthService>() && AuthService.to.isLoggedIn.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (isClosed) return;
        final returnRoute = AuthService.to.consumeRedirectRoute();
        final destination = returnRoute != null && returnRoute.isNotEmpty
            ? returnRoute
            : Routes.HOME;
        Get.offAllNamed(destination);
      });
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void prefillEmail(String email) {
    emailController.text = email;
  }

  String? validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Alamat email wajib diisi';
    if (!_emailRegex.hasMatch(email)) return 'Format email tidak valid';
    return null;
  }

  String? validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Kata sandi wajib diisi';
    if (password.length < 6) return 'Kata sandi minimal 6 karakter';
    if (!_passwordDigitRegex.hasMatch(password)) {
      return 'Kata sandi harus mengandung minimal 1 angka (0-9)';
    }
    return null;
  }

  void togglePasswordVisibility() => isPasswordHidden.toggle();

  void setRememberMe(bool? value) => rememberMe.value = value ?? false;

  void _showMessage(String title, String message, {bool isError = false}) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: isError
          ? const Color(0xFFEF4444)
          : const Color(0xFF10B981),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  Future<void> login() async {
    if (isLoading.value) return;

    final form = formKey.currentState;
    if (form == null) {
      _showMessage(
        'Form belum siap',
        'Form Login belum terhubung. Muat ulang halaman dan coba lagi.',
        isError: true,
      );
      return;
    }

    final formIsValid = form.validate();
    final valuesAreValid =
        validateEmail(emailController.text) == null &&
        validatePassword(passwordController.text) == null;
    if (!formIsValid || !valuesAreValid) {
      _showMessage(
        'Login ditolak',
        'Periksa kembali alamat email dan kata sandi.',
        isError: true,
      );
      return;
    }

    isLoading.value = true;
    try {
      await AuthService.to.login(
        email: emailController.text.trim(),
        password: passwordController.text,
        rememberMe: rememberMe.value,
      );
      if (isClosed) return;

      final returnRoute = AuthService.to.consumeRedirectRoute();
      if (returnRoute != null && returnRoute.isNotEmpty) {
        // Bangun ulang Checkout agar middleware tidak menyisakan route lama.
        Get.offAllNamed(returnRoute);
      } else {
        Get.offAllNamed(Routes.HOME);
      }

      _showMessage('Login berhasil', 'Kamu berhasil masuk ke StrideStore.');
    } catch (error) {
      if (!isClosed) {
        _showMessage(
          'Login gagal',
          AuthService.messageFromError(error),
          isError: true,
        );
      }
    } finally {
      if (!isClosed) isLoading.value = false;
    }
  }

  Future<void> sendPasswordResetEmail() async {
    final email = emailController.text.trim();
    final validation = validateEmail(email);
    if (validation != null) {
      _showMessage('Email diperlukan', validation, isError: true);
      return;
    }

    try {
      await AuthService.to.sendPasswordResetEmail(email: email);
      _showMessage(
        'Email pemulihan dikirim',
        'Periksa inbox email untuk instruksi mengatur ulang password.',
      );
    } catch (error) {
      _showMessage(
        'Tidak dapat mengirim email',
        AuthService.messageFromError(error),
        isError: true,
      );
    }
  }
}
