import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/routes/app_routes.dart';
import '../../app/services/auth_service.dart';

/// Controller for authentication
class AuthController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  // Form controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final fullNameController = TextEditingController();

  // Loading state
  final RxBool isLoading = false.obs;

  // Password visibility
  final RxBool isPasswordVisible = false.obs;

  // Role selection
  final RxString selectedRole = 'student'.obs;

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    fullNameController.dispose();
    super.onClose();
  }

  /// Toggle password visibility
  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  /// Login
  Future<void> login() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      Get.snackbar(
        'Thông báo',
        'Vui lòng nhập email và mật khẩu',
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    isLoading.value = true;
    final success = await _authService.login(
      email: emailController.text.trim(),
      password: passwordController.text,
    );
    isLoading.value = false;

    if (success) {
      Get.offAllNamed(Routes.HOME);
    }
  }

  /// Register
  Future<void> register() async {
    if (emailController.text.isEmpty ||
        passwordController.text.isEmpty ||
        fullNameController.text.isEmpty) {
      Get.snackbar(
        'Thông báo',
        'Vui lòng nhập đầy đủ thông tin',
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    if (passwordController.text.length < 6) {
      Get.snackbar(
        'Thông báo',
        'Mật khẩu phải có ít nhất 6 ký tự',
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    isLoading.value = true;
    final success = await _authService.register(
      email: emailController.text.trim(),
      password: passwordController.text,
      fullName: fullNameController.text.trim(),
      role: selectedRole.value,
    );
    isLoading.value = false;

    if (success) {
      // After successful registration, go back to login
      Get.snackbar(
        'Thành công',
        'Đăng ký thành công! Vui lòng đăng nhập',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      Get.back();
    }
  }

  /// Go to register page
  void goToRegister() {
    emailController.clear();
    passwordController.clear();
    fullNameController.clear();
    Get.toNamed(Routes.REGISTER);
  }

  /// Go to login page
  void goToLogin() {
    emailController.clear();
    passwordController.clear();
    fullNameController.clear();
    Get.back();
  }
}
