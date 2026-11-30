import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce/app/core/services/auth_service.dart';
import 'package:e_commerce/app/core/theme/app_colors.dart';
import 'package:e_commerce/app/data/local/storage_service.dart';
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
          IconButton(
            tooltip: 'Akun dan Logout',
            icon: Obx(() {
              final auth = AuthService.to;
              final name = auth.currentUserName.value.trim();
              final email = auth.currentUserEmail.value.trim();
              final initial = name.isNotEmpty
                  ? name[0].toUpperCase()
                  : (email.isNotEmpty ? email[0].toUpperCase() : 'A');

              return CircleAvatar(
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
              );
            }),
            onPressed: () => _handleAccountTap(context),
          ),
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
              // Sudah berada di Beranda.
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

        // Flutter Web tidak mengaktifkan drag mouse untuk scroll secara default.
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
            notificationPredicate: (notification) => notification.depth == 0,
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
                            style: const TextStyle(fontWeight: FontWeight.w700),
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
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Cari sneakers favoritmu...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: const Icon(Icons.tune_rounded),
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
                        onSelected: (_) => controller.changeCategory(category),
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
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: Text('Belum ada produk untuk kategori ini.'),
                    ),
                  )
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
                          onAddToCart: () {
                            controller.addToCart(product);
                            Get.snackbar(
                              'Ditambahkan',
                              '${product.name} berhasil masuk ke keranjang.',
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: AppColors.success,
                              colorText: Colors.white,
                              margin: const EdgeInsets.all(16),
                            );
                          },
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
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
            child: Obx(() {
              final isLoggedIn = auth.isLoggedIn.value;
              final email = auth.currentUserEmail.value;
              final name = auth.currentUserName.value;

              return Column(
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
                                  ? (name.isNotEmpty
                                        ? name
                                        : 'Akun StrideStore')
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
                                color: Theme.of(
                                  sheetContext,
                                ).textTheme.bodySmall?.color,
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
                  const SizedBox(height: 12),
                  if (isLoggedIn) ...[
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.receipt_long_outlined),
                      title: const Text('Riwayat Pesanan'),
                      subtitle: const Text('Lihat pesanan yang pernah dibuat'),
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
                      subtitle: const Text('Lihat produk favoritmu'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        Get.toNamed(Routes.WISHLIST);
                      },
                    ),
                    const Divider(height: 18),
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
              );
            }),
          ),
        );
      },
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
