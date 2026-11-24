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

  static const int taxRatePercent = 11;
  static const int freeShippingThreshold = 2000000;
  static const int standardShippingFee = 20000;

  int get totalItemCount =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);
  int get uniqueItemCount => items.length;
  int get subtotal => items.fold<int>(0, (sum, item) => sum + item.subtotal);
  int get tax => (subtotal * taxRatePercent / 100).round();

  int get shippingFee {
    if (items.isEmpty) return 0;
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
  String get formattedShippingFee => shippingFee == 0 && items.isNotEmpty
      ? 'Gratis'
      : formatRupiah(shippingFee);
  String get formattedTotalAmount => formatRupiah(totalAmount);

  @override
  void onInit() {
    super.onInit();
    // Box sudah dibuka oleh StorageService sebelum UI dirender.
    items.assignAll(_localDataSource.getCartItems());
  }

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
      items[index] = updatedItem;
    } else {
      updatedItem = CartItemModel(
        product: product,
        selectedSize: size,
        quantity: quantity,
      );
      items.add(updatedItem);
    }

    await _localDataSource.saveCartItem(updatedItem);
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
    await _localDataSource.saveCartItem(updatedItem);
  }

  void decreaseQuantity(String id) {
    unawaited(decreaseQuantityAsync(id));
  }

  Future<void> decreaseQuantityAsync(String id) async {
    final index = items.indexWhere((item) => item.id == id);
    if (index < 0) return;

    final current = items[index];
    if (current.quantity <= 1) {
      items.removeAt(index);
      await _localDataSource.removeCartItem(id);
      return;
    }

    final updatedItem = current.copyWith(quantity: current.quantity - 1);
    items[index] = updatedItem;
    await _localDataSource.saveCartItem(updatedItem);
  }

  void removeItem(String id) {
    unawaited(removeItemAsync(id));
  }

  Future<void> removeItemAsync(String id) async {
    items.removeWhere((item) => item.id == id);
    await _localDataSource.removeCartItem(id);
  }

  /// Compatibility wrapper untuk CartView lama.
  void clearCart() {
    unawaited(clearCartAsync());
  }

  Future<void> clearCartAsync() async {
    items.clear();
    await _localDataSource.clearCart();
  }
}
