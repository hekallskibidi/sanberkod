import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/order_model.dart';
import '../../../routes/app_pages.dart';
import '../controllers/orders_controller.dart';

class OrdersView extends GetView<OrdersController> {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Get.offAllNamed(Routes.HOME),
        ),
        title: const Text('Riwayat Pesanan'),
        actions: [
          IconButton(
            tooltip: 'Belanja Lagi',
            icon: const Icon(Icons.storefront_outlined),
            onPressed: () => Get.offAllNamed(Routes.HOME),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 58,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              scrollDirection: Axis.horizontal,
              itemCount: controller.statusFilters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final status = controller.statusFilters[index];
                return Obx(() {
                  final selected = controller.selectedStatus.value == status;
                  return InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => controller.selectStatus(status),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primary
                            : (isDark
                                  ? AppColors.darkSurfaceCard
                                  : Colors.white),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected
                              ? AppColors.primary
                              : (isDark
                                    ? AppColors.darkBorder
                                    : AppColors.lightBorder),
                        ),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: selected
                              ? FontWeight.bold
                              : FontWeight.w500,
                          color: selected ? Colors.white : mutedColor,
                        ),
                      ),
                    ),
                  );
                });
              },
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.errorMessage.value.isNotEmpty) {
                return _buildMessageState(
                  context,
                  icon: Icons.cloud_off_outlined,
                  title: 'Riwayat Belum Tersedia',
                  message: controller.errorMessage.value,
                  actionLabel: 'Coba Lagi',
                  onAction: controller.initOrderStream,
                );
              }

              final orders = controller.filteredOrders;
              if (orders.isEmpty) {
                final hasAnyOrder = controller.orders.isNotEmpty;
                return _buildMessageState(
                  context,
                  icon: hasAnyOrder
                      ? Icons.filter_alt_off_outlined
                      : Icons.receipt_long_outlined,
                  title: hasAnyOrder
                      ? 'Tidak Ada Pesanan ${controller.selectedStatus.value}'
                      : 'Belum Ada Pesanan',
                  message: hasAnyOrder
                      ? 'Belum ada pesanan dengan status ini.'
                      : 'Pesanan yang kamu buat akan muncul otomatis di sini.',
                  actionLabel: hasAnyOrder
                      ? 'Tampilkan Semua'
                      : 'Mulai Belanja',
                  onAction: hasAnyOrder
                      ? () => controller.selectStatus('Semua')
                      : () => Get.offAllNamed(Routes.HOME),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.initOrderStream,
                color: AppColors.primary,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: orders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, index) =>
                      _buildOrderCard(context, orders[index], isDark: isDark),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageState(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String message,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final mutedColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(18),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 54, color: AppColors.primary),
            ),
            const SizedBox(height: 22),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: mutedColor),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(
    BuildContext context,
    OrderModel order, {
    required bool isDark,
  }) {
    final cardColor = isDark ? AppColors.darkSurfaceCard : Colors.white;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final mutedText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final statusColor = switch (order.status) {
      'Diproses' => AppColors.warning,
      'Dikirim' => AppColors.primary,
      'Selesai' => AppColors.success,
      _ => mutedText,
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.receipt_outlined, size: 17),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  order.id,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withAlpha(24),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  order.status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            order.formattedDate,
            style: TextStyle(fontSize: 11, color: mutedText),
          ),
          const Divider(height: 22),
          if (order.items.isEmpty)
            Text(
              'Rincian produk tidak tersedia.',
              style: TextStyle(color: mutedText),
            )
          else
            ...order.items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: 62,
                        height: 62,
                        color: isDark
                            ? AppColors.darkSurface
                            : const Color(0xFFF1F5F9),
                        child: item.imageUrl.isEmpty
                            ? const Icon(Icons.image_outlined)
                            : Image.network(
                                item.imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.image_not_supported_outlined,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.productName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: primaryText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Size ${item.selectedSize} • ${item.quantity} barang',
                            style: TextStyle(fontSize: 11, color: mutedText),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Harga satuan ${_formatRupiah(item.unitPrice)}',
                            style: TextStyle(fontSize: 11, color: mutedText),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const Divider(height: 10),
          _detailRow('Penerima', order.recipientName, mutedText, primaryText),
          _detailRow('Kurir', order.courier, mutedText, primaryText),
          _detailRow('Pembayaran', order.paymentMethod, mutedText, primaryText),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Belanja',
                    style: TextStyle(fontSize: 11, color: mutedText),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    order.formattedGrandTotal,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              OutlinedButton.icon(
                onPressed: () {
                  Get.snackbar(
                    'Informasi Pesanan',
                    'Pesanan ${order.id} berstatus ${order.status}.',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: AppColors.primary,
                    colorText: Colors.white,
                    margin: const EdgeInsets.all(16),
                  );
                },
                icon: const Icon(Icons.local_shipping_outlined, size: 17),
                label: const Text('Lacak Pesanan'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detailRow(
    String label,
    String value,
    Color mutedColor,
    Color primaryColor,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: TextStyle(fontSize: 11, color: mutedColor),
            ),
          ),
          const Text(': ', style: TextStyle(fontSize: 11)),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: TextStyle(
                fontSize: 11,
                color: primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatRupiah(int amount) {
    final digits = amount.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );
    return 'Rp $digits';
  }
}
