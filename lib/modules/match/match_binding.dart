import 'package:get/get.dart';
import 'match_controller.dart';

/// Binding for Match page
class MatchBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MatchController>(() => MatchController());
  }
}
