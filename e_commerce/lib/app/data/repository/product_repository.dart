import '../../core/network/dio_exception.dart';
import '../../core/network/result.dart';
import '../local/product_local_datasource.dart';
import '../models/product_model.dart';
import '../remote/product_remote_datasource.dart';

/// Contract used by the presentation layer for remote, cache, and wishlist data.
abstract class ProductRepository {
  Future<Result<List<ProductModel>, String>> fetchProducts();

  List<ProductModel> getCachedProducts();

  List<ProductModel> getWishlist();

  bool isFavorite(String productId);

  Future<bool> toggleWishlist(ProductModel product);

  Future<void> removeFromWishlist(String productId);

  Future<void> clearWishlist();

  /// True when the last fetch returned Hive cache instead of remote data.
  bool get isLastFetchFromCache;
}

/// Combines REST API and Hive CE using a remote-first, local-fallback strategy.
class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource _remoteDataSource;
  final ProductLocalDataSource _localDataSource;

  ProductRepositoryImpl(this._remoteDataSource, this._localDataSource);

  bool _lastFetchUsedCache = false;

  @override
  bool get isLastFetchFromCache => _lastFetchUsedCache;

  @override
  Future<Result<List<ProductModel>, String>> fetchProducts() async {
    try {
      final remoteProducts = await _remoteDataSource.fetchProducts();

      if (remoteProducts.isNotEmpty) {
        await _localDataSource.cacheProducts(remoteProducts);
      }

      _lastFetchUsedCache = false;
      return Success<List<ProductModel>, String>(remoteProducts);
    } catch (error) {
      // A remote failure should not block the catalog when a local copy exists.
      final cachedProducts = _localDataSource.getCachedProducts();
      if (cachedProducts.isNotEmpty) {
        _lastFetchUsedCache = true;
        return Success<List<ProductModel>, String>(cachedProducts);
      }

      _lastFetchUsedCache = false;
      final failure = error is NetworkFailure
          ? error
          : ErrorHandler.handle(error);
      return Failure<List<ProductModel>, String>(failure.message);
    }
  }

  @override
  List<ProductModel> getCachedProducts() {
    return _localDataSource.getCachedProducts();
  }

  @override
  List<ProductModel> getWishlist() {
    return _localDataSource.getWishlist();
  }

  @override
  bool isFavorite(String productId) {
    return _localDataSource.isFavorite(productId);
  }

  @override
  Future<bool> toggleWishlist(ProductModel product) async {
    if (_localDataSource.isFavorite(product.id)) {
      await _localDataSource.removeFromWishlist(product.id);
      return false;
    }

    await _localDataSource.saveToWishlist(product);
    return true;
  }

  @override
  Future<void> removeFromWishlist(String productId) {
    return _localDataSource.removeFromWishlist(productId);
  }

  @override
  Future<void> clearWishlist() {
    return _localDataSource.clearWishlist();
  }
}
