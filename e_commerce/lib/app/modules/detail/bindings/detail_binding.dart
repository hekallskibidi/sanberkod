import 'package:get/get.dart';

import '../../cart/bindings/cart_binding.dart';
import '../../home/bindings/home_binding.dart';
import '../../home/controllers/home_controller.dart';
import '../controllers/detail_controller.dart';

class DetailBinding extends Bindings {
  @override
  void dependencies() {
    // Re-register Home dependencies defensively if GetX released the route.
    if (!Get.isRegistered<HomeController>()) {
      HomeBinding().dependencies();
    }
    CartBinding().dependencies();

    if (!Get.isRegistered<DetailController>()) {
      Get.lazyPut<DetailController>(() => DetailController());
    }
  }
}
