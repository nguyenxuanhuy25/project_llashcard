import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/services/database_service.dart';
import '../../data/models/deck_model.dart';
import '../../data/models/flashcard_model.dart';
import '../../data/repositories/deck_repository.dart';
import '../../data/repositories/flashcard_repository.dart';

/// Controller for Study page - handles flashcard studying with spaced repetition
class StudyController extends GetxController {
  DeckRepository get _deckRepo => Get.find<DatabaseService>().deckRepository;
  FlashcardRepository get _flashcardRepo =>
      Get.find<DatabaseService>().flashcardRepository;

  String? deckId; // Can be String (Firestore) or null
  String deckName = 'Study Session';
  final Rx<DeckModel?> deck = Rx<DeckModel?>(null);
  final RxList<FlashcardModel> cards = <FlashcardModel>[].obs;
  final RxInt currentIndex = 0.obs;
  final RxBool isFlipped = false.obs;
  final RxBool isLoading = true.obs;
  final RxBool isAutoPlaying = false.obs;
  final RxBool isShuffled = false.obs;

  Timer? _autoPlayTimer;
  final autoPlayDuration = const Duration(seconds: 3);

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    deckId = args?['deckId']?.toString();
    deckName = args?['deckName'] ?? 'Study Session';

    // Check if cards are passed directly (from Firestore)
    final passedCards = args?['cards'] as List<Map<String, dynamic>>?;
    if (passedCards != null && passedCards.isNotEmpty) {
      _loadFromPassedCards(passedCards);
    } else {
      _loadFromLocalDb();
    }
  }

  @override
  void onClose() {
    _autoPlayTimer?.cancel();
    super.onClose();
  }

  /// Load cards passed directly from navigation arguments (Firestore)
  void _loadFromPassedCards(List<Map<String, dynamic>> passedCards) {
    final flashcards = passedCards
        .map((data) => FlashcardModel(
              id: data['id'].hashCode, // Convert String id to int hash
              deckId: deckId.hashCode,
              frontText: data['frontText'] ?? '',
              backText: data['backText'] ?? '',
              imageBase64: data['imageBase64'],
              options: data['options'] != null
                  ? List<String>.from(data['options'])
                  : null,
            ))
        .toList();

    cards.assignAll(flashcards);
    isLoading.value = false;
  }

  /// Load deck and flashcards from local database
  Future<void> _loadFromLocalDb() async {
    if (deckId == null) {
      isLoading.value = false;
      return;
    }
    final intDeckId = int.tryParse(deckId!) ?? 0;
    deck.value = await _deckRepo.getDeckById(intDeckId);
    final allCards = await _flashcardRepo.getFlashcardsByDeck(intDeckId);
    cards.assignAll(allCards);
    isLoading.value = false;
  }

  /// Get current card
  FlashcardModel? get currentCard {
    if (cards.isEmpty || currentIndex.value >= cards.length) return null;
    return cards[currentIndex.value];
  }

  /// Flip the current card
  void flipCard() {
    isFlipped.toggle();
  }

  /// Go to next card
  void nextCard() {
    if (currentIndex.value < cards.length - 1) {
      currentIndex.value++;
      isFlipped.value = false;
    }
  }

  /// Go to previous card
  void previousCard() {
    if (currentIndex.value > 0) {
      currentIndex.value--;
      isFlipped.value = false;
    }
  }

  /// Rate card difficulty (spaced repetition)
  Future<void> rateCard(CardDifficulty difficulty) async {
    final card = currentCard;
    if (card == null) return;

    await _flashcardRepo.updateAfterReview(card, difficulty);

    // Update local list
    final index = cards.indexWhere((c) => c.id == card.id);
    if (index != -1) {
      final now = DateTime.now();
      cards[index] = card.copyWith(
        difficulty: difficulty.value,
        lastReviewed: now,
        nextReview: card.calculateNextReview(difficulty),
      );
    }

    // Auto-advance to next card
    if (currentIndex.value < cards.length - 1) {
      await Future.delayed(const Duration(milliseconds: 300));
      nextCard();
    } else {
      // Study session complete
      _showCompletionDialog();
    }
  }

  /// Shuffle cards
  void shuffleCards() {
    final shuffled = List<FlashcardModel>.from(cards)..shuffle(Random());
    cards.assignAll(shuffled);
    currentIndex.value = 0;
    isFlipped.value = false;
    isShuffled.value = true;
    Get.snackbar(
      'Shuffled',
      'Cards have been shuffled',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.blue.withOpacity(0.8),
      colorText: Colors.white,
      duration: const Duration(seconds: 1),
    );
  }

  /// Reset to original order
  Future<void> resetOrder() async {
    if (deckId == null) return;
    final intDeckId = int.tryParse(deckId!) ?? 0;
    final allCards = await _flashcardRepo.getFlashcardsByDeck(intDeckId);
    cards.assignAll(allCards);
    currentIndex.value = 0;
    isFlipped.value = false;
    isShuffled.value = false;
  }

  /// Toggle auto-play mode
  void toggleAutoPlay() {
    if (isAutoPlaying.value) {
      _stopAutoPlay();
    } else {
      _startAutoPlay();
    }
  }

  void _startAutoPlay() {
    isAutoPlaying.value = true;
    _autoPlayTimer = Timer.periodic(autoPlayDuration, (timer) {
      if (!isFlipped.value) {
        flipCard();
      } else if (currentIndex.value < cards.length - 1) {
        nextCard();
      } else {
        _stopAutoPlay();
      }
    });
  }

  void _stopAutoPlay() {
    isAutoPlaying.value = false;
    _autoPlayTimer?.cancel();
    _autoPlayTimer = null;
  }

  /// Restart study session
  void restartSession() {
    currentIndex.value = 0;
    isFlipped.value = false;
    _stopAutoPlay();
  }

  /// Go to specific card
  void goToCard(int index) {
    if (index >= 0 && index < cards.length) {
      currentIndex.value = index;
      isFlipped.value = false;
    }
  }

  /// Progress percentage
  double get progress {
    if (cards.isEmpty) return 0;
    return (currentIndex.value + 1) / cards.length;
  }

  /// Show completion dialog
  void _showCompletionDialog() {
    Get.dialog(
      AlertDialog(
        title: Row(
          children: [
            Icon(Icons.celebration, color: Colors.amber[600], size: 32),
            const SizedBox(width: 12),
            const Text('Session Complete!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('You reviewed all ${cards.length} cards.'),
            const SizedBox(height: 16),
            const Text('What would you like to do next?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              Get.back();
            },
            child: const Text('Back to Deck'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              restartSession();
            },
            child: const Text('Study Again'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              shuffleCards();
            },
            child: const Text('Shuffle & Study'),
          ),
        ],
      ),
    );
  }
}
