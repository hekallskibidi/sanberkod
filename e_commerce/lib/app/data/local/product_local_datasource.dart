import 'package:hive_ce/hive.dart';

import '../models/product_model.dart';

/// Contract for local product cache and persistent wishlist operations.
abstract class ProductLocalDataSource {
  List<ProductModel> getCachedProducts();

  Future<void> cacheProducts(List<ProductModel> products);

  List<ProductModel> getWishlist();

  bool isFavorite(String productId);

  Future<void> saveToWishlist(ProductModel product);

  Future<void> removeFromWishlist(String productId);

  Future<void> clearWishlist();
}

/// Hive CE implementation of [ProductLocalDataSource].
class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  static const String productsBoxName = 'products_box';
  static const String wishlistBoxName = 'wishlist_box';

  Box<ProductModel> get _productsBox =>
      Hive.box<ProductModel>(productsBoxName);

  Box<ProductModel> get _wishlistBox =>
      Hive.box<ProductModel>(wishlistBoxName);

  @override
  List<ProductModel> getCachedProducts() {
    return _productsBox.values.toList(growable: false);
  }

  @override
  Future<void> cacheProducts(List<ProductModel> products) async {
    if (products.isEmpty) return;

    final entries = <String, ProductModel>{
      for (final product in products) product.id: product,
    };
    await _productsBox.putAll(entries);
  }

  @override
  List<ProductModel> getWishlist() {
    return _wishlistBox.values.toList(growable: false);
  }

  @override
  bool isFavorite(String productId) {
    return _wishlistBox.containsKey(productId);
  }

  @override
  Future<void> saveToWishlist(ProductModel product) async {
    await _wishlistBox.put(
      product.id,
      product.copyWith(isFavorite: true),
    );
  }

  @override
  Future<void> removeFromWishlist(String productId) async {
    await _wishlistBox.delete(productId);
  }

  @override
  Future<void> clearWishlist() async {
    await _wishlistBox.clear();
  }
}
