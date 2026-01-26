import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'exam_controller.dart';

/// Page for teacher to view student submissions
class ExamSubmissionsPage extends GetView<ExamController> {
  const ExamSubmissionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final examId = Get.arguments['examId'] as String;
    final title = Get.arguments['title'] as String?;

    return Scaffold(
      appBar: AppBar(
        title: Text(title ?? 'student_submissions'.tr),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: controller.getSubmissions(examId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'no_submissions'.tr,
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          final submissions = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: submissions.length,
            itemBuilder: (context, index) {
              final sub = submissions[index];
              final data = sub.data() as Map<String, dynamic>;
              return _buildSubmissionCard(context, data, index);
            },
          );
        },
      ),
    );
  }

  Widget _buildSubmissionCard(
    BuildContext context,
    Map<String, dynamic> data,
    int index,
  ) {
    final correctCount = data['correctCount'] ?? 0;
    final totalCount = data['totalCount'] ?? 1;
    final scorePercent = data['scorePercent'] ?? 0.0;
    final studentName = data['studentName'] ?? 'Học sinh';
    final submittedAt = data['submittedAt'] as Timestamp?;

    Color scoreColor;
    if (scorePercent >= 80) {
      scoreColor = Colors.green;
    } else if (scorePercent >= 60) {
      scoreColor = Colors.orange;
    } else {
      scoreColor = Colors.red;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: scoreColor.withAlpha(30),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              '${scorePercent.toStringAsFixed(0)}%',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: scoreColor,
              ),
            ),
          ),
        ),
        title: Text(
          studentName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$correctCount/$totalCount ${'correct_answers'.tr}'),
            if (submittedAt != null)
              Text(
                _formatTime(submittedAt.toDate()),
                style: TextStyle(color: Colors.grey[500], fontSize: 12),
              ),
          ],
        ),
        children: [
          // Show detailed answers
          Padding(
            padding: const EdgeInsets.all(16),
            child: _buildAnswersList(data),
          ),
        ],
      ),
    ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.1);
  }

  Widget _buildAnswersList(Map<String, dynamic> data) {
    final answers = data['answers'] as List? ?? [];

    return Column(
      children: answers.asMap().entries.map((entry) {
        final idx = entry.key;
        final answer = entry.value as Map<String, dynamic>;
        final isCorrect = answer['isCorrect'] ?? false;

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isCorrect
                ? Colors.green.withAlpha(20)
                : Colors.red.withAlpha(20),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isCorrect ? Colors.green : Colors.red,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isCorrect ? Icons.check_circle : Icons.cancel,
                color: isCorrect ? Colors.green : Colors.red,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${'question_label'.tr} ${idx + 1}: ${answer['question']}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${'answer_label'.tr}: ${answer['userAnswer'].isEmpty ? "empty".tr : answer['userAnswer']}',
                      style: TextStyle(
                        color: isCorrect ? Colors.green : Colors.red,
                      ),
                    ),
                    if (!isCorrect)
                      Text(
                        '${'correct_answer_label'.tr}: ${answer['correctAnswer']}',
                        style: const TextStyle(color: Colors.green),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  String _formatTime(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
