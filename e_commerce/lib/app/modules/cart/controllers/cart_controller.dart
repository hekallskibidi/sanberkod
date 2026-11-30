import 'dart:async';

import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../data/local/cart_local_datasource.dart';
import '../../../data/models/cart_item_model.dart';
import '../../../data/models/product_model.dart';

class CartController extends GetxController {
  CartController({required CartLocalDataSource localDataSource})
      : _localDataSource = localDataSource;

  final CartLocalDataSource _localDataSource;
  final RxList<CartItemModel> items = <CartItemModel>[].obs;

  /// State seleksi hanya untuk UI; skema Hive CartItemModel tidak berubah.
  final RxSet<String> selectedItemIds = <String>{}.obs;

  static const int taxRatePercent = 11;
  static const int freeShippingThreshold = 2000000;
  static const int standardShippingFee = 20000;

  int get totalItemCount =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);
  int get uniqueItemCount => items.length;

  List<CartItemModel> get selectedItems => items
      .where((item) => selectedItemIds.contains(item.id))
      .toList(growable: false);

  bool get isAllSelected =>
      items.isNotEmpty && selectedItemIds.length == items.length;

  int get selectedItemCount =>
      selectedItems.fold<int>(0, (sum, item) => sum + item.quantity);

  int get subtotal =>
      selectedItems.fold<int>(0, (sum, item) => sum + item.subtotal);
  int get tax => (subtotal * taxRatePercent / 100).round();

  int get shippingFee {
    if (selectedItems.isEmpty) return 0;
    return subtotal >= freeShippingThreshold ? 0 : standardShippingFee;
  }

  int get totalAmount => subtotal + tax + shippingFee;

  String formatRupiah(int amount) => NumberFormat.currency(
        locale: 'id_ID',
        symbol: 'Rp ',
        decimalDigits: 0,
      ).format(amount);

  String get formattedSubtotal => formatRupiah(subtotal);
  String get formattedTax => formatRupiah(tax);
  String get formattedShippingFee =>
      shippingFee == 0 && selectedItems.isNotEmpty
          ? 'Gratis'
          : formatRupiah(shippingFee);
  String get formattedTotalAmount => formatRupiah(totalAmount);

  @override
  void onInit() {
    super.onInit();
    // Semua item dipilih secara default saat cart dibuka / app dimulai.
    items.assignAll(_localDataSource.getCartItems());
    selectedItemIds.addAll(items.map((item) => item.id));
  }

  void toggleSelectItem(String cartItemId) {
    if (selectedItemIds.contains(cartItemId)) {
      selectedItemIds.remove(cartItemId);
    } else if (items.any((item) => item.id == cartItemId)) {
      selectedItemIds.add(cartItemId);
    }
  }

  void toggleSelectAll(bool? selectAll) {
    selectedItemIds.clear();
    if (selectAll == true) {
      selectedItemIds.addAll(items.map((item) => item.id));
    }
  }

  bool isItemSelected(String cartItemId) =>
      selectedItemIds.contains(cartItemId);

  /// Compatibility wrapper untuk pemanggil lama di Home/Detail.
  void addItem(ProductModel product, {int quantity = 1, String size = '42'}) {
    unawaited(addItemAsync(product, quantity: quantity, size: size));
  }

  Future<void> addItemAsync(
    ProductModel product, {
    int quantity = 1,
    String size = '42',
  }) async {
    if (quantity <= 0) return;

    final index = items.indexWhere(
      (item) => item.product.id == product.id && item.selectedSize == size,
    );

    late final CartItemModel updatedItem;
    if (index >= 0) {
      final current = items[index];
      updatedItem = current.copyWith(quantity: current.quantity + quantity);
    } else {
      updatedItem = CartItemModel(
        product: product,
        selectedSize: size,
        quantity: quantity,
      );
    }

    // Update synchronously before awaiting Hive so rapid taps accumulate
    // quantities against the latest in-memory value.
    if (index >= 0) {
      items[index] = updatedItem;
    } else {
      items.add(updatedItem);
    }
    selectedItemIds.add(updatedItem.id);

    try {
      await _localDataSource.saveCartItem(updatedItem);
    } catch (_) {
      _restoreItemsFromLocal();
      rethrow;
    }
  }

  void increaseQuantity(String id) {
    unawaited(increaseQuantityAsync(id));
  }

  Future<void> increaseQuantityAsync(String id) async {
    final index = items.indexWhere((item) => item.id == id);
    if (index < 0) return;

    final updatedItem = items[index].copyWith(
      quantity: items[index].quantity + 1,
    );
    items[index] = updatedItem;
    try {
      await _localDataSource.saveCartItem(updatedItem);
    } catch (_) {
      _restoreItemsFromLocal();
      rethrow;
    }
  }

  void decreaseQuantity(String id) {
    unawaited(decreaseQuantityAsync(id));
  }

  Future<void> decreaseQuantityAsync(String id) async {
    final index = items.indexWhere((item) => item.id == id);
    if (index < 0) return;

    final current = items[index];
    if (current.quantity <= 1) {
      await removeItemAsync(id);
      return;
    }

    final updatedItem = current.copyWith(quantity: current.quantity - 1);
    items[index] = updatedItem;
    try {
      await _localDataSource.saveCartItem(updatedItem);
    } catch (_) {
      _restoreItemsFromLocal();
      rethrow;
    }
  }

  void removeItem(String id) {
    unawaited(removeItemAsync(id));
  }

  Future<void> removeItemAsync(String id) async {
    await _localDataSource.removeCartItem(id);
    items.removeWhere((item) => item.id == id);
    selectedItemIds.remove(id);
  }

  /// Menghapus hanya item yang dipilih setelah transaksi Firestore berhasil.
  Future<void> removeSelectedItemsAsync() async {
    final idsToRemove = selectedItemIds.toList(growable: false);
    if (idsToRemove.isEmpty) return;

    try {
      for (final id in idsToRemove) {
        await _localDataSource.removeCartItem(id);
      }

      items.removeWhere((item) => idsToRemove.contains(item.id));
      selectedItemIds.removeAll(idsToRemove);
    } catch (_) {
      // Reconcile memory state with Hive if a multi-item delete partially fails.
      items.assignAll(_localDataSource.getCartItems());
      selectedItemIds.removeWhere(
        (id) => !items.any((item) => item.id == id),
      );
      rethrow;
    }
  }

  void _restoreItemsFromLocal() {
    items.assignAll(_localDataSource.getCartItems());
    selectedItemIds.removeWhere(
      (id) => !items.any((item) => item.id == id),
    );
  }

  /// Compatibility wrapper untuk CartView lama.
  void clearCart() {
    unawaited(clearCartAsync());
  }

  Future<void> clearCartAsync() async {
    await _localDataSource.clearCart();
    items.clear();
    selectedItemIds.clear();
  }
}
