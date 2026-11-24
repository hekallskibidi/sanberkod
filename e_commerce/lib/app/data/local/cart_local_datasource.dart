import 'package:hive_ce/hive.dart';

import '../models/cart_item_model.dart';

/// Kontrak akses database lokal untuk keranjang belanja.
abstract class CartLocalDataSource {
  List<CartItemModel> getCartItems();

  Future<void> saveCartItem(CartItemModel item);

  Future<void> removeCartItem(String cartItemId);

  Future<void> clearCart();
}

/// Implementasi CartLocalDataSource menggunakan Hive CE.
class CartLocalDataSourceImpl implements CartLocalDataSource {
  static const String cartBoxName = 'cart_box';

  Box<CartItemModel> get _cartBox => Hive.box<CartItemModel>(cartBoxName);

  @override
  List<CartItemModel> getCartItems() =>
      _cartBox.values.toList(growable: false);

  @override
  Future<void> saveCartItem(CartItemModel item) async {
    await _cartBox.put(item.id, item);
  }

  @override
  Future<void> removeCartItem(String cartItemId) async {
    await _cartBox.delete(cartItemId);
  }

  @override
  Future<void> clearCart() async {
    await _cartBox.clear();
  }
}
