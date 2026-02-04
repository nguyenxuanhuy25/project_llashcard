import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../app/services/auth_service.dart';
import '../../app/services/firestore_service.dart';
import '../../app/routes/app_routes.dart';
import 'classroom_controller.dart';

/// Classroom List Page - Shows classrooms for teacher/student
class ClassroomListPage extends GetView<ClassroomController> {
  const ClassroomListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Get.find<AuthService>();

    return Scaffold(
      appBar: AppBar(
        title: Text('classrooms'.tr),
        centerTitle: false,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: controller.classroomsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.school_outlined,
                      size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    controller.isTeacher
                        ? 'no_classrooms'.tr
                        : 'not_joined_any'.tr,
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    controller.isTeacher
                        ? 'create_classroom_hint'.tr
                        : 'join_classroom_hint'.tr,
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                ],
              ),
            );
          }

          final classrooms = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: classrooms.length,
            itemBuilder: (context, index) {
              final classroom = classrooms[index];
              final data = classroom.data() as Map<String, dynamic>;
              return _buildClassroomCard(
                  context, classroom.id, data, index, authService);
            },
          );
        },
      ),
      floatingActionButton: controller.isTeacher
          ? FloatingActionButton.extended(
              onPressed: controller.createClassroom,
              icon: const Icon(Icons.add),
              label: Text('create_classroom'.tr),
            )
          : FloatingActionButton.extended(
              onPressed: controller.joinClassroom,
              icon: const Icon(Icons.login),
              label: Text('join_classroom'.tr),
            ),
    );
  }

  Widget _buildClassroomCard(
    BuildContext context,
    String classroomId,
    Map<String, dynamic> data,
    int index,
    AuthService authService,
  ) {
    final name = data['name'] ?? 'classrooms'.tr;
    final description = data['description'] ?? '';
    final inviteCode = data['inviteCode'] ?? '';
    final teacherName = data['teacherName'] ?? '';
    final studentCount = (data['studentIds'] as List?)?.length ?? 0;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withAlpha(30),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            // Header with gradient
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colorScheme.primary,
                    colorScheme.primary.withAlpha(180)
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(50),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.school,
                            color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.people,
                                    size: 16,
                                    color: Colors.white.withAlpha(200)),
                                const SizedBox(width: 4),
                                Text(
                                  '$studentCount ${'students'.tr}',
                                  style: TextStyle(
                                      color: Colors.white.withAlpha(200)),
                                ),
                                if (!controller.isTeacher) ...[
                                  const SizedBox(width: 12),
                                  Icon(Icons.person,
                                      size: 16,
                                      color: Colors.white.withAlpha(200)),
                                  const SizedBox(width: 4),
                                  Text(
                                    teacherName,
                                    style: TextStyle(
                                        color: Colors.white.withAlpha(200)),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Menu button for teacher
                      if (controller.isTeacher)
                        PopupMenuButton<String>(
                          icon:
                              const Icon(Icons.more_vert, color: Colors.white),
                          onSelected: (value) {
                            if (value == 'edit') {
                              _editClassroom(classroomId, name, description);
                            } else if (value == 'delete') {
                              controller.deleteClassroom(classroomId, name);
                            }
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                                value: 'edit', child: Text('edit'.tr)),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('delete_classroom'.tr,
                                  style: const TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                    ],
                  ),
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      description,
                      style: TextStyle(color: Colors.white.withAlpha(180)),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),

            // Body
            Container(
              color: Theme.of(context).cardColor,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Invite code for teacher
                  if (controller.isTeacher)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.vpn_key,
                              color: colorScheme.primary, size: 20),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('invite_code'.tr,
                                  style: TextStyle(
                                      fontSize: 11, color: Colors.grey[600])),
                              Text(
                                inviteCode,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 3,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          IconButton(
                            icon: Icon(Icons.copy, color: colorScheme.primary),
                            onPressed: () {
                              Clipboard.setData(
                                  ClipboardData(text: inviteCode));
                              Get.snackbar('copied'.tr, 'Mã: $inviteCode',
                                  snackPosition: SnackPosition.TOP);
                            },
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 12),

                  // Action buttons row
                  Row(
                    children: [
                      if (controller.isTeacher)
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                _showStudentsList(context, classroomId, name),
                            icon: const Icon(Icons.people, size: 18),
                            label: Text('$studentCount ${'students'.tr}'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      if (controller.isTeacher) const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: FilledButton.icon(
                          onPressed: () => Get.toNamed(
                            Routes.CLASSROOM_DETAIL,
                            arguments: {
                              'id': classroomId,
                              'name': name,
                              'inviteCode': inviteCode
                            },
                          ),
                          icon: const Icon(Icons.arrow_forward, size: 18),
                          label: Text('enter_classroom'.tr),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Leave button for student
                  if (!controller.isTeacher) ...[
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () =>
                          controller.leaveClassroom(classroomId, name),
                      icon: Icon(Icons.exit_to_app,
                          color: Colors.orange[700], size: 18),
                      label: Text('leave_classroom'.tr,
                          style: TextStyle(color: Colors.orange[700])),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index * 80).ms).slideY(begin: 0.15);
  }

  void _showStudentsList(
      BuildContext context, String classroomId, String className) {
    Get.dialog(
      AlertDialog(
        title: Text('${'students_list'.tr} - $className'),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: controller.getStudents(classroomId),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final students = snapshot.data!;
              if (students.isEmpty) {
                return Center(child: Text('no_students'.tr));
              }

              return ListView.builder(
                itemCount: students.length,
                itemBuilder: (context, index) {
                  final student = students[index];
                  final name = student['fullName'] ?? 'students'.tr;
                  final avatar = student['avatarBase64'];

                  return ListTile(
                    leading: _buildStudentAvatar(name, avatar),
                    title: Text(name),
                    subtitle: Text(student['email'] ?? ''),
                  );
                },
              );
            },
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Get.back(),
            child: Text('close'.tr),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentAvatar(String name, String? avatarBase64) {
    if (avatarBase64 != null && avatarBase64.isNotEmpty) {
      try {
        return CircleAvatar(
          backgroundImage: MemoryImage(base64Decode(avatarBase64)),
        );
      } catch (_) {}
    }
    // Fallback: show initials
    final initials = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return CircleAvatar(
      backgroundColor: Colors.indigo.withAlpha(51),
      child:
          Text(initials, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  void _editClassroom(
      String classroomId, String currentName, String currentDesc) async {
    final nameController = TextEditingController(text: currentName);
    final descController = TextEditingController(text: currentDesc);

    final result = await Get.dialog<bool>(
      AlertDialog(
        title: Text('edit_classroom'.tr),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'classroom_name'.tr,
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'description'.tr,
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Get.back(result: false),
              child: Text('cancel'.tr)),
          ElevatedButton(
              onPressed: () => Get.back(result: true), child: Text('save'.tr)),
        ],
      ),
    );

    if (result == true && nameController.text.isNotEmpty) {
      await Get.find<FirestoreService>().updateClassroom(
        classroomId,
        name: nameController.text.trim(),
        description: descController.text.trim(),
      );
      Get.snackbar('success'.tr, 'classroom_updated'.tr);
    }
  }
}
