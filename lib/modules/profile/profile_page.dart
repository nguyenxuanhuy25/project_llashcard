import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../app/services/auth_service.dart';

/// Profile Page - View and edit user profile with avatar
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AuthService _authService = Get.find<AuthService>();
  final _nameController = TextEditingController();
  final _imagePicker = ImagePicker();

  bool _isLoading = false;
  String? _newAvatarBase64;

  @override
  void initState() {
    super.initState();
    _nameController.text = _authService.fullName;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final source = await Get.dialog<ImageSource>(
      AlertDialog(
        title: const Text('Chọn ảnh'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Chụp ảnh'),
              onTap: () => Get.back(result: ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Chọn từ thư viện'),
              onTap: () => Get.back(result: ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    final picked = await _imagePicker.pickImage(
      source: source,
      maxWidth: 256,
      maxHeight: 256,
      imageQuality: 70,
    );

    if (picked != null) {
      final bytes = await File(picked.path).readAsBytes();
      setState(() {
        _newAvatarBase64 = base64Encode(bytes);
      });
    }
  }

  Future<void> _saveProfile() async {
    setState(() => _isLoading = true);

    final success = await _authService.updateProfile(
      fullName: _nameController.text.trim(),
      avatarBase64: _newAvatarBase64,
    );

    setState(() => _isLoading = false);

    if (success) {
      Get.snackbar(
        'Thành công',
        'Đã cập nhật hồ sơ',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green.withAlpha(204),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );

      // Return to settings page with result
      Get.back(result: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hồ sơ cá nhân'),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveProfile,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Lưu',
                    style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Avatar section
            Center(
              child: GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  children: [
                    _buildAvatar(),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn().scale(),
            const SizedBox(height: 8),
            Text(
              'Nhấn để thay đổi ảnh đại diện',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
            const SizedBox(height: 32),

            // Name field
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Họ và tên',
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
            const SizedBox(height: 16),

            // Email (read-only)
            Obx(() => TextField(
                  readOnly: true,
                  controller: TextEditingController(
                      text: _authService.currentUser.value?.email ?? ''),
                  decoration: InputDecoration(
                    labelText: 'Email',
                    prefixIcon: const Icon(Icons.email),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey[100],
                  ),
                )).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
            const SizedBox(height: 16),

            // Role (read-only)
            Obx(() => TextField(
                  readOnly: true,
                  controller: TextEditingController(
                      text: _authService.isTeacher ? 'Giáo viên' : 'Học sinh'),
                  decoration: InputDecoration(
                    labelText: 'Vai trò',
                    prefixIcon: Icon(
                      _authService.isTeacher ? Icons.school : Icons.person,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey[100],
                  ),
                )).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    final size = 120.0;

    // New avatar selected
    if (_newAvatarBase64 != null) {
      return CircleAvatar(
        radius: size / 2,
        backgroundImage: MemoryImage(base64Decode(_newAvatarBase64!)),
      );
    }

    // Existing avatar from Firestore
    final existingAvatar = _authService.avatarBase64;
    if (existingAvatar != null && existingAvatar.isNotEmpty) {
      return CircleAvatar(
        radius: size / 2,
        backgroundImage: MemoryImage(base64Decode(existingAvatar)),
      );
    }

    // Default avatar
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: Theme.of(context).colorScheme.primary.withAlpha(50),
      child: Icon(
        Icons.person,
        size: size / 2,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}
