import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/network/result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/product_model.dart';
import '../../../data/repository/product_repository.dart';
import '../../cart/controllers/cart_controller.dart';

class HomeController extends GetxController {
  HomeController(this._productRepository);

  final ProductRepository _productRepository;

  final RxList<ProductModel> products = <ProductModel>[].obs;
  final selectedCategory = 'Semua'.obs;
  final favoriteIds = <String>{}.obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final hasRemoteData = false.obs;
  final isUsingCache = false.obs;

  // searchQuery mencerminkan input langsung; settledSearchQuery baru berubah
  // setelah pengguna berhenti mengetik selama 300 ms.
  final searchQuery = ''.obs;
  final _settledSearchQuery = ''.obs;
  final sortBy = 'default'.obs;
  final TextEditingController searchController = TextEditingController();

  Worker? _searchWorker;
  bool _isFetching = false;

  static const List<ProductModel> _fallbackProducts = [
    ProductModel(
      id: 'nike-air-jordan-1-retro-high',
      name: 'Nike Air Jordan 1 Retro High',
      category: 'Basketball',
      price: 2499000,
      rating: 4.9,
      reviewCount: 120,
      imageUrl:
          'https://images.unsplash.com/photo-1552346154-21d32810aba3?w=700&q=85',
      description: 'Sneakers ikonik untuk gaya harian dan aktivitas kasual.',
    ),
    ProductModel(
      id: 'nike-air-force-1-07-triple-white',
      name: 'Nike Air Force 1 07 Triple White',
      category: 'Lifestyle',
      price: 1549000,
      rating: 4.8,
      reviewCount: 96,
      imageUrl:
          'https://images.unsplash.com/photo-1595950653106-6c9ebd614d3a?w=700&q=85',
      description: 'Desain klasik dengan siluet clean dan mudah dipadukan.',
    ),
    ProductModel(
      id: 'adidas-ultraboost-light-running',
      name: 'Adidas Ultraboost Light Running',
      category: 'Running',
      price: 2899000,
      rating: 4.7,
      reviewCount: 88,
      imageUrl:
          'https://images.unsplash.com/photo-1584735935682-2f2b69dff9d2?w=700&q=85',
      description: 'Sepatu lari dengan bantalan nyaman untuk latihan harian.',
    ),
    ProductModel(
      id: 'puma-suede-classic-xxi-black',
      name: 'Puma Suede Classic XXI Black',
      category: 'Casual',
      price: 1099000,
      rating: 4.6,
      reviewCount: 74,
      imageUrl:
          'https://images.unsplash.com/photo-1608231387042-66d1773070a5?w=700&q=85',
      description:
          'Sneakers suede bergaya klasik untuk penggunaan sehari-hari.',
    ),
    ProductModel(
      id: 'new-balance-574-core-grey',
      name: 'New Balance 574 Core Grey',
      category: 'Lifestyle',
      price: 1499000,
      rating: 4.8,
      reviewCount: 103,
      imageUrl:
          'https://images.unsplash.com/photo-1539185441755-769473a23570?w=700&q=85',
      description: 'Kenyamanan sepanjang hari dengan desain timeless.',
    ),
    ProductModel(
      id: 'vans-old-skool-classic-skate',
      name: 'Vans Old Skool Classic Skate',
      category: 'Skate',
      price: 999000,
      rating: 4.7,
      reviewCount: 91,
      imageUrl:
          'https://images.unsplash.com/photo-1525966222134-fcfa99b8ae77?w=700&q=85',
      description: 'Model skate klasik dengan side stripe khas Vans.',
    ),
  ];

  CartController get cartController => Get.find<CartController>();
  int get cartCount => cartController.totalItemCount;

  List<String> get categories => [
        'Semua',
        ...products.map((product) => product.category).toSet(),
      ];

  bool get isSortActive => sortBy.value != 'default';

  List<ProductModel> get filteredProducts {
    var list = products.toList(growable: true);

    final category = selectedCategory.value.trim().toLowerCase();
    if (category.isNotEmpty && category != 'semua') {
      list = list
          .where((product) => product.category.toLowerCase() == category)
          .toList(growable: true);
    }

    final query = _settledSearchQuery.value.trim().toLowerCase();
    if (query.isNotEmpty) {
      list = list
          .where(
            (product) =>
                product.name.toLowerCase().contains(query) ||
                product.description.toLowerCase().contains(query),
          )
          .toList(growable: true);
    }

    switch (sortBy.value) {
      case 'price_low':
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_high':
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'rating':
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'default':
      default:
        break;
    }

    return list;
  }

  @override
  void onInit() {
    super.onInit();

    _searchWorker = debounce(
      searchQuery,
      (value) => _settledSearchQuery.value = value,
      time: const Duration(milliseconds: 300),
    );

    final cachedProducts = _productRepository.getCachedProducts();
    favoriteIds.addAll(
      _productRepository.getWishlist().map((product) => product.id),
    );

    if (cachedProducts.isNotEmpty) {
      products.assignAll(cachedProducts);
      isUsingCache.value = true;
    }

    fetchProducts();
  }

  @override
  void onClose() {
    _searchWorker?.dispose();
    searchController.dispose();
    super.onClose();
  }

  Future<void> fetchProducts() async {
    if (_isFetching) return;

    final hadDisplayedProducts = products.isNotEmpty;
    _isFetching = true;

    if (!hadDisplayedProducts) {
      isLoading.value = true;
    }
    errorMessage.value = '';

    try {
      final result = await _productRepository.fetchProducts();

      switch (result) {
        case Success(data: final loadedProducts):
          products.assignAll(loadedProducts);
          isUsingCache.value = _productRepository.isLastFetchFromCache;
          hasRemoteData.value = !isUsingCache.value;

          if (!categories.contains(selectedCategory.value)) {
            selectedCategory.value = 'Semua';
          }

          if (isUsingCache.value) {
            Get.snackbar(
              'Mode Offline',
              'Katalog ditampilkan dari penyimpanan lokal Hive.',
              snackPosition: SnackPosition.BOTTOM,
              duration: const Duration(seconds: 2),
              backgroundColor: AppColors.error,
              colorText: Colors.white,
              icon: const Icon(Icons.cloud_off_rounded, color: Colors.white),
              margin: const EdgeInsets.all(16),
              borderRadius: 12,
            );
          } else {
            Get.snackbar(
              'Katalog Berhasil Diperbarui',
              'Berhasil mengunduh ${loadedProducts.length} sepatu terbaru dari server!',
              snackPosition: SnackPosition.BOTTOM,
              duration: const Duration(seconds: 2),
              backgroundColor: AppColors.success,
              colorText: Colors.white,
              icon: const Icon(Icons.cloud_done_rounded, color: Colors.white),
              margin: const EdgeInsets.all(16),
              borderRadius: 12,
            );
          }

        case Failure(error: final error):
          errorMessage.value = error;
          isUsingCache.value = false;
          hasRemoteData.value = false;

          if (products.isEmpty) {
            products.assignAll(_fallbackProducts);
          }

          if (hadDisplayedProducts) {
            Get.snackbar(
              'Mode Offline',
              'Koneksi ke server gagal dan cache lokal belum tersedia.',
              snackPosition: SnackPosition.BOTTOM,
              duration: const Duration(seconds: 2),
              backgroundColor: AppColors.error,
              colorText: Colors.white,
              icon: const Icon(Icons.wifi_off_rounded, color: Colors.white),
              margin: const EdgeInsets.all(16),
              borderRadius: 12,
            );
          }
      }
    } catch (_) {
      errorMessage.value = 'Gagal memuat katalog. Silakan coba lagi.';
      isUsingCache.value = false;
      hasRemoteData.value = false;

      if (products.isEmpty) {
        products.assignAll(_fallbackProducts);
      }

      if (hadDisplayedProducts) {
        Get.snackbar(
          'Mode Offline',
          'Koneksi ke server gagal. Produk cadangan tetap ditampilkan.',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2),
          backgroundColor: AppColors.error,
          colorText: Colors.white,
          icon: const Icon(Icons.wifi_off_rounded, color: Colors.white),
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
        );
      }
    } finally {
      isLoading.value = false;
      _isFetching = false;
    }
  }

  void changeCategory(String category) {
    if (categories.contains(category)) {
      selectedCategory.value = category;
    }
  }

  bool isFavorite(String productId) => favoriteIds.contains(productId);

  Future<void> toggleFavorite(String productId) async {
    final product = products.firstWhereOrNull((item) => item.id == productId);
    if (product == null) return;

    try {
      final isNowFavorite = await _productRepository.toggleWishlist(product);
      if (isNowFavorite) {
        favoriteIds.add(productId);
        Get.snackbar(
          'Disimpan ke Wishlist',
          '${product.name} berhasil ditambahkan ke daftar favorit.',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2),
          backgroundColor: AppColors.primary,
          colorText: Colors.white,
          icon: const Icon(Icons.favorite_rounded, color: Colors.white),
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
        );
      } else {
        favoriteIds.remove(productId);
        Get.snackbar(
          'Dihapus dari Wishlist',
          '${product.name} tidak lagi ada di daftar favorit.',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2),
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
        );
      }
    } catch (_) {
      Get.snackbar(
        'Wishlist Gagal Diperbarui',
        'Perubahan favorit tidak dapat disimpan ke penyimpanan lokal.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    }
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    _settledSearchQuery.value = '';
  }

  void setSortBy(String sortOption) {
    const validOptions = {'default', 'price_low', 'price_high', 'rating'};
    if (validOptions.contains(sortOption)) {
      sortBy.value = sortOption;
    }
  }

  void resetFilters() {
    clearSearch();
    selectedCategory.value = 'Semua';
    sortBy.value = 'default';
  }

  Future<void> addToCart(
    ProductModel product, {
    int quantity = 1,
    String size = '42',
  }) {
    return cartController.addItemAsync(
      product,
      quantity: quantity,
      size: size,
    );
  }

  void openDetail(ProductModel product) {
    Get.toNamed('/detail', arguments: product);
  }
}
