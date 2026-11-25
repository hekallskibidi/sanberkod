import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../../../routes/app_pages.dart';
import '../../login/controllers/login_controller.dart';

class RegisterController extends GetxController {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController emailController;
  late final TextEditingController passwordController;
  late final TextEditingController confirmPasswordController;

  final isPasswordHidden = true.obs;
  final isConfirmPasswordHidden = true.obs;
  final isLoading = false.obs;

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );
  static final RegExp _digitRegex = RegExp(r'[0-9]');

  @override
  void onInit() {
    super.onInit();
    nameController = TextEditingController();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    confirmPasswordController = TextEditingController();
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  String? validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Nama lengkap wajib diisi';
    if (name.length < 3) return 'Nama minimal 3 karakter';
    return null;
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
    if (!_digitRegex.hasMatch(password)) {
      return 'Kata sandi harus mengandung minimal 1 angka (0-9)';
    }
    return null;
  }

  String? validateConfirmPassword(String? value) {
    final confirmation = value ?? '';
    if (confirmation.isEmpty) return 'Konfirmasi kata sandi wajib diisi';
    if (confirmation != passwordController.text) {
      return 'Konfirmasi kata sandi tidak sama';
    }
    return null;
  }

  void togglePasswordVisibility() => isPasswordHidden.toggle();

  void toggleConfirmPasswordVisibility() => isConfirmPasswordHidden.toggle();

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
      duration: const Duration(seconds: 3),
    );
  }

  /// Kembali ke halaman Login sebelumnya tanpa membuat controller baru.
  void navigateToLogin({String? email}) {
    if (email != null && Get.isRegistered<LoginController>()) {
      Get.find<LoginController>().prefillEmail(email);
    }

    final navigator = Get.key.currentState;
    if (navigator == null) {
      Get.offAllNamed(Routes.LOGIN, arguments: {'email': email ?? ''});
      return;
    }

    var loginRouteFound = false;
    navigator.popUntil((route) {
      if (route.settings.name == Routes.LOGIN) {
        loginRouteFound = true;
        return true;
      }
      return route.isFirst;
    });

    if (!loginRouteFound) {
      Get.offAllNamed(Routes.LOGIN, arguments: {'email': email ?? ''});
    }
  }

  Future<void> register() async {
    if (isLoading.value) return;

    final form = formKey.currentState;
    if (form == null) {
      _showMessage(
        'Form belum siap',
        'Form Register belum terhubung. Tutup lalu buka kembali halaman ini.',
        isError: true,
      );
      return;
    }

    final formIsValid = form.validate();
    final valuesAreValid =
        validateName(nameController.text) == null &&
        validateEmail(emailController.text) == null &&
        validatePassword(passwordController.text) == null &&
        validateConfirmPassword(confirmPasswordController.text) == null;

    if (!formIsValid || !valuesAreValid) {
      _showMessage(
        'Pendaftaran belum berhasil',
        'Periksa kembali nama, email, password, dan konfirmasi password.',
        isError: true,
      );
      return;
    }

    isLoading.value = true;
    final email = emailController.text.trim();

    try {
      // Firebase membuat akun dan otomatis mengautentikasi pengguna.
      await AuthService.to.register(
        name: nameController.text,
        email: email,
        password: passwordController.text,
      );
      if (isClosed) return;

      final returnRoute = AuthService.to.consumeRedirectRoute();
      if (returnRoute != null && returnRoute.isNotEmpty) {
        // Guest yang mendaftar dari Checkout tetap login dan kembali ke Checkout.
        isLoading.value = false;
        Get.offAllNamed(returnRoute);
        _showMessage(
          'Akun berhasil dibuat',
          'Kamu sudah login. Lanjutkan checkout.',
        );
        return;
      }

      // Registrasi biasa: sign out, lalu minta pengguna login secara normal.
      await AuthService.to.logout();
      if (isClosed) return;

      isLoading.value = false;
      navigateToLogin(email: email);
      _showMessage(
        'Pendaftaran berhasil',
        'Akun tersimpan. Silakan login menggunakan email dan password tadi.',
      );
    } catch (error) {
      if (!isClosed) {
        _showMessage(
          'Pendaftaran gagal',
          AuthService.messageFromError(error),
          isError: true,
        );
      }
    } finally {
      if (!isClosed) isLoading.value = false;
    }
  }
}
