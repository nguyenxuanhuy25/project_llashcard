import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Controller for Settings page
class SettingsController extends GetxController {
  final RxBool isDarkMode = true.obs;
  final RxDouble autoPlaySpeed = 3.0.obs;
  final RxBool showKeyboardHints = true.obs;
  final RxString currentLanguage = 'en_US'.obs;

  @override
  void onInit() {
    super.onInit();
    // Load saved settings (could use SharedPreferences)
    isDarkMode.value = Get.isDarkMode;

    // Set current language based on active locale
    final locale = Get.locale;
    if (locale != null) {
      currentLanguage.value =
          '${locale.languageCode}_${locale.countryCode ?? ""}';
    }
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

  void changeLanguage(String langCode) {
    currentLanguage.value = langCode;
    if (langCode == 'en_US') {
      Get.updateLocale(const Locale('en', 'US'));
    } else if (langCode == 'vi_VN') {
      Get.updateLocale(const Locale('vi', 'VN'));
    } else if (langCode == 'ja_JP') {
      Get.updateLocale(const Locale('ja', 'JP'));
    }
  }
}
