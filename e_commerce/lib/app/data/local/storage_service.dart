import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import 'cart_local_datasource.dart';
import 'product_image_cache_service.dart';
import 'product_local_datasource.dart';

/// Service terpusat untuk preferensi dan seluruh database Hive CE.
class StorageService extends GetxService {
  static const String _themeKey = 'is_dark_mode';

  late SharedPreferences _prefs;
  final RxBool _isDarkMode = false.obs;
  bool _isChangingTheme = false;

  bool get isDarkMode => _isDarkMode.value;

  ThemeMode get themeMode =>
      _isDarkMode.value ? ThemeMode.dark : ThemeMode.light;

  Future<StorageService> init({bool initHive = true}) async {
    _prefs = await SharedPreferences.getInstance();
    _isDarkMode.value = _prefs.getBool(_themeKey) ?? false;

    if (initHive) {
      await Hive.initFlutter();

      // ProductModel memakai typeId 0, CartItemModel memakai typeId 1.
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(ProductModelAdapter());
      }
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(CartItemModelAdapter());
      }

      if (!Hive.isBoxOpen(ProductLocalDataSourceImpl.productsBoxName)) {
        await Hive.openBox<ProductModel>(
          ProductLocalDataSourceImpl.productsBoxName,
        );
      }
      if (!Hive.isBoxOpen(ProductLocalDataSourceImpl.wishlistBoxName)) {
        await Hive.openBox<ProductModel>(
          ProductLocalDataSourceImpl.wishlistBoxName,
        );
      }
      if (!Hive.isBoxOpen(CartLocalDataSourceImpl.cartBoxName)) {
        await Hive.openBox<CartItemModel>(CartLocalDataSourceImpl.cartBoxName);
      }

      // Pertahankan cache bytes gambar dari patch offline-image Sesi 07.
      if (!Hive.isBoxOpen(ProductImageCacheService.boxName)) {
        await Hive.openBox<Uint8List>(ProductImageCacheService.boxName);
      }
      if (!Get.isRegistered<ProductImageCacheService>()) {
        Get.put<ProductImageCacheService>(
          ProductImageCacheService(),
          permanent: true,
        );
      }
    }

    return this;
  }

  Future<void> toggleTheme() async {
    if (_isChangingTheme) return;
    _isChangingTheme = true;

    final nextIsDark = !_isDarkMode.value;
    try {
      final saved = await _prefs.setBool(_themeKey, nextIsDark);
      if (!saved) {
        Get.snackbar(
          'Tema Tidak Tersimpan',
          'Pengaturan tema gagal disimpan. Silakan coba lagi.',
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 2),
          borderRadius: 12,
        );
        return;
      }

      _isDarkMode.value = nextIsDark;
      Get.changeThemeMode(themeMode);
      _showThemeFeedback(isDarkMode: nextIsDark);
    } finally {
      _isChangingTheme = false;
    }
  }

  void _showThemeFeedback({required bool isDarkMode}) {
    Get.snackbar(
      isDarkMode ? 'Mode Gelap Diaktifkan' : 'Mode Terang Diaktifkan',
      isDarkMode
          ? 'Tampilan hemat daya dan nyaman untuk mata telah aktif.'
          : 'Tampilan cerah bersemangat telah aktif.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: isDarkMode
          ? const Color(0xFF1E293B)
          : const Color(0xFF4F46E5),
      colorText: Colors.white,
      icon: Icon(
        isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
        color: isDarkMode ? const Color(0xFFF59E0B) : Colors.white,
      ),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
      borderRadius: 12,
    );
  }
}
