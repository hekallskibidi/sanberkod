import 'package:get/get.dart';

import '../../cart/bindings/cart_binding.dart';
import '../controllers/checkout_controller.dart';

class CheckoutBinding extends Bindings {
  @override
  void dependencies() {
    // Cart harus terdaftar sebelum CheckoutController mengambil CartController.
    CartBinding().dependencies();

    // fenix membuat controller dapat dibuat ulang saat user kembali ke Checkout
    // setelah diarahkan ke Login oleh AuthMiddleware.
    if (!Get.isRegistered<CheckoutController>()) {
      Get.lazyPut<CheckoutController>(
        () => CheckoutController(),
        fenix: true,
      );
    }
  }
}
