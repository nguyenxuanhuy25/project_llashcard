import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../app/services/auth_service.dart';
import '../../app/routes/app_routes.dart';
import 'exam_controller.dart';

/// Exam List Page - Shows exams for both teacher and student
class ExamListPage extends GetView<ExamController> {
  const ExamListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Get.find<AuthService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bài kiểm tra'),
        centerTitle: false,
      ),
      body: Obx(() {
        if (authService.isTeacher) {
          return _buildTeacherView(context);
        } else {
          return _buildStudentView(context);
        }
      }),
      floatingActionButton: Obx(() {
        if (authService.isTeacher) {
          return FloatingActionButton.extended(
            onPressed: () => Get.toNamed(Routes.CREATE_EXAM),
            icon: const Icon(Icons.add),
            label: const Text('Tạo bài kiểm tra'),
          );
        }
        return const SizedBox.shrink();
      }),
    );
  }

  // =================== TEACHER VIEW ===================
  Widget _buildTeacherView(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: controller.getTeacherExams(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.quiz_outlined, size: 80, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'Chưa có bài kiểm tra nào',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tạo bài kiểm tra từ bộ thẻ của bạn',
                  style: TextStyle(color: Colors.grey[500]),
                ),
              ],
            ),
          );
        }

        final exams = snapshot.data!.docs;
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: exams.length,
          itemBuilder: (context, index) {
            final exam = exams[index];
            final data = exam.data() as Map<String, dynamic>;
            return _buildTeacherExamCard(context, exam.id, data, index);
          },
        );
      },
    );
  }

  Widget _buildTeacherExamCard(
    BuildContext context,
    String examId,
    Map<String, dynamic> data,
    int index,
  ) {
    final isVisible = data['isVisible'] ?? false;
    final questionsCount = (data['questions'] as List?)?.length ?? 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isVisible
                ? Colors.green.withAlpha(30)
                : Colors.grey.withAlpha(30),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            isVisible ? Icons.visibility : Icons.visibility_off,
            color: isVisible ? Colors.green : Colors.grey,
          ),
        ),
        title: Text(
          data['title'] ?? 'Bài kiểm tra',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('$questionsCount câu hỏi'),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (data['description']?.isNotEmpty ?? false)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(data['description']),
                  ),
                Row(
                  children: [
                    // Toggle visibility
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            controller.toggleVisibility(examId, !isVisible),
                        icon: Icon(isVisible
                            ? Icons.visibility_off
                            : Icons.visibility),
                        label: Text(isVisible ? 'Ẩn' : 'Mở cho HS'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              isVisible ? Colors.orange : Colors.green,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // View submissions
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Get.toNamed(
                          Routes.SUBMISSION,
                          arguments: {'examId': examId, 'title': data['title']},
                        ),
                        icon: const Icon(Icons.people),
                        label: const Text('Xem bài làm'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Delete button
                TextButton.icon(
                  onPressed: () => controller.deleteExam(examId),
                  icon: const Icon(Icons.delete, color: Colors.red),
                  label: const Text('Xóa bài kiểm tra',
                      style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.1);
  }

  // =================== STUDENT VIEW ===================
  Widget _buildStudentView(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: controller.getVisibleExams(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.quiz_outlined, size: 80, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'Chưa có bài kiểm tra',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  'Đợi giáo viên mở bài kiểm tra',
                  style: TextStyle(color: Colors.grey[500]),
                ),
              ],
            ),
          );
        }

        final exams = snapshot.data!.docs;
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: exams.length,
          itemBuilder: (context, index) {
            final exam = exams[index];
            final data = exam.data() as Map<String, dynamic>;
            return _buildStudentExamCard(context, exam.id, data, index);
          },
        );
      },
    );
  }

  Widget _buildStudentExamCard(
    BuildContext context,
    String examId,
    Map<String, dynamic> data,
    int index,
  ) {
    final questionsCount = (data['questions'] as List?)?.length ?? 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withAlpha(30),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.quiz,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        title: Text(
          data['title'] ?? 'Bài kiểm tra',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$questionsCount câu hỏi'),
            if (data['createdByName'] != null)
              Text(
                'Giáo viên: ${data['createdByName']}',
                style: TextStyle(color: Colors.grey[600]),
              ),
          ],
        ),
        trailing: ElevatedButton(
          onPressed: () => Get.toNamed(
            Routes.TAKE_EXAM,
            arguments: {'examId': examId},
          ),
          child: const Text('Làm bài'),
        ),
      ),
    ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.1);
  }
}
