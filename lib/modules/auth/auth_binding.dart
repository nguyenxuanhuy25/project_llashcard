import 'package:get/get.dart';
import 'auth_controller.dart';

/// Binding for Auth pages
class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(() => AuthController());
  }
}
