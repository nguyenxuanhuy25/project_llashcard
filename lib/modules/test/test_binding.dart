import 'package:get/get.dart';
import 'test_controller.dart';

/// Binding for Test page
class TestBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TestController>(() => TestController());
  }
}
