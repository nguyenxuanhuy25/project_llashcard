import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile/app/services/failures.dart';
import 'package:mobile/app/services/token_storage.dart';
import 'package:mobile/app/routes/app_routes.dart';

/// Reusable error widget with retry functionality
class AppErrorWidget extends StatelessWidget {
  final Failure? failure;
  final String? errorMessage;
  final VoidCallback? onRetry;

  const AppErrorWidget({
    Key? key,
    this.failure,
    this.errorMessage,
    this.onRetry,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Check if token expired
    if (failure is UnauthorizedFailure) {
      _handleTokenExpired();
      return const SizedBox.shrink();
    }

    final message = _getErrorMessage();
    final icon = _getErrorIcon();

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 80,
              color: Colors.red[300],
            ),
            const SizedBox(height: 24),
            Text(
              'Đã xảy ra lỗi',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.red[700],
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Thử lại'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[700],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getErrorMessage() {
    if (errorMessage != null) return errorMessage!;

    if (failure is NetworkFailure) {
      return 'Không thể kết nối đến máy chủ.\nVui lòng kiểm tra kết nối mạng.';
    } else if (failure is ServerFailure) {
      return 'Lỗi máy chủ.\nVui lòng thử lại sau.';
    } else if (failure is UnauthorizedFailure) {
      return 'Phiên đăng nhập đã hết hạn.\nĐang chuyển đến trang đăng nhập...';
    } else {
      return 'Đã xảy ra lỗi không xác định.\nVui lòng thử lại.';
    }
  }

  IconData _getErrorIcon() {
    if (failure is NetworkFailure) {
      return Icons.wifi_off;
    } else if (failure is ServerFailure) {
      return Icons.cloud_off;
    } else if (failure is UnauthorizedFailure) {
      return Icons.lock_clock;
    } else {
      return Icons.error_outline;
    }
  }

  void _handleTokenExpired() async {
    // Clear token
    try {
      final tokenStorage = Get.find<TokenStorage>();
      await tokenStorage.clearToken();
    } catch (e) {
      // TokenStorage not initialized yet
    }

    // Show snackbar
    Get.snackbar(
      'Phiên đăng nhập hết hạn',
      'Vui lòng đăng nhập lại',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red[700],
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );

    // Navigate to login and clear stack
    await Future.delayed(const Duration(seconds: 2));
    Get.offAllNamed(Routes.LOGIN);
  }
}
