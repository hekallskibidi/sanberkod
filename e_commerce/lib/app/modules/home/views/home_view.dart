import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce/app/core/services/auth_service.dart';
import 'package:e_commerce/app/core/theme/app_colors.dart';
import 'package:e_commerce/app/data/local/storage_service.dart';
import 'package:e_commerce/app/data/models/product_model.dart';
import 'package:e_commerce/app/routes/app_pages.dart';
import '../controllers/home_controller.dart';
import '../widgets/product_card_shimmer.dart';
import 'components/product_card.dart';
import 'components/promo_banner.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.directions_run_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
                children: const [
                  TextSpan(text: 'Stride'),
                  TextSpan(
                    text: 'Store',
                    style: TextStyle(color: AppColors.primary),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Wishlist Favorit',
            icon: const Icon(Icons.favorite_border_rounded),
            onPressed: () => Get.toNamed(Routes.WISHLIST),
          ),
          IconButton(
            tooltip: 'Riwayat Pesanan',
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => Get.toNamed(Routes.ORDERS),
          ),
          IconButton(
            tooltip: 'Perbarui Katalog',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: controller.fetchProducts,
          ),
          IconButton(
            tooltip: 'Ganti Tema',
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
            onPressed: () => Get.find<StorageService>().toggleTheme(),
          ),
          Obx(() {
            final auth = AuthService.to;
            final name = auth.currentUserName.value.trim();
            final email = auth.currentUserEmail.value.trim();
            final initial = name.isNotEmpty
                ? name[0].toUpperCase()
                : (email.isNotEmpty ? email[0].toUpperCase() : 'A');

            return IconButton(
              tooltip: 'Akun dan Logout',
              icon: CircleAvatar(
                radius: 15,
                backgroundColor: AppColors.primary.withAlpha(22),
                foregroundColor: AppColors.primary,
                child: auth.isLoggedIn.value
                    ? Text(
                        initial,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      )
                    : const Icon(Icons.person_outline_rounded, size: 19),
              ),
              onPressed: () => _handleAccountTap(context),
            );
          }),
          Obx(() {
            final count = controller.cartCount;
            return Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  tooltip: 'Keranjang Belanja',
                  icon: const Icon(Icons.shopping_bag_outlined),
                  onPressed: () => Get.toNamed(Routes.CART),
                ),
                if (count > 0)
                  Positioned(
                    right: 7,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      constraints: const BoxConstraints(
                        minWidth: 17,
                        minHeight: 17,
                      ),
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        count > 99 ? '99+' : '$count',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          }),
          const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              break;
            case 1:
              Get.toNamed(Routes.WISHLIST);
              break;
            case 2:
              Get.toNamed(Routes.ORDERS);
              break;
            case 3:
              _handleAccountTap(context);
              break;
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Wishlist',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Pesanan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Akun',
          ),
        ],
      ),
      body: Obx(() {
        final products = controller.filteredProducts;

        return ScrollConfiguration(
          behavior: const MaterialScrollBehavior().copyWith(
            dragDevices: {
              PointerDeviceKind.touch,
              PointerDeviceKind.mouse,
              PointerDeviceKind.trackpad,
              PointerDeviceKind.stylus,
              PointerDeviceKind.invertedStylus,
            },
          ),
          child: RefreshIndicator(
            onRefresh: controller.fetchProducts,
            color: AppColors.primary,
            displacement: 48,
            child: ListView(
              key: const PageStorageKey<String>('home-product-catalog'),
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              children: [
                Obx(() {
                  final auth = AuthService.to;
                  if (!auth.isLoggedIn.value) {
                    return const SizedBox.shrink();
                  }

                  final name = auth.currentUserName.value.trim();
                  final email = auth.currentUserEmail.value.trim();
                  final greetingName = name.isNotEmpty
                      ? name.split(' ').first
                      : (email.contains('@')
                            ? email.split('@').first
                            : 'Pembeli');

                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(14),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.primary.withAlpha(45),
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          child: Text(
                            greetingName.isNotEmpty
                                ? greetingName[0].toUpperCase()
                                : 'S',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Halo, $greetingName!',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Senang melihatmu kembali di StrideStore.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                if (controller.errorMessage.value.isNotEmpty &&
                    !controller.hasRemoteData.value)
                  _buildOfflineCard(
                    isDark: isDark,
                    message: controller.errorMessage.value,
                    onRetry: controller.fetchProducts,
                  ),
                if (controller.hasRemoteData.value)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success.withAlpha(18),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.success.withAlpha(80),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.cloud_done_rounded,
                          size: 16,
                          color: AppColors.success,
                        ),
                        SizedBox(width: 7),
                        Text(
                          'DATA LIVE • DUMMYJSON • HARGA IDR',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller.searchController,
                        onChanged: controller.onSearchChanged,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Cari sneakers favoritmu...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: Obx(
                            () => Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (controller.searchQuery.value.isNotEmpty)
                                  IconButton(
                                    tooltip: 'Hapus pencarian',
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 20,
                                    ),
                                    onPressed: controller.clearSearch,
                                  ),
                                IconButton(
                                  tooltip: 'Filter dan sortir',
                                  icon: Icon(
                                    Icons.tune_rounded,
                                    color: controller.isSortActive
                                        ? AppColors.primary
                                        : null,
                                  ),
                                  onPressed: () =>
                                      _showFilterSortBottomSheet(context),
                                ),
                              ],
                            ),
                          ),
                          filled: true,
                          fillColor: isDark
                              ? AppColors.darkSurfaceCard
                              : Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const PromoBanner(),
                const SizedBox(height: 20),
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: controller.categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final category = controller.categories[index];
                      final selected =
                          controller.selectedCategory.value == category;
                      return ChoiceChip(
                        label: Text(category),
                        selected: selected,
                        showCheckmark: false,
                        selectedColor: AppColors.primary,
                        backgroundColor: isDark
                            ? AppColors.darkSurfaceCard
                            : Colors.white,
                        labelStyle: TextStyle(
                          color: selected
                              ? Colors.white
                              : (isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) =>
                            controller.changeCategory(category),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Katalog Sneakers',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                    Text(
                      '${products.length} Produk',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (controller.isLoading.value)
                  const ProductGridShimmer(itemCount: 4)
                else if (products.isEmpty)
                  _buildEmptyState(context, isDark)
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: products.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.68,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return Obx(
                        () => ProductCard(
                          title: product.name,
                          category: product.category,
                          price: product.formattedPrice,
                          rating: product.rating,
                          imageUrl: product.imageUrl,
                          isFavorite: controller.isFavorite(product.id),
                          onToggleFavorite: () =>
                              controller.toggleFavorite(product.id),
                          onAddToCart: () =>
                              _showQuickSizeBottomSheet(context, product),
                          onTap: () => controller.openDetail(product),
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 28),
                Center(
                  child: Text(
                    'Tarik layar ke bawah untuk memperbarui katalog',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? AppColors.darkTextMuted
                          : AppColors.lightTextMuted,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      }),
    );
  }

  void _showFilterSortBottomSheet(BuildContext context) {
    var selectedSort = controller.sortBy.value;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Filter & Sortir',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  'Atur urutan produk yang ingin kamu lihat.',
                  style: TextStyle(
                    color: Theme.of(sheetContext)
                        .textTheme
                        .bodySmall
                        ?.color,
                  ),
                ),
                const SizedBox(height: 12),
                _sortOption(
                  title: 'Paling Sesuai',
                  value: 'default',
                  selected: selectedSort,
                  onChanged: (value) =>
                      setSheetState(() => selectedSort = value),
                ),
                _sortOption(
                  title: 'Harga: Terendah ke Tertinggi',
                  value: 'price_low',
                  selected: selectedSort,
                  onChanged: (value) =>
                      setSheetState(() => selectedSort = value),
                ),
                _sortOption(
                  title: 'Harga: Tertinggi ke Terendah',
                  value: 'price_high',
                  selected: selectedSort,
                  onChanged: (value) =>
                      setSheetState(() => selectedSort = value),
                ),
                _sortOption(
                  title: 'Rating Tertinggi',
                  value: 'rating',
                  selected: selectedSort,
                  onChanged: (value) =>
                      setSheetState(() => selectedSort = value),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setSheetState(() => selectedSort = 'default');
                        },
                        child: const Text('Reset'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          controller.setSortBy(selectedSort);
                          Navigator.of(sheetContext).pop();
                        },
                        child: const Text('Terapkan Filter'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _sortOption({
    required String title,
    required String value,
    required String selected,
    required ValueChanged<String> onChanged,
  }) {
    return RadioListTile<String>(
      contentPadding: EdgeInsets.zero,
      dense: true,
      value: value,
      groupValue: selected,
      activeColor: AppColors.primary,
      title: Text(title, style: const TextStyle(fontSize: 14)),
      onChanged: (value) {
        if (value != null) onChanged(value);
      },
    );
  }

  void _showQuickSizeBottomSheet(
    BuildContext context,
    ProductModel product,
  ) {
    const sizes = ['39', '40', '41', '42', '43', '44'];
    var selectedSize = '42';
    var quantity = 1;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          final subtotal = product.price * quantity;
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              20 + MediaQuery.viewInsetsOf(sheetContext).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        product.imageUrl,
                        width: 76,
                        height: 76,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 76,
                          height: 76,
                          color: Theme.of(sheetContext).colorScheme.surface,
                          alignment: Alignment.center,
                          child: const Icon(Icons.image_not_supported_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            product.formattedPrice,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const Text(
                  'Pilih Ukuran',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 9,
                  runSpacing: 9,
                  children: sizes
                      .map(
                        (size) => ChoiceChip(
                          label: Text(size),
                          selected: selectedSize == size,
                          onSelected: (_) =>
                              setSheetState(() => selectedSize = size),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Jumlah',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Kurangi jumlah',
                      onPressed: quantity > 1
                          ? () => setSheetState(() => quantity--)
                          : null,
                      icon: const Icon(Icons.remove_rounded),
                    ),
                    SizedBox(
                      width: 42,
                      child: Text(
                        '$quantity',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Tambah jumlah',
                      onPressed: () => setSheetState(() => quantity++),
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Subtotal',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      controller.cartController.formatRupiah(subtotal),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 50,
                  child: FilledButton.icon(
                    icon: const Icon(Icons.add_shopping_cart_rounded),
                    label: const Text('Tambah ke Keranjang'),
                    onPressed: () async {
                      try {
                        await controller.addToCart(
                          product,
                          quantity: quantity,
                          size: selectedSize,
                        );
                        if (!sheetContext.mounted) return;
                        Navigator.of(sheetContext).pop();
                        Get.snackbar(
                          'Ditambahkan ke Keranjang',
                          '${product.name} • Ukuran $selectedSize • $quantity pasang.',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: AppColors.success,
                          colorText: Colors.white,
                          margin: const EdgeInsets.all(16),
                        );
                      } catch (error, stackTrace) {
                        debugPrint(
                          'Quick add to cart failed: $error\n$stackTrace',
                        );
                        Get.snackbar(
                          'Gagal Menambahkan Produk',
                          'Penyimpanan keranjang lokal gagal. Coba lagi.',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: AppColors.error,
                          colorText: Colors.white,
                          margin: const EdgeInsets.all(16),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isDark) {
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 34, 20, 38),
      child: Column(
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 66,
            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
          ),
          const SizedBox(height: 14),
          Text(
            'Sepatu Tidak Ditemukan',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Coba kata kunci lain atau reset pencarian dan filter untuk melihat seluruh katalog.',
            textAlign: TextAlign.center,
            style: TextStyle(color: secondaryText, height: 1.4),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {
              FocusScope.of(context).unfocus();
              controller.resetFilters();
            },
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Reset Pencarian & Filter'),
          ),
        ],
      ),
    );
  }

  void _handleAccountTap(BuildContext context) {
    if (AuthService.to.isLoggedIn.value) {
      _showAccountSheet(context);
    } else {
      Get.toNamed(Routes.LOGIN);
    }
  }

  void _showAccountSheet(BuildContext context) {
    final auth = AuthService.to;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => Obx(() {
        final isLoggedIn = auth.isLoggedIn.value;
        final email = auth.currentUserEmail.value;
        final name = auth.currentUserName.value;

        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: AppColors.primary.withAlpha(24),
                    child: Icon(
                      isLoggedIn
                          ? Icons.person_rounded
                          : Icons.person_outline_rounded,
                      color: AppColors.primary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isLoggedIn
                              ? (name.isNotEmpty ? name : 'Akun StrideStore')
                              : 'Mode Tamu',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          isLoggedIn ? email : 'Kamu belum masuk ke akun.',
                          style: TextStyle(
                            fontSize: 13,
                            color: Theme.of(sheetContext)
                                .textTheme
                                .bodySmall
                                ?.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.success.withAlpha(15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.verified_user_outlined,
                      size: 18,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: 9),
                    Text(
                      isLoggedIn
                          ? 'Terautentikasi dengan Firebase'
                          : 'Belum terautentikasi',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (isLoggedIn) ...[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.receipt_long_outlined),
                  title: const Text('Riwayat Pesanan'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    Get.toNamed(Routes.ORDERS);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.favorite_border_rounded),
                  title: const Text('Wishlist'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    Get.toNamed(Routes.WISHLIST);
                  },
                ),
              ],
              const SizedBox(height: 8),
              if (isLoggedIn)
                SizedBox(
                  height: 48,
                  child: FilledButton.icon(
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Logout'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.error,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () async {
                      final confirmed = await showDialog<bool>(
                        context: sheetContext,
                        builder: (dialogContext) => AlertDialog(
                          title: const Text('Keluar dari akun?'),
                          content: const Text(
                            'Kamu perlu login kembali untuk mengakses Checkout.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.of(dialogContext).pop(false),
                              child: const Text('Batal'),
                            ),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.error,
                              ),
                              onPressed: () =>
                                  Navigator.of(dialogContext).pop(true),
                              child: const Text('Ya, Logout'),
                            ),
                          ],
                        ),
                      );

                      if (confirmed != true) return;
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }

                      try {
                        await auth.logout();
                        Get.offAllNamed(Routes.LOGIN);
                        Get.snackbar(
                          'Berhasil Logout',
                          'Kamu sudah keluar dari akun StrideStore.',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: AppColors.success,
                          colorText: Colors.white,
                          margin: const EdgeInsets.all(16),
                        );
                      } catch (error, stackTrace) {
                        debugPrint(
                          'Firebase logout failed: $error\n$stackTrace',
                        );
                        Get.snackbar(
                          'Logout Gagal',
                          'Sesi belum berhasil diakhiri. Periksa koneksi lalu coba lagi.',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: AppColors.error,
                          colorText: Colors.white,
                          margin: const EdgeInsets.all(16),
                        );
                      }
                    },
                  ),
                )
              else
                SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.login_rounded),
                    label: const Text('Masuk ke Akun'),
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      Get.offAllNamed(Routes.LOGIN);
                    },
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildOfflineCard({
    required bool isDark,
    required String message,
    required VoidCallback onRetry,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.error.withAlpha(isDark ? 34 : 16),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.error.withAlpha(90)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.wifi_off_rounded, color: AppColors.error),
              SizedBox(width: 8),
              Text(
                'Gagal Memuat Produk',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(message),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ),
        ],
      ),
    );
  }
}
