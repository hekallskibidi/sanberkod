import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/product_model.dart';
import '../../../data/repository/product_repository.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../home/controllers/home_controller.dart';

class WishlistController extends GetxController {
  WishlistController(this._productRepository);

  final ProductRepository _productRepository;

  final RxList<ProductModel> wishlist = <ProductModel>[].obs;

  CartController get cartController => Get.find<CartController>();

  int get totalCount => wishlist.length;

  List<ProductModel> get wishlistItems =>
      wishlist.toList(growable: false);

  @override
  void onInit() {
    super.onInit();
    loadWishlist();
  }

  void loadWishlist() {
    wishlist.assignAll(_productRepository.getWishlist());
  }

  Future<void> removeFromWishlist(ProductModel product) async {
    await _productRepository.removeFromWishlist(product.id);
    wishlist.removeWhere((item) => item.id == product.id);

    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().favoriteIds.remove(product.id);
    }
  }

  Future<void> moveToCart(ProductModel product, {String size = '42'}) async {
    cartController.addItem(product, size: size);
    await _productRepository.removeFromWishlist(product.id);
    wishlist.removeWhere((item) => item.id == product.id);

    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().favoriteIds.remove(product.id);
    }

    Get.snackbar(
      'Dipindahkan ke Keranjang',
      '${product.name} berhasil dipindahkan dari wishlist.',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  /// Opens a confirmation dialog before deleting every persisted wishlist item.
  void clearWishlist() {
    if (wishlist.isEmpty) return;

    Get.defaultDialog(
      title: 'Kosongkan Wishlist?',
      titleStyle: const TextStyle(
        color: AppColors.error,
        fontWeight: FontWeight.w800,
      ),
      middleText:
          'Apakah Anda yakin ingin menghapus seluruh sepatu favorit dari memori penyimpanan lokal?',
      textCancel: 'Batal',
      cancelTextColor: Colors.grey,
      textConfirm: 'Hapus Semua',
      confirmTextColor: Colors.white,
      buttonColor: AppColors.error,
      barrierDismissible: true,
      onConfirm: () async {
        try {
          // Repository delegates to Hive wishlist_box.clear().
          await _productRepository.clearWishlist();

          wishlist.clear();
          if (Get.isRegistered<HomeController>()) {
            Get.find<HomeController>().favoriteIds.clear();
          }

          Get.back();
          Get.snackbar(
            'Wishlist Dikosongkan',
            'Seluruh produk favorit berhasil dihapus dari penyimpanan.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppColors.error,
            colorText: Colors.white,
            icon: const Icon(Icons.delete_sweep_rounded, color: Colors.white),
            margin: const EdgeInsets.all(16),
            borderRadius: 12,
            duration: const Duration(seconds: 2),
          );
        } catch (_) {
          Get.snackbar(
            'Gagal Mengosongkan Wishlist',
            'Penyimpanan lokal tidak dapat diperbarui. Silakan coba lagi.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppColors.error,
            colorText: Colors.white,
            margin: const EdgeInsets.all(16),
            borderRadius: 12,
          );
        }
      },
    );
  }
}
