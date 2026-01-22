import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Controller for Settings page
class SettingsController extends GetxController {
  final RxBool isDarkMode = true.obs;
  final RxDouble autoPlaySpeed = 3.0.obs;
  final RxBool showKeyboardHints = true.obs;

  @override
  void onInit() {
    super.onInit();
    // Load saved settings (could use SharedPreferences)
    isDarkMode.value = Get.isDarkMode;
  }

  void toggleDarkMode(bool value) {
    isDarkMode.value = value;
    Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
  }

  void setAutoPlaySpeed(double value) {
    autoPlaySpeed.value = value;
  }

  void setShowKeyboardHints(bool value) {
    showKeyboardHints.value = value;
  }
}
