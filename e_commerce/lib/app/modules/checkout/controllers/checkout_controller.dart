import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../../routes/app_pages.dart';

class CourierOption {
  const CourierOption({
    required this.name,
    required this.estimatedTime,
    required this.cost,
  });

  final String name;
  final String estimatedTime;
  final int cost;
}

/// Mengelola form pengiriman, ongkir kurir, kupon, dan penyelesaian checkout.
class CheckoutController extends GetxController {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController phoneController;
  late final TextEditingController addressController;
  late final TextEditingController notesController;
  late final TextEditingController couponController;

  final selectedCourierIndex = 0.obs;
  final selectedPaymentMethod = 0.obs;
  final isLoading = false.obs;
  final discountAmount = 0.obs;
  final appliedCouponCode = ''.obs;

  static final RegExp _phoneRegex = RegExp(r'^(?:\+62|62|0)8[0-9]{7,11}$');

  final List<CourierOption> courierOptions = const [
    CourierOption(
      name: 'JNE Reguler',
      estimatedTime: '2–3 hari kerja',
      cost: 25000,
    ),
    CourierOption(
      name: 'SiCepat BEST',
      estimatedTime: '1–2 hari kerja',
      cost: 22000,
    ),
    CourierOption(
      name: 'GoSend Instant',
      estimatedTime: 'Tiba hari ini (3–4 jam)',
      cost: 35000,
    ),
  ];

  CartController get cart => Get.find<CartController>();

  int get subtotal => cart.subtotal;
  int get tax => cart.tax;
  int get courierFee => cart.items.isEmpty
      ? 0
      : courierOptions[selectedCourierIndex.value].cost;
  int get promoDiscount => discountAmount.value;
  int get grandTotal {
    final total = subtotal + tax + courierFee - promoDiscount;
    return total < 0 ? 0 : total;
  }

  String get formattedCourierFee => cart.formatRupiah(courierFee);
  String get formattedGrandTotal => cart.formatRupiah(grandTotal);

  @override
  void onInit() {
    super.onInit();
    nameController = TextEditingController();
    phoneController = TextEditingController();
    addressController = TextEditingController();
    notesController = TextEditingController();
    couponController = TextEditingController();
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    notesController.dispose();
    couponController.dispose();
    super.onClose();
  }

  String? validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Nama penerima wajib diisi.';
    if (name.length < 3) return 'Nama minimal 3 karakter.';
    return null;
  }

  String? validatePhone(String? value) {
    final phone = (value ?? '').replaceAll(RegExp(r'[\s-]'), '');
    if (phone.isEmpty) return 'Nomor WhatsApp wajib diisi.';
    if (!_phoneRegex.hasMatch(phone)) {
      return 'Masukkan nomor Indonesia yang valid, contoh 081234567890.';
    }
    return null;
  }

  String? validateAddress(String? value) {
    final address = value?.trim() ?? '';
    if (address.isEmpty) return 'Alamat lengkap wajib diisi.';
    if (address.length < 10) return 'Alamat minimal 10 karakter.';
    return null;
  }

  void selectCourier(int index) {
    if (index >= 0 && index < courierOptions.length) {
      selectedCourierIndex.value = index;
    }
  }

  void selectPaymentMethod(int index) {
    if (index == 0 || index == 1) selectedPaymentMethod.value = index;
  }

  void applyCoupon(String couponCode) {
    final code = couponCode.trim().toUpperCase();
    if (code == 'SMKBISA' || code == 'KICKS10') {
      discountAmount.value = 25000;
      appliedCouponCode.value = code;
      Get.snackbar(
        'Kupon Berhasil Dipasang! 🎉',
        'Hemat Rp 25.000 untuk pesanan sneakers impianmu.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.success,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 2),
      );
      return;
    }

    Get.snackbar(
      'Kupon Tidak Valid',
      'Kode kupon promo tidak ditemukan atau telah kedaluwarsa.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.error,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
    );
  }

  Future<void> placeOrder() async {
    if (isLoading.value) return;

    final form = formKey.currentState;
    if (form == null || !form.validate()) return;

    if (cart.items.isEmpty) {
      Get.snackbar(
        'Keranjang Kosong',
        'Tambahkan produk sebelum membuat pesanan.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    isLoading.value = true;
    try {
      // Proses demo lokal: tidak mengirim transaksi ke backend/cloud.
      await cart.clearCartAsync();
      if (isClosed) return;

      Get.defaultDialog(
        title: 'Pesanan Berhasil! 🎉',
        titleStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        middleText:
            'Terima kasih, ${nameController.text.trim()}! Pesanan simulasi berhasil dibuat dan keranjang telah dikosongkan.',
        textConfirm: 'Lihat Riwayat Pesanan',
        confirmTextColor: Colors.white,
        buttonColor: AppColors.primary,
        barrierDismissible: false,
        onConfirm: () {
          Get.back();
          Get.offAllNamed(Routes.ORDERS);
        },
      );
    } finally {
      if (!isClosed) isLoading.value = false;
    }
  }
}
