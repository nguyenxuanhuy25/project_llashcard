import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/services/database_service.dart';
import '../../data/models/deck_model.dart';
import '../../data/models/flashcard_model.dart';
import '../../data/repositories/deck_repository.dart';
import '../../data/repositories/flashcard_repository.dart';

/// Controller for Quiz mode - multiple choice questions
class QuizController extends GetxController {
  DeckRepository get _deckRepo => Get.find<DatabaseService>().deckRepository;
  FlashcardRepository get _flashcardRepo =>
      Get.find<DatabaseService>().flashcardRepository;

  late final int deckId;
  final Rx<DeckModel?> deck = Rx<DeckModel?>(null);
  final RxList<FlashcardModel> cards = <FlashcardModel>[].obs;
  final RxInt currentIndex = 0.obs;
  final RxBool isLoading = true.obs;
  final RxInt score = 0.obs;
  final RxInt totalAnswered = 0.obs;
  final Rx<int?> selectedAnswer = Rx<int?>(null);
  final RxBool showResult = false.obs;
  final RxList<String> currentOptions = <String>[].obs;
  final Random _random = Random();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    deckId = args?['deckId'] ?? 0;
    _loadData();
  }

  Future<void> _loadData() async {
    deck.value = await _deckRepo.getDeckById(deckId);
    final allCards = await _flashcardRepo.getFlashcardsByDeck(deckId);
    // Shuffle cards for quiz
    allCards.shuffle(_random);
    cards.assignAll(allCards);
    if (cards.isNotEmpty) {
      _generateOptions();
    }
    isLoading.value = false;
  }

  /// Current question card
  FlashcardModel? get currentCard {
    if (cards.isEmpty || currentIndex.value >= cards.length) return null;
    return cards[currentIndex.value];
  }

  /// Generate 4 answer options (1 correct + 3 wrong)
  void _generateOptions() {
    final card = currentCard;
    if (card == null) return;

    final options = <String>[card.backText];

    // Get wrong answers from other cards
    final otherCards = cards.where((c) => c.id != card.id).toList();
    otherCards.shuffle(_random);

    for (var i = 0; i < 3 && i < otherCards.length; i++) {
      options.add(otherCards[i].backText);
    }

    // If not enough cards, add placeholder wrong answers
    while (options.length < 4) {
      options.add('Đáp án ${options.length + 1}');
    }

    options.shuffle(_random);
    currentOptions.assignAll(options);
  }

  /// Check if answer is correct
  void selectAnswer(int index) {
    if (showResult.value) return;

    selectedAnswer.value = index;
    showResult.value = true;
    totalAnswered.value++;

    final card = currentCard;
    if (card != null && currentOptions[index] == card.backText) {
      score.value++;
    }
  }

  /// Check if selected answer is correct
  bool get isCorrect {
    if (selectedAnswer.value == null || currentCard == null) return false;
    return currentOptions[selectedAnswer.value!] == currentCard!.backText;
  }

  /// Get correct answer index
  int get correctAnswerIndex {
    if (currentCard == null) return 0;
    return currentOptions.indexOf(currentCard!.backText);
  }

  /// Move to next question
  void nextQuestion() {
    if (currentIndex.value < cards.length - 1) {
      currentIndex.value++;
      selectedAnswer.value = null;
      showResult.value = false;
      _generateOptions();
    } else {
      _showCompletionDialog();
    }
  }

  /// Progress percentage
  double get progress {
    if (cards.isEmpty) return 0;
    return (currentIndex.value + 1) / cards.length;
  }

  /// Score percentage
  double get scorePercentage {
    if (totalAnswered.value == 0) return 0;
    return score.value / totalAnswered.value * 100;
  }

  /// Restart quiz
  void restart() {
    cards.shuffle(_random);
    currentIndex.value = 0;
    score.value = 0;
    totalAnswered.value = 0;
    selectedAnswer.value = null;
    showResult.value = false;
    _generateOptions();
  }

  void _showCompletionDialog() {
    Get.dialog(
      AlertDialog(
        title: Row(
          children: [
            Icon(
              scorePercentage >= 70
                  ? Icons.celebration
                  : Icons.sentiment_neutral,
              color: scorePercentage >= 70 ? Colors.amber : Colors.orange,
              size: 32,
            ),
            const SizedBox(width: 12),
            Text('quiz_results'.tr),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${'score'.tr}: ${score.value}/${cards.length}'),
            const SizedBox(height: 8),
            Text(
                '${'correct_ratio'.tr}: ${scorePercentage.toStringAsFixed(0)}%'),
            const SizedBox(height: 16),
            Text(
              scorePercentage >= 80
                  ? 'Xuất sắc! 🎉'
                  : scorePercentage >= 60
                      ? 'Tốt lắm! 👍'
                      : 'Cần cố gắng thêm! 💪',
              style: const TextStyle(fontSize: 18),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              Get.back();
            },
            child: Text('back_to_deck'.tr),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              restart();
            },
            child: Text('retry'.tr),
          ),
        ],
      ),
    );
  }
}
