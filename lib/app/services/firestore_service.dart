import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'auth_service.dart';
import 'storage_service.dart';

/// Service for Firestore operations
class FirestoreService extends GetxService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = Get.find<AuthService>();

  // Collections
  CollectionReference get _classroomsCollection =>
      _firestore.collection('classrooms');
  CollectionReference get _decksCollection => _firestore.collection('decks');
  CollectionReference get _examsCollection => _firestore.collection('exams');
  CollectionReference get _submissionsCollection =>
      _firestore.collection('submissions');

  // =================== CLASSROOM CRUD ===================

  /// Generate random 6-character invite code
  String _generateInviteCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random();
    return List.generate(6, (_) => chars[random.nextInt(chars.length)]).join();
  }

  /// Create a new classroom (Teacher only)
  Future<String?> createClassroom({
    required String name,
    String description = '',
  }) async {
    try {
      final inviteCode = _generateInviteCode();
      final doc = await _classroomsCollection.add({
        'name': name,
        'description': description,
        'inviteCode': inviteCode,
        'teacherId': _authService.uid,
        'teacherName': _authService.fullName,
        'studentIds': <String>[],
        'createdAt': FieldValue.serverTimestamp(),
      });
      return doc.id;
    } catch (e) {
      Get.snackbar('Lỗi', 'Không thể tạo lớp học: $e',
          snackPosition: SnackPosition.TOP);
      return null;
    }
  }

  /// Get classrooms created by current teacher
  Stream<QuerySnapshot> getTeacherClassrooms() {
    return _classroomsCollection
        .where('teacherId', isEqualTo: _authService.uid)
        .snapshots();
  }

  /// Get classrooms student has joined
  Stream<QuerySnapshot> getStudentClassrooms() {
    return _classroomsCollection
        .where('studentIds', arrayContains: _authService.uid)
        .snapshots();
  }

  /// Join classroom by invite code (Student)
  Future<bool> joinClassroom(String inviteCode) async {
    try {
      final query = await _classroomsCollection
          .where('inviteCode', isEqualTo: inviteCode.toUpperCase())
          .get();

      if (query.docs.isEmpty) {
        Get.snackbar('Lỗi', 'Không tìm thấy lớp học với mã này',
            snackPosition: SnackPosition.TOP);
        return false;
      }

      final classDoc = query.docs.first;
      final data = classDoc.data() as Map<String, dynamic>;
      final studentIds = List<String>.from(data['studentIds'] ?? []);

      if (studentIds.contains(_authService.uid)) {
        Get.snackbar('Thông báo', 'Bạn đã tham gia lớp này rồi',
            snackPosition: SnackPosition.TOP);
        return false;
      }

      studentIds.add(_authService.uid!);
      await classDoc.reference.update({'studentIds': studentIds});

      Get.snackbar('Thành công', 'Đã tham gia lớp "${data['name']}"',
          snackPosition: SnackPosition.TOP);
      return true;
    } catch (e) {
      Get.snackbar('Lỗi', 'Không thể tham gia lớp: $e',
          snackPosition: SnackPosition.TOP);
      return false;
    }
  }

  /// Get students in a classroom
  Future<List<Map<String, dynamic>>> getClassroomStudents(
      String classroomId) async {
    final doc = await _classroomsCollection.doc(classroomId).get();
    if (!doc.exists) return [];

    final data = doc.data() as Map<String, dynamic>;
    final studentIds = List<String>.from(data['studentIds'] ?? []);

    final students = <Map<String, dynamic>>[];
    for (final uid in studentIds) {
      final userDoc = await _firestore.collection('users').doc(uid).get();
      if (userDoc.exists) {
        students.add({
          'uid': uid,
          ...userDoc.data()!,
        });
      } else {
        // Fallback if user document doesn't exist
        students.add({
          'uid': uid,
          'fullName': 'Học sinh (ID: ${uid.substring(0, 6)}...)',
          'email': 'Không có thông tin',
        });
      }
    }
    return students;
  }

  /// Delete classroom (Teacher only)
  Future<void> deleteClassroom(String classroomId) async {
    await _classroomsCollection.doc(classroomId).delete();
  }

  /// Update classroom info (Teacher only)
  Future<void> updateClassroom(String classroomId,
      {String? name, String? description}) async {
    final data = <String, dynamic>{};
    if (name != null) data['name'] = name;
    if (description != null) data['description'] = description;
    await _classroomsCollection.doc(classroomId).update(data);
  }

  /// Leave classroom (Student)
  Future<void> leaveClassroom(String classroomId) async {
    final doc = await _classroomsCollection.doc(classroomId).get();
    final data = doc.data() as Map<String, dynamic>;
    final studentIds = List<String>.from(data['studentIds'] ?? []);
    studentIds.remove(_authService.uid);
    await _classroomsCollection
        .doc(classroomId)
        .update({'studentIds': studentIds});
  }

  /// Remove student from classroom (Teacher only)
  Future<void> removeStudent(String classroomId, String studentId) async {
    final doc = await _classroomsCollection.doc(classroomId).get();
    final data = doc.data() as Map<String, dynamic>;
    final studentIds = List<String>.from(data['studentIds'] ?? []);
    studentIds.remove(studentId);
    await _classroomsCollection
        .doc(classroomId)
        .update({'studentIds': studentIds});
  }

  // =================== CLASSROOM DECKS ===================

  /// Add deck to classroom
  Future<void> addDeckToClassroom(String classroomId, String deckId) async {
    await _classroomsCollection.doc(classroomId).update({
      'deckIds': FieldValue.arrayUnion([deckId]),
    });
  }

  /// Remove deck from classroom
  Future<void> removeDeckFromClassroom(
      String classroomId, String deckId) async {
    await _classroomsCollection.doc(classroomId).update({
      'deckIds': FieldValue.arrayRemove([deckId]),
    });
  }

  /// Get decks in a classroom
  Future<List<Map<String, dynamic>>> getClassroomDecks(
      String classroomId) async {
    final classDoc = await _classroomsCollection.doc(classroomId).get();
    final data = classDoc.data() as Map<String, dynamic>?;
    final deckIds = List<String>.from(data?['deckIds'] ?? []);

    final decks = <Map<String, dynamic>>[];
    for (final deckId in deckIds) {
      final deckDoc = await _decksCollection.doc(deckId).get();
      if (deckDoc.exists) {
        decks.add({'id': deckId, ...deckDoc.data() as Map<String, dynamic>});
      }
    }
    return decks;
  }

  // =================== CLASSROOM EXAMS ===================

  /// Assign exam to classroom with deadline
  Future<void> assignExamToClassroom(
      String classroomId, String examId, DateTime? deadline) async {
    await _classroomsCollection.doc(classroomId).update({
      'examAssignments': FieldValue.arrayUnion([
        {
          'examId': examId,
          'deadline': deadline?.toIso8601String(),
          'assignedAt': DateTime.now().toIso8601String(),
        }
      ]),
    });
  }

  /// Get exams assigned to classroom
  Future<List<Map<String, dynamic>>> getClassroomExams(
      String classroomId) async {
    final classDoc = await _classroomsCollection.doc(classroomId).get();
    final data = classDoc.data() as Map<String, dynamic>?;
    final assignments =
        List<Map<String, dynamic>>.from(data?['examAssignments'] ?? []);

    final exams = <Map<String, dynamic>>[];
    for (final assignment in assignments) {
      final examDoc = await _examsCollection.doc(assignment['examId']).get();
      if (examDoc.exists) {
        exams.add({
          'id': assignment['examId'],
          'deadline': assignment['deadline'],
          ...examDoc.data() as Map<String, dynamic>,
        });
      }
    }
    return exams;
  }

  /// Remove exam assignment from classroom
  Future<void> removeExamFromClassroom(
      String classroomId, String examId) async {
    final classDoc = await _classroomsCollection.doc(classroomId).get();
    final data = classDoc.data() as Map<String, dynamic>?;
    final assignments =
        List<Map<String, dynamic>>.from(data?['examAssignments'] ?? []);

    // Remove the assignment with matching examId
    assignments.removeWhere((a) => a['examId'] == examId);

    await _classroomsCollection.doc(classroomId).update({
      'examAssignments': assignments,
    });
  }

  // =================== CLASSROOM ANNOUNCEMENTS ===================

  /// Post announcement to classroom
  Future<void> postAnnouncement(
    String classroomId,
    String title,
    String content, {
    List<String>? imageUrls,
    List<Map<String, dynamic>>? attachments,
  }) async {
    final data = <String, dynamic>{
      'title': title,
      'content': content,
      'createdBy': _authService.uid,
      'createdByName': _authService.fullName,
      'createdByAvatar': _authService.avatarBase64,
      'createdAt': FieldValue.serverTimestamp(),
    };

    if (imageUrls != null && imageUrls.isNotEmpty) {
      data['imageUrls'] = imageUrls;
    }

    if (attachments != null && attachments.isNotEmpty) {
      data['attachments'] = attachments;
    }

    await _classroomsCollection
        .doc(classroomId)
        .collection('announcements')
        .add(data);
  }

  /// Get announcements stream
  Stream<QuerySnapshot> getAnnouncements(String classroomId) {
    return _classroomsCollection
        .doc(classroomId)
        .collection('announcements')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Delete announcement
  Future<void> deleteAnnouncement(
      String classroomId, String announcementId) async {
    // Get announcement data to retrieve file URLs
    final doc = await _classroomsCollection
        .doc(classroomId)
        .collection('announcements')
        .doc(announcementId)
        .get();

    if (doc.exists) {
      final data = doc.data();
      final allUrls = <String>[];

      // Collect image URLs
      if (data?['imageUrls'] != null) {
        allUrls.addAll(List<String>.from(data!['imageUrls']));
      }

      // Collect attachment URLs
      if (data?['attachments'] != null) {
        final attachments =
            List<Map<String, dynamic>>.from(data!['attachments']);
        for (final attachment in attachments) {
          if (attachment['url'] != null) {
            allUrls.add(attachment['url'] as String);
          }
        }
      }

      // Delete files from Storage
      if (allUrls.isNotEmpty) {
        try {
          final storageService = Get.find<StorageService>();
          await storageService.deleteFiles(allUrls);
        } catch (e) {
          // Continue even if file deletion fails
        }
      }
    }

    // Delete the announcement document
    await _classroomsCollection
        .doc(classroomId)
        .collection('announcements')
        .doc(announcementId)
        .delete();
  }

  /// Post comment to announcement
  Future<void> postCommentToAnnouncement(
      String classroomId, String announcementId, String text) async {
    await _classroomsCollection
        .doc(classroomId)
        .collection('announcements')
        .doc(announcementId)
        .collection('comments')
        .add({
      'text': text,
      'senderId': _authService.uid,
      'senderName': _authService.fullName,
      'senderAvatar': _authService.avatarBase64,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Get announcement comments stream
  Stream<QuerySnapshot> getAnnouncementComments(
      String classroomId, String announcementId) {
    return _classroomsCollection
        .doc(classroomId)
        .collection('announcements')
        .doc(announcementId)
        .collection('comments')
        .orderBy('createdAt', descending: false)
        .snapshots();
  }

  // =================== CLASSROOM CHAT ===================

  /// Send message to classroom chat
  Future<void> sendMessage(String classroomId, String text) async {
    await _classroomsCollection.doc(classroomId).collection('messages').add({
      'text': text,
      'senderId': _authService.uid,
      'senderName': _authService.fullName,
      'senderAvatar': _authService.avatarBase64,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Get messages stream
  Stream<QuerySnapshot> getMessages(String classroomId) {
    return _classroomsCollection
        .doc(classroomId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .snapshots();
  }

  // =================== CLASSROOM SCOREBOARD ===================

  /// Get scoreboard for classroom (all students with their exam scores)
  Future<List<Map<String, dynamic>>> getClassroomScoreboard(
      String classroomId) async {
    final classDoc = await _classroomsCollection.doc(classroomId).get();
    final data = classDoc.data() as Map<String, dynamic>?;
    final studentIds = List<String>.from(data?['studentIds'] ?? []);
    final assignments =
        List<Map<String, dynamic>>.from(data?['examAssignments'] ?? []);

    final scoreboard = <Map<String, dynamic>>[];

    for (final studentId in studentIds) {
      // Get student info
      final userDoc = await _firestore.collection('users').doc(studentId).get();
      final userData = userDoc.data() ?? {};

      // Get scores for each exam
      final examScores = <Map<String, dynamic>>[];
      double totalScore = 0;
      int examCount = 0;

      for (final assignment in assignments) {
        final examId = assignment['examId'];
        // Check if student submitted this exam
        final submissions = await _submissionsCollection
            .where('examId', isEqualTo: examId)
            .where('studentId', isEqualTo: studentId)
            .get();

        if (submissions.docs.isNotEmpty) {
          final submission =
              submissions.docs.first.data() as Map<String, dynamic>;
          final score = (submission['score'] ?? 0).toDouble();
          totalScore += score;
          examCount++;
          examScores.add({
            'examId': examId,
            'score': score,
            'submittedAt': submission['submittedAt'],
          });
        } else {
          examScores.add({
            'examId': examId,
            'score': null,
            'submittedAt': null,
          });
        }
      }

      scoreboard.add({
        'studentId': studentId,
        'fullName': userData['fullName'] ?? 'Học sinh',
        'avatarBase64': userData['avatarBase64'],
        'examScores': examScores,
        'totalScore': totalScore,
        'averageScore': examCount > 0 ? totalScore / examCount : 0,
      });
    }

    // Sort by total score descending
    scoreboard.sort((a, b) =>
        (b['totalScore'] as double).compareTo(a['totalScore'] as double));

    return scoreboard;
  }

  /// Create a new deck
  Future<String?> createDeck({
    required String name,
    String description = '',
  }) async {
    try {
      final doc = await _decksCollection.add({
        'name': name,
        'description': description,
        'createdBy': _authService.uid,
        'createdByName': _authService.fullName,
        'createdAt': FieldValue.serverTimestamp(),
        'cardCount': 0,
      });
      return doc.id;
    } catch (e) {
      Get.snackbar('Lỗi', 'Không thể tạo bài học: $e',
          snackPosition: SnackPosition.TOP);
      return null;
    }
  }

  /// Get all decks (shared for all users)
  Stream<QuerySnapshot> getAllDecks() {
    return _decksCollection.orderBy('createdAt', descending: true).snapshots();
  }

  /// Get deck by ID
  Future<DocumentSnapshot?> getDeck(String deckId) async {
    return await _decksCollection.doc(deckId).get();
  }

  /// Update deck
  Future<void> updateDeck(String deckId,
      {String? name, String? description}) async {
    final data = <String, dynamic>{};
    if (name != null) data['name'] = name;
    if (description != null) data['description'] = description;
    await _decksCollection.doc(deckId).update(data);
  }

  /// Update deck name only
  Future<void> updateDeckName(String deckId, String name) async {
    await _decksCollection.doc(deckId).update({'name': name});
  }

  /// Delete deck and its flashcards
  Future<void> deleteDeck(String deckId) async {
    // Delete all flashcards in this deck
    final cards =
        await _decksCollection.doc(deckId).collection('flashcards').get();
    for (var doc in cards.docs) {
      await doc.reference.delete();
    }
    // Delete the deck
    await _decksCollection.doc(deckId).delete();
  }

  // =================== FLASHCARD CRUD ===================

  /// Add flashcard to deck
  Future<String?> addFlashcard({
    required String deckId,
    required String frontText,
    required String backText,
    String? imageBase64,
    List<String>? options,
  }) async {
    try {
      final data = <String, dynamic>{
        'frontText': frontText,
        'backText': backText,
        'createdAt': FieldValue.serverTimestamp(),
      };
      if (imageBase64 != null) data['imageBase64'] = imageBase64;
      if (options != null) data['options'] = options;

      final doc =
          await _decksCollection.doc(deckId).collection('flashcards').add(data);
      // Update card count
      await _decksCollection.doc(deckId).update({
        'cardCount': FieldValue.increment(1),
      });
      return doc.id;
    } catch (e) {
      Get.snackbar('Lỗi', 'Không thể thêm thẻ: $e',
          snackPosition: SnackPosition.TOP);
      return null;
    }
  }

  /// Get all flashcards in a deck
  Stream<QuerySnapshot> getFlashcards(String deckId) {
    return _decksCollection
        .doc(deckId)
        .collection('flashcards')
        .orderBy('createdAt')
        .snapshots();
  }

  /// Get flashcards as list (for exams)
  Future<List<Map<String, dynamic>>> getFlashcardsList(String deckId) async {
    final snapshot =
        await _decksCollection.doc(deckId).collection('flashcards').get();
    return snapshot.docs
        .map((doc) => {
              'id': doc.id,
              ...doc.data(),
            })
        .toList();
  }

  /// Update flashcard
  Future<void> updateFlashcard({
    required String deckId,
    required String cardId,
    String? frontText,
    String? backText,
    String? imageBase64,
    List<String>? options,
  }) async {
    final data = <String, dynamic>{};
    if (frontText != null) data['frontText'] = frontText;
    if (backText != null) data['backText'] = backText;
    if (imageBase64 != null) data['imageBase64'] = imageBase64;
    if (options != null) data['options'] = options;
    await _decksCollection
        .doc(deckId)
        .collection('flashcards')
        .doc(cardId)
        .update(data);
  }

  /// Delete flashcard
  Future<void> deleteFlashcard(String deckId, String cardId) async {
    await _decksCollection
        .doc(deckId)
        .collection('flashcards')
        .doc(cardId)
        .delete();
    // Update card count
    await _decksCollection.doc(deckId).update({
      'cardCount': FieldValue.increment(-1),
    });
  }

  // =================== EXAM CRUD (Teacher) ===================

  /// Create a new exam from a deck
  Future<String?> createExam({
    required String title,
    required String description,
    required String deckId,
    required List<Map<String, dynamic>> questions,
    int timeLimitMinutes = 0,
    bool shuffleQuestions = true,
    bool shuffleOptions = true,
  }) async {
    try {
      final doc = await _examsCollection.add({
        'title': title,
        'description': description,
        'deckId': deckId,
        'questions': questions, // [{front, back, options}]
        'isVisible': false,
        'timeLimitMinutes': timeLimitMinutes, // 0 = no limit
        'shuffleQuestions': shuffleQuestions,
        'shuffleOptions': shuffleOptions,
        'createdBy': _authService.uid,
        'createdByName': _authService.fullName,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return doc.id;
    } catch (e) {
      Get.snackbar('Lỗi', 'Không thể tạo bài kiểm tra: $e');
      return null;
    }
  }

  /// Get all exams created by current teacher
  Stream<QuerySnapshot> getTeacherExams() {
    return _examsCollection
        .where('createdBy', isEqualTo: _authService.uid)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Get all visible exams (for students)
  Stream<QuerySnapshot> getVisibleExams() {
    return _examsCollection
        .where('isVisible', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Toggle exam visibility
  Future<void> toggleExamVisibility(String examId, bool isVisible) async {
    await _examsCollection.doc(examId).update({'isVisible': isVisible});
  }

  /// Delete exam
  Future<void> deleteExam(String examId) async {
    await _examsCollection.doc(examId).delete();
    // Also delete all submissions for this exam
    final submissions =
        await _submissionsCollection.where('examId', isEqualTo: examId).get();
    for (var doc in submissions.docs) {
      await doc.reference.delete();
    }
  }

  /// Get exam by ID
  Future<DocumentSnapshot?> getExam(String examId) async {
    return await _examsCollection.doc(examId).get();
  }

  // =================== SUBMISSIONS ===================

  /// Submit exam answers (Student)
  Future<bool> submitExam({
    required String examId,
    required List<Map<String, dynamic>> answers,
    required int correctCount,
    required int totalCount,
  }) async {
    try {
      // Check if already submitted
      final existing = await _submissionsCollection
          .where('examId', isEqualTo: examId)
          .where('studentId', isEqualTo: _authService.uid)
          .get();

      if (existing.docs.isNotEmpty) {
        Get.snackbar('Thông báo', 'Bạn đã nộp bài này rồi');
        return false;
      }

      await _submissionsCollection.add({
        'examId': examId,
        'studentId': _authService.uid,
        'studentName': _authService.fullName,
        'answers': answers,
        'correctCount': correctCount,
        'totalCount': totalCount,
        'scorePercent': (correctCount / totalCount) * 100,
        'submittedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      Get.snackbar('Lỗi', 'Không thể nộp bài: $e');
      return false;
    }
  }

  /// Get submissions for an exam (Teacher view)
  Stream<QuerySnapshot> getExamSubmissions(String examId) {
    // Note: orderBy removed to avoid needing composite index
    // Sorting should be done client-side if needed
    return _submissionsCollection
        .where('examId', isEqualTo: examId)
        .snapshots();
  }

  /// Check if student has submitted exam
  Future<bool> hasSubmitted(String examId) async {
    final existing = await _submissionsCollection
        .where('examId', isEqualTo: examId)
        .where('studentId', isEqualTo: _authService.uid)
        .get();
    return existing.docs.isNotEmpty;
  }

  /// Get student's submission for an exam
  Future<DocumentSnapshot?> getStudentSubmission(String examId) async {
    final result = await _submissionsCollection
        .where('examId', isEqualTo: examId)
        .where('studentId', isEqualTo: _authService.uid)
        .get();
    return result.docs.isNotEmpty ? result.docs.first : null;
  }
}
