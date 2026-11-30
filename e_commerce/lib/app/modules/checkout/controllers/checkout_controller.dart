import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/order_model.dart';
import '../../../routes/app_pages.dart';
import '../../cart/controllers/cart_controller.dart';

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

/// Mengelola form pengiriman, ongkir, kupon, dan penyimpanan transaksi cloud.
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
  int get courierFee =>
      cart.selectedItems.isEmpty ? 0 : courierOptions[selectedCourierIndex.value].cost;
  int get promoDiscount => discountAmount.value;
  int get grandTotal {
    final total = subtotal + tax + courierFee - promoDiscount;
    return total < 0 ? 0 : total;
  }

  String get formattedCourierFee => cart.formatRupiah(courierFee);
  String get formattedGrandTotal => cart.formatRupiah(grandTotal);

  String get selectedPaymentMethodLabel => selectedPaymentMethod.value == 0
      ? 'COD (Bayar di Tempat)'
      : 'Transfer Bank (BCA / Mandiri)';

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

  /// Simpan order terpilih ke Firestore, lalu hapus hanya item yang diproses.
  Future<void> placeOrder() async {
    if (isLoading.value) return;

    final form = formKey.currentState;
    if (form == null || !form.validate()) return;

    if (cart.items.isEmpty || cart.selectedItems.isEmpty) {
      Get.snackbar(
        'Pilih Item untuk Checkout',
        'Centang minimal satu produk di keranjang sebelum membuat pesanan.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    final user = AuthService.to.currentUser;
    if (user == null || user.uid.isEmpty) {
      Get.snackbar(
        'Login Diperlukan',
        'Silakan login sebelum menyimpan transaksi pesanan.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      Get.offNamed(Routes.LOGIN);
      return;
    }

    isLoading.value = true;
    try {
      final now = DateTime.now();
      final ordersCollection = FirebaseFirestore.instance.collection('orders');
      final generatedDocumentId = ordersCollection.doc().id;
      final invoiceSuffix = generatedDocumentId.substring(0, 6).toUpperCase();
      final invoiceNumber =
          'ORD-${DateFormat('yyyyMMdd').format(now)}-$invoiceSuffix';
      final orderDocument = ordersCollection.doc(invoiceNumber);

      final selectedItems = cart.selectedItems;
      final order = OrderModel(
        id: invoiceNumber,
        userId: user.uid,
        userEmail: user.email ?? AuthService.to.currentUserEmail.value,
        recipientName: nameController.text.trim(),
        recipientPhone: phoneController.text.trim(),
        shippingAddress: addressController.text.trim(),
        shippingNotes: notesController.text.trim(),
        courier: courierOptions[selectedCourierIndex.value].name,
        courierEstimate: courierOptions[selectedCourierIndex.value].estimatedTime,
        paymentMethod: selectedPaymentMethodLabel,
        couponCode: appliedCouponCode.value,
        items: selectedItems
            .map(
              (cartItem) => OrderItemModel(
                productId: cartItem.product.id,
                productName: cartItem.product.name,
                category: cartItem.product.category,
                imageUrl: cartItem.product.imageUrl,
                selectedSize: cartItem.selectedSize,
                unitPrice: cartItem.product.price,
                quantity: cartItem.quantity,
                subtotal: cartItem.subtotal,
              ),
            )
            .toList(growable: false),
        subtotal: subtotal,
        tax: tax,
        courierFee: courierFee,
        discount: promoDiscount,
        grandTotal: grandTotal,
        status: 'Selesai',
        createdAt: now,
      );

      await orderDocument.set(order.toMap());

      var selectedItemsRemoved = true;
      try {
        await cart.removeSelectedItemsAsync();
      } catch (error, stackTrace) {
        selectedItemsRemoved = false;
        debugPrint(
          'Order saved but selected cart item cleanup failed: '
          '$error\n$stackTrace',
        );
      }

      if (isClosed) return;

      Get.snackbar(
        selectedItemsRemoved ? 'Pesanan Berhasil Disimpan 🎉' : 'Pesanan Tersimpan',
        selectedItemsRemoved
            ? 'Invoice $invoiceNumber tersimpan di Cloud Firestore.'
            : 'Invoice tersimpan, tetapi sebagian item terpilih belum berhasil dihapus dari keranjang.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: selectedItemsRemoved
            ? AppColors.success
            : AppColors.warning,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      );

      Get.offNamed(Routes.ORDERS);
    } on FirebaseException catch (error) {
      if (!isClosed) {
        Get.snackbar(
          'Gagal Menyimpan Pesanan',
          _firestoreErrorMessage(error),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.error,
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 4),
        );
      }
    } catch (error, stackTrace) {
      debugPrint('Unexpected checkout persistence error: $error\n$stackTrace');
      if (!isClosed) {
        Get.snackbar(
          'Gagal Menyimpan Pesanan',
          'Terjadi kesalahan saat menyimpan transaksi. Keranjang tetap dipertahankan; coba lagi.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.error,
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 4),
        );
      }
    } finally {
      if (!isClosed) isLoading.value = false;
    }
  }

  String _firestoreErrorMessage(FirebaseException error) {
    switch (error.code) {
      case 'permission-denied':
        return 'Akses Firestore ditolak. Periksa Security Rules dan pastikan userId sesuai akun yang login.';
      case 'unavailable':
        return 'Firestore sedang tidak tersedia. Periksa koneksi internet lalu coba lagi.';
      case 'failed-precondition':
        return 'Firestore belum siap. Periksa konfigurasi database di Firebase Console.';
      default:
        return error.message ?? 'Periksa konfigurasi Firestore dan coba lagi.';
    }
  }
}
