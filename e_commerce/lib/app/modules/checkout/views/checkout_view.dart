import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../routes/app_pages.dart';
import '../../cart/controllers/cart_controller.dart';
import '../controllers/checkout_controller.dart';

class CheckoutView extends GetView<CheckoutController> {
  const CheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Get.back(),
        ),
        title: const Text('Pengiriman & Checkout'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          key: const PageStorageKey<String>('checkout-return-form'),
          physics: const AlwaysScrollableScrollPhysics(),
          child: Form(
            key: controller.formKey,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
            _buildSteps(isDark),
            const SizedBox(height: 22),
            Text(
              'Alamat Pengiriman',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: primaryText,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: controller.nameController,
              validator: controller.validateName,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap Penerima',
                hintText: 'Contoh: Haikal Peto',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: controller.phoneController,
              validator: controller.validatePhone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Nomor WhatsApp / Telepon',
                hintText: 'Contoh: 081234567890',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: controller.addressController,
              validator: controller.validateAddress,
              textCapitalization: TextCapitalization.sentences,
              minLines: 3,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Alamat Lengkap Rumah',
                hintText: 'Jalan, nomor rumah, RT/RW, kelurahan, kecamatan, kota/kabupaten',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: controller.notesController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Catatan untuk Kurir (opsional)',
                hintText: 'Contoh: rumah pagar hitam',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Pilih Kurir Ekspedisi',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: primaryText,
              ),
            ),
            const SizedBox(height: 10),
            Obx(
              () => Column(
                children: List.generate(controller.courierOptions.length, (i) {
                  final option = controller.courierOptions[i];
                  final selected = controller.selectedCourierIndex.value == i;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => controller.selectCourier(i),
                      child: Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurfaceCard : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected
                                ? AppColors.primary
                                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                            width: selected ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              i == 2 ? Icons.bolt_rounded : Icons.local_shipping_outlined,
                              color: selected ? AppColors.primary : secondaryText,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    option.name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: primaryText,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    option.estimatedTime,
                                    style: TextStyle(fontSize: 11, color: secondaryText),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              Get.find<CartController>().formatRupiah(option.cost),
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Radio<int>(
                              value: i,
                              groupValue: controller.selectedCourierIndex.value,
                              onChanged: (_) => controller.selectCourier(i),
                              activeColor: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Metode Pembayaran',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: primaryText,
              ),
            ),
            const SizedBox(height: 10),
            Obx(
              () => Column(
                children: [
                  _paymentOption(
                    isDark: isDark,
                    title: 'COD (Bayar di Tempat)',
                    subtitle: 'Bayar tunai kepada kurir saat pesanan tiba.',
                    icon: Icons.local_shipping_outlined,
                    index: 0,
                  ),
                  const SizedBox(height: 9),
                  _paymentOption(
                    isDark: isDark,
                    title: 'Transfer Bank (BCA / Mandiri)',
                    subtitle: 'Simulasi pembayaran melalui transfer bank.',
                    icon: Icons.account_balance_outlined,
                    index: 1,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Kupon Promo',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: primaryText,
              ),
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                final couponField = TextField(
                  controller: controller.couponController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    hintText: 'Masukkan kode kupon',
                    prefixIcon: Icon(Icons.confirmation_number_outlined),
                  ),
                );

                final applyButton = SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    // Override the app-wide Size.fromHeight() minimum width.
                    // In a Row that style becomes infinite and breaks layout.
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    onPressed: () => controller.applyCoupon(
                      controller.couponController.text,
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Gunakan Kupon'),
                    ),
                  ),
                );

                // Stack controls on narrow screens; use a bounded button in
                // the horizontal layout so the Material theme cannot request
                // an infinite minimum width from the Row.
                if (constraints.maxWidth < 420) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      couponField,
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: applyButton,
                      ),
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: couponField),
                    const SizedBox(width: 10),
                    SizedBox(width: 142, child: applyButton),
                  ],
                );
              },
            ),
            Obx(() {
              if (controller.appliedCouponCode.value.isEmpty) {
                return const SizedBox(height: 8);
              }
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      'Kupon ${controller.appliedCouponCode.value} aktif',
                      style: const TextStyle(
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 18),
            Obx(
              () => Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurfaceCard : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ringkasan Pembayaran',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: primaryText,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _priceRow('Subtotal', Get.find<CartController>().formatRupiah(controller.subtotal), isDark),
                    const SizedBox(height: 8),
                    _priceRow('PPN (11%)', Get.find<CartController>().formatRupiah(controller.tax), isDark),
                    const SizedBox(height: 8),
                    _priceRow('Ongkos Kirim', controller.formattedCourierFee, isDark),
                    if (controller.promoDiscount > 0) ...[
                      const SizedBox(height: 8),
                      _priceRow(
                        'Potongan Promo Kupon',
                        '- ${Get.find<CartController>().formatRupiah(controller.promoDiscount)}',
                        isDark,
                        isDiscount: true,
                      ),
                    ],
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Tagihan',
                          style: TextStyle(fontWeight: FontWeight.bold, color: primaryText),
                        ),
                        Text(
                          controller.formattedGrandTotal,
                          style: const TextStyle(
                            fontSize: 19,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Obx(
        () => Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(isDark ? 50 : 20),
                blurRadius: 10,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            child: SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: controller.isLoading.value ? null : controller.placeOrder,
                icon: controller.isLoading.value
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.check_circle_outline_rounded),
                label: Text(controller.isLoading.value ? 'Memproses...' : 'Bayar Sekarang'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSteps(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceCard : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _step('1', 'Keranjang', true, isDark),
          Container(width: 34, height: 2, color: AppColors.primary),
          _step('2', 'Pengiriman', true, isDark),
          Container(width: 34, height: 2, color: Colors.grey.shade300),
          _step('3', 'Selesai', false, isDark),
        ],
      ),
    );
  }

  Widget _step(String number, String label, bool active, bool isDark) {
    return Column(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: active
              ? AppColors.primary
              : (isDark ? AppColors.darkBorder : Colors.grey.shade300),
          child: Text(number, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
            color: active ? AppColors.primary : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
          ),
        ),
      ],
    );
  }

  Widget _paymentOption({
    required bool isDark,
    required String title,
    required String subtitle,
    required IconData icon,
    required int index,
  }) {
    final selected = controller.selectedPaymentMethod.value == index;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => controller.selectPaymentMethod(index),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurfaceCard : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: selected ? AppColors.primary : (isDark ? Colors.white70 : Colors.black54)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 3),
                  Text(subtitle, style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
                ],
              ),
            ),
            Radio<int>(
              value: index,
              groupValue: controller.selectedPaymentMethod.value,
              onChanged: (_) => controller.selectPaymentMethod(index),
              activeColor: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _priceRow(String label, String value, bool isDark, {bool isDiscount = false}) {
    final normalColor = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: isDiscount ? AppColors.success : normalColor,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isDiscount ? FontWeight.bold : FontWeight.w600,
              color: isDiscount
                  ? AppColors.success
                  : (isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary),
            ),
          ),
        ),
      ],
    );
  }
}
