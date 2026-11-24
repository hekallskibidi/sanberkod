import 'package:get/get.dart';

import '../../../data/repository/product_repository.dart';
import '../../cart/bindings/cart_binding.dart';
import '../../home/bindings/home_binding.dart';
import '../../home/controllers/home_controller.dart';
import '../controllers/wishlist_controller.dart';

class WishlistBinding extends Bindings {
  @override
  void dependencies() {
    // ProductRepository dan HomeController dipastikan siap terlebih dahulu.
    if (!Get.isRegistered<HomeController>()) {
      HomeBinding().dependencies();
    }
    CartBinding().dependencies();

    if (!Get.isRegistered<WishlistController>()) {
      Get.lazyPut<WishlistController>(
        () => WishlistController(Get.find<ProductRepository>()),
      );
    }
  }
}
