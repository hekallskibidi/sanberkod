import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../../../data/models/order_model.dart';

/// Mendengarkan perubahan collection orders secara real-time untuk satu UID.
class OrdersController extends GetxController {
  OrdersController({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  final RxList<OrderModel> orders = <OrderModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;
  final RxString selectedStatus = 'Semua'.obs;

  final List<String> statusFilters = const [
    'Semua',
    'Diproses',
    'Dikirim',
    'Selesai',
  ];

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _ordersSubscription;

  List<OrderModel> get filteredOrders {
    final currentStatus = selectedStatus.value;
    if (currentStatus == 'Semua') return orders.toList(growable: false);
    return orders
        .where((order) => order.status == currentStatus)
        .toList(growable: false);
  }

  @override
  void onInit() {
    super.onInit();
    unawaited(initOrderStream());
  }

  Future<void> initOrderStream() async {
    await _ordersSubscription?.cancel();
    _ordersSubscription = null;

    final userId = AuthService.to.currentUserId.value;
    if (userId.isEmpty) {
      orders.clear();
      errorMessage.value = 'Login diperlukan untuk melihat riwayat pesanan.';
      isLoading.value = false;
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      _ordersSubscription = _firestore
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .snapshots()
          .listen(
            (snapshot) {
              final fetchedOrders = snapshot.docs.map((document) {
                return OrderModel.fromMap(
                  document.data(),
                  documentId: document.id,
                );
              }).toList();

              // Pengurutan dilakukan di memori agar query hanya memakai where
              // dan tidak memerlukan composite index tambahan.
              fetchedOrders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
              orders.assignAll(fetchedOrders);
              isLoading.value = false;
              errorMessage.value = '';
            },
            onError: (Object error, StackTrace stackTrace) {
              errorMessage.value = _readErrorMessage(error);
              isLoading.value = false;
            },
          );
    } catch (error) {
      errorMessage.value = _readErrorMessage(error);
      isLoading.value = false;
    }
  }

  void selectStatus(String status) {
    if (statusFilters.contains(status)) selectedStatus.value = status;
  }

  String _readErrorMessage(Object error) {
    if (error is FirebaseException && error.code == 'permission-denied') {
      return 'Firestore menolak akses. Periksa Security Rules untuk collection orders.';
    }
    if (error is FirebaseException && error.code == 'unavailable') {
      return 'Firestore tidak dapat dijangkau. Periksa koneksi internet.';
    }
    return 'Riwayat pesanan gagal dimuat. Coba muat ulang.';
  }

  @override
  void onClose() {
    unawaited(_ordersSubscription?.cancel());
    _ordersSubscription = null;
    super.onClose();
  }
}
