import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../app/services/auth_service.dart';
import '../../app/services/firestore_service.dart';

/// Controller for Exam Management
class ExamController extends GetxController {
  final FirestoreService _firestoreService = Get.find<FirestoreService>();
  final AuthService _authService = Get.find<AuthService>();

  // Current deck flashcards for creating exam
  final RxList<Map<String, dynamic>> flashcards = <Map<String, dynamic>>[].obs;

  bool get isTeacher => _authService.isTeacher;

  /// Load flashcards from Firestore deck
  Future<void> loadFlashcardsFromDeck(String deckId) async {
    final cards = await _firestoreService.getFlashcardsList(deckId);
    flashcards.assignAll(cards);
  }

  /// Create exam from current flashcards
  Future<String?> createExam({
    required String title,
    required String description,
    required String deckId,
    int timeLimitMinutes = 0,
    bool shuffleQuestions = true,
    bool shuffleOptions = true,
  }) async {
    if (flashcards.isEmpty) {
      Get.snackbar('Lỗi', 'Không có thẻ nào để tạo bài kiểm tra');
      return null;
    }

    // Convert flashcards to questions with multiple choice options
    final questions = flashcards.map((card) {
      final List<String> allOptions;

      if (card['options'] != null && (card['options'] as List).isNotEmpty) {
        // Use custom options if available
        allOptions = List<String>.from(card['options'] as List);
      } else {
        // Generate wrong options from other cards
        final wrongOptions = flashcards
            .where((c) => c['id'] != card['id'])
            .take(3)
            .map((c) => c['backText'] as String)
            .toList();
        allOptions = [card['backText'] as String, ...wrongOptions];
      }

      // Shuffle options ONLY if required
      if (shuffleOptions) {
        allOptions.shuffle();
      }

      return {
        'front': card['frontText'],
        'back': card['backText'],
        'options': allOptions,
        if (card['imageBase64'] != null) 'imageBase64': card['imageBase64'],
      };
    }).toList();

    return await _firestoreService.createExam(
      title: title,
      description: description,
      deckId: deckId,
      questions: questions,
      timeLimitMinutes: timeLimitMinutes,
      shuffleQuestions: shuffleQuestions,
      shuffleOptions: shuffleOptions,
    );
  }

  /// Get teacher's exams stream
  Stream<QuerySnapshot> getTeacherExams() {
    return _firestoreService.getTeacherExams();
  }

  /// Get visible exams stream (for students)
  Stream<QuerySnapshot> getVisibleExams() {
    return _firestoreService.getVisibleExams();
  }

  /// Toggle exam visibility
  Future<void> toggleVisibility(String examId, bool isVisible) async {
    await _firestoreService.toggleExamVisibility(examId, isVisible);
    Get.snackbar(
      'Đã cập nhật',
      isVisible ? 'Bài kiểm tra đã mở cho học sinh' : 'Bài kiểm tra đã ẩn',
      snackPosition: SnackPosition.TOP,
    );
  }

  /// Delete exam
  Future<void> deleteExam(String examId) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text(
            'Bạn có chắc muốn xóa bài kiểm tra này? Tất cả bài làm của học sinh cũng sẽ bị xóa.'),
        actions: [
          TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _firestoreService.deleteExam(examId);
      Get.snackbar('Đã xóa', 'Bài kiểm tra đã được xóa');
    }
  }

  /// Get submissions for an exam
  Stream<QuerySnapshot> getSubmissions(String examId) {
    return _firestoreService.getExamSubmissions(examId);
  }
}
