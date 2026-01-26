import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/routes/app_routes.dart';
import '../../app/services/database_service.dart';
import '../../data/models/deck_model.dart';
import '../../data/models/flashcard_model.dart';

/// Controller for Test mode - typing answers exam
class TestController extends GetxController {
  final Rx<DeckModel?> deck = Rx<DeckModel?>(null);
  final RxList<FlashcardModel> flashcards = <FlashcardModel>[].obs;
  final RxList<FlashcardModel> testCards = <FlashcardModel>[].obs;
  final RxBool isLoading = true.obs;

  // Test state
  final RxInt currentIndex = 0.obs;
  final RxBool showAnswer = false.obs;
  final RxBool isTestComplete = false.obs;
  final RxList<bool> results = <bool>[].obs;
  final RxList<String> userAnswers = <String>[].obs;

  // Timer
  final RxInt seconds = 0.obs;
  bool _timerActive = false;

  // Text controller for answer input
  final TextEditingController answerController = TextEditingController();

  // Current card
  FlashcardModel? get currentCard =>
      testCards.isNotEmpty && currentIndex.value < testCards.length
          ? testCards[currentIndex.value]
          : null;

  // Progress
  double get progress =>
      testCards.isEmpty ? 0 : (currentIndex.value + 1) / testCards.length;

  // Score
  int get correctCount => results.where((r) => r).length;
  int get incorrectCount => results.where((r) => !r).length;
  double get scorePercent =>
      results.isEmpty ? 0 : (correctCount / results.length) * 100;

  // Formatted time
  String get formattedTime {
    final mins = seconds.value ~/ 60;
    final secs = seconds.value % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  void onInit() {
    super.onInit();
    _loadData();
  }

  @override
  void onClose() {
    _timerActive = false;
    answerController.dispose();
    super.onClose();
  }

  Future<void> _loadData() async {
    try {
      final deckId = Get.arguments['deckId'] as int;
      final db = Get.find<DatabaseService>();

      // Load deck info
      final deckData = await db.deckRepository.getDeckById(deckId);
      deck.value = deckData;

      // Load flashcards
      final cards = await db.flashcardRepository.getFlashcardsByDeck(deckId);
      flashcards.assignAll(cards);

      // Shuffle for test
      testCards.assignAll(List.from(cards)..shuffle());

      // Initialize results
      results.assignAll(List.filled(testCards.length, false));
      userAnswers.assignAll(List.filled(testCards.length, ''));

      isLoading.value = false;

      // Start timer
      _startTimer();
    } catch (e) {
      Get.snackbar(
        'Lỗi',
        'Không thể tải dữ liệu: $e',
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  void _startTimer() {
    _timerActive = true;
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (_timerActive && !isTestComplete.value) {
        seconds.value++;
        return true;
      }
      return false;
    });
  }

  /// Check the current answer
  void checkAnswer() {
    if (currentCard == null) return;

    final userAnswer = answerController.text.trim().toLowerCase();
    final correctAnswer = currentCard!.backText.trim().toLowerCase();

    // Check if answer is correct (case-insensitive)
    final isCorrect = userAnswer == correctAnswer ||
        correctAnswer.contains(userAnswer) && userAnswer.length > 2;

    results[currentIndex.value] = isCorrect;
    userAnswers[currentIndex.value] = answerController.text.trim();
    showAnswer.value = true;
  }

  /// Skip current card (mark as incorrect)
  void skipCard() {
    if (currentCard == null) return;

    results[currentIndex.value] = false;
    userAnswers[currentIndex.value] = '';
    showAnswer.value = true;
  }

  /// Move to next card
  void nextCard() {
    if (currentIndex.value < testCards.length - 1) {
      currentIndex.value++;
      showAnswer.value = false;
      answerController.clear();
    } else {
      // Test complete
      _timerActive = false;
      isTestComplete.value = true;
      _saveResult();
    }
  }

  /// Save test result to database
  Future<void> _saveResult() async {
    if (deck.value == null) return;

    try {
      final db = Get.find<DatabaseService>();
      await db.testResultRepository.save(
        deckId: deck.value!.id,
        correctCount: correctCount,
        totalCount: testCards.length,
        scorePercent: scorePercent,
        timeSeconds: seconds.value,
      );
    } catch (e) {
      // Silently fail - don't interrupt the result display
      debugPrint('Failed to save test result: $e');
    }
  }

  /// Restart test
  void restart() {
    currentIndex.value = 0;
    showAnswer.value = false;
    isTestComplete.value = false;
    seconds.value = 0;
    answerController.clear();

    // Reshuffle cards
    testCards.assignAll(List.from(flashcards)..shuffle());
    results.assignAll(List.filled(testCards.length, false));
    userAnswers.assignAll(List.filled(testCards.length, ''));

    _startTimer();
  }

  /// Get wrong answers for review
  List<FlashcardModel> get wrongAnswers {
    final wrong = <FlashcardModel>[];
    for (int i = 0; i < testCards.length; i++) {
      if (!results[i]) {
        wrong.add(testCards[i]);
      }
    }
    return wrong;
  }

  /// Go back to deck
  void goBack() {
    Get.back();
  }

  /// Study wrong answers
  void studyWrongAnswers() {
    if (wrongAnswers.isEmpty) return;

    Get.toNamed(
      Routes.STUDY,
      arguments: {
        'deckId': deck.value!.id,
        'cards': wrongAnswers,
      },
    );
  }
}
