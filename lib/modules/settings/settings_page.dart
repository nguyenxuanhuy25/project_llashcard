import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../app/services/auth_service.dart';
import '../../app/routes/app_routes.dart';
import 'settings_controller.dart';

/// Settings page
class SettingsPage extends GetView<SettingsController> {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Get.find<AuthService>();

    return Scaffold(
      appBar: AppBar(
        title: Text('settings'.tr),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Account section
          _buildSection(
            context,
            title: 'account'.tr,
            children: [
              Obx(() => ListTile(
                    leading: _buildUserAvatar(context, authService),
                    title: Text(authService.fullName),
                    subtitle: Text(
                      authService.isTeacher ? 'teacher'.tr : 'student'.tr,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Get.toNamed(Routes.PROFILE),
                  )),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: Text(
                  'logout'.tr,
                  style: const TextStyle(color: Colors.red),
                ),
                onTap: () => _showLogoutDialog(context, authService),
              ),
            ],
          ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.1),
          const SizedBox(height: 24),

          // Language section
          _buildSection(
            context,
            title: 'language'.tr,
            children: [
              Obx(() => ListTile(
                    title: Text('english'.tr),
                    leading: const Icon(Icons.language),
                    trailing: controller.currentLanguage.value == 'en_US'
                        ? Icon(Icons.check,
                            color: Theme.of(context).colorScheme.primary)
                        : null,
                    onTap: () => controller.changeLanguage('en_US'),
                  )),
              Obx(() => ListTile(
                    title: Text('vietnamese'.tr),
                    leading: const Icon(Icons.language),
                    trailing: controller.currentLanguage.value == 'vi_VN'
                        ? Icon(Icons.check,
                            color: Theme.of(context).colorScheme.primary)
                        : null,
                    onTap: () => controller.changeLanguage('vi_VN'),
                  )),
              Obx(() => ListTile(
                    title: Text('japanese'.tr),
                    leading: const Icon(Icons.language),
                    trailing: controller.currentLanguage.value == 'ja_JP'
                        ? Icon(Icons.check,
                            color: Theme.of(context).colorScheme.primary)
                        : null,
                    onTap: () => controller.changeLanguage('ja_JP'),
                  )),
            ],
          ).animate().fadeIn(delay: 150.ms).slideX(begin: -0.1),
          const SizedBox(height: 24),

          _buildSection(
            context,
            title: 'appearance'.tr,
            children: [
              Obx(() => SwitchListTile(
                    title: Text('dark_mode'.tr),
                    subtitle: Text('enable_dark_theme'.tr),
                    value: controller.isDarkMode.value,
                    onChanged: controller.toggleDarkMode,
                    secondary: Icon(
                      controller.isDarkMode.value
                          ? Icons.dark_mode
                          : Icons.light_mode,
                    ),
                  )),
            ],
          ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.1),
          const SizedBox(height: 24),
          _buildSection(
            context,
            title: 'study'.tr,
            children: [
              Obx(() => ListTile(
                    title: Text('auto_play_speed'.tr),
                    subtitle: Slider(
                      value: controller.autoPlaySpeed.value,
                      min: 1.0,
                      max: 10.0,
                      divisions: 9,
                      label: '${controller.autoPlaySpeed.value.toInt()}s',
                      onChanged: controller.setAutoPlaySpeed,
                    ),
                    leading: const Icon(Icons.speed),
                  )),
              Obx(() => SwitchListTile(
                    title: Text('show_keyboard_hints'.tr),
                    subtitle: Text('display_shortcuts'.tr),
                    value: controller.showKeyboardHints.value,
                    onChanged: controller.setShowKeyboardHints,
                    secondary: const Icon(Icons.keyboard),
                  )),
            ],
          ).animate().fadeIn(delay: 300.ms).slideX(begin: -0.1),
          const SizedBox(height: 24),
          _buildSection(
            context,
            title: 'shortcuts'.tr,
            children: [
              _buildShortcutItem('Space', 'flip_card'.tr),
              _buildShortcutItem('← / →', 'prev_next_card'.tr),
              _buildShortcutItem('1 / 2 / 3', 'rate_difficulty'.tr),
              _buildShortcutItem('Ctrl + N', 'create_new'.tr),
              _buildShortcutItem('Ctrl + I', 'import_csv'.tr),
              _buildShortcutItem('Esc', 'back'.tr),
            ],
          ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.1),
          const SizedBox(height: 24),
          _buildSection(
            context,
            title: 'info'.tr,
            children: [
              ListTile(
                title: Text('app_name'.tr),
                subtitle: Text('${'version'.tr} 1.0.0'),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).colorScheme.primary,
                        Theme.of(context).colorScheme.secondary,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.style_rounded,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ).animate().fadeIn(delay: 500.ms).slideX(begin: -0.1),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthService authService) {
    Get.dialog(
      AlertDialog(
        title: Text('logout'.tr),
        content: Text('logout_confirm'.tr),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('cancel'.tr),
          ),
          ElevatedButton(
            onPressed: () async {
              await authService.logout();
              Get.offAllNamed(Routes.LOGIN);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: Text('logout'.tr),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
          ),
          const Divider(height: 1),
          ...children,
        ],
      ),
    );
  }

  Widget _buildShortcutItem(String shortcut, String description) {
    return ListTile(
      title: Text(description),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Get.theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          shortcut,
          style: TextStyle(
            fontFamily: 'monospace',
            fontWeight: FontWeight.bold,
            color: Get.theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildUserAvatar(BuildContext context, AuthService authService) {
    final avatarBase64 = authService.avatarBase64;
    if (avatarBase64 != null && avatarBase64.isNotEmpty) {
      try {
        return CircleAvatar(
          backgroundImage: MemoryImage(_decodeBase64(avatarBase64)),
        );
      } catch (_) {}
    }
    return CircleAvatar(
      backgroundColor: Theme.of(context).colorScheme.primary.withAlpha(51),
      child: Icon(
        authService.isTeacher ? Icons.school : Icons.person,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  Uint8List _decodeBase64(String base64String) {
    return base64Decode(base64String);
  }
}
