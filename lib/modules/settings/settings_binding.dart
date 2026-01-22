import 'package:get/get.dart';
import 'settings_controller.dart';

/// Binding for Settings page
class SettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SettingsController>(() => SettingsController());
  }
}
