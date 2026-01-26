import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../app/services/auth_service.dart';
import '../../app/services/firestore_service.dart';

/// Controller for Classroom Management
class ClassroomController extends GetxController {
  final FirestoreService _firestoreService = Get.find<FirestoreService>();
  final AuthService _authService = Get.find<AuthService>();

  final nameController = TextEditingController();
  final descController = TextEditingController();
  final inviteCodeController = TextEditingController();

  bool get isTeacher => _authService.isTeacher;

  @override
  void onClose() {
    nameController.dispose();
    descController.dispose();
    inviteCodeController.dispose();
    super.onClose();
  }

  /// Get classrooms stream based on role
  Stream<QuerySnapshot> get classroomsStream {
    if (isTeacher) {
      return _firestoreService.getTeacherClassrooms();
    } else {
      return _firestoreService.getStudentClassrooms();
    }
  }

  /// Create new classroom (Teacher)
  Future<void> createClassroom() async {
    nameController.clear();
    descController.clear();

    final result = await Get.dialog<bool>(
      AlertDialog(
        title: Text('create_new_classroom'.tr),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Tên lớp học',
                hintText: 'VD: Lớp Anh văn 10A1',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Mô tả (tùy chọn)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Get.back(result: false),
              child: Text('cancel'.tr)),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            child: Text('create'.tr),
          ),
        ],
      ),
    );

    if (result == true && nameController.text.isNotEmpty) {
      final classId = await _firestoreService.createClassroom(
        name: nameController.text.trim(),
        description: descController.text.trim(),
      );
      if (classId != null) {
        Get.snackbar(
          'Thành công',
          'Lớp học đã được tạo!',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green.withAlpha(204),
          colorText: Colors.white,
        );
      }
    }
  }

  /// Join classroom with code (Student)
  Future<void> joinClassroom() async {
    inviteCodeController.clear();

    final result = await Get.dialog<bool>(
      AlertDialog(
        title: Text('join_classroom'.tr),
        content: TextField(
          controller: inviteCodeController,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            labelText: 'Mã lớp học',
            hintText: 'Nhập mã 6 ký tự',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Get.back(result: false),
              child: Text('cancel'.tr)),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            child: Text('join'.tr),
          ),
        ],
      ),
    );

    if (result == true && inviteCodeController.text.isNotEmpty) {
      await _firestoreService.joinClassroom(inviteCodeController.text.trim());
    }
  }

  /// Delete classroom (Teacher)
  Future<void> deleteClassroom(String classroomId, String name) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: Text('delete_classroom'.tr),
        content: Text('delete_classroom_confirm'.trParams({'name': name})),
        actions: [
          TextButton(
              onPressed: () => Get.back(result: false),
              child: Text('cancel'.tr)),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('delete'.tr),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _firestoreService.deleteClassroom(classroomId);
      Get.snackbar('Đã xóa', 'Lớp học đã được xóa',
          snackPosition: SnackPosition.TOP);
    }
  }

  /// Leave classroom (Student)
  Future<void> leaveClassroom(String classroomId, String name) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: Text('leave_classroom'.tr),
        content: Text('leave_classroom_confirm'.trParams({'name': name})),
        actions: [
          TextButton(
              onPressed: () => Get.back(result: false),
              child: Text('cancel'.tr)),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('leave'.tr),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _firestoreService.leaveClassroom(classroomId);
      Get.snackbar('Đã rời', 'Bạn đã rời lớp học',
          snackPosition: SnackPosition.TOP);
    }
  }

  /// Get students in classroom
  Future<List<Map<String, dynamic>>> getStudents(String classroomId) {
    return _firestoreService.getClassroomStudents(classroomId);
  }
}
