import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/services/database_service.dart';
import '../../data/models/deck_model.dart';
import '../../data/repositories/deck_repository.dart';
import '../../data/repositories/flashcard_repository.dart';

/// A tile in the match game
class MatchTile {
  final int id;
  final String text;
  final bool isFront; // true = front text, false = back text
  final int cardId;

  MatchTile({
    required this.id,
    required this.text,
    required this.isFront,
    required this.cardId,
  });
}

/// Controller for Match mode - matching pairs game
class MatchController extends GetxController {
  DeckRepository get _deckRepo => Get.find<DatabaseService>().deckRepository;
  FlashcardRepository get _flashcardRepo =>
      Get.find<DatabaseService>().flashcardRepository;

  late final int deckId;
  final Rx<DeckModel?> deck = Rx<DeckModel?>(null);
  final RxList<MatchTile> tiles = <MatchTile>[].obs;
  final RxList<int> selectedTileIds = <int>[].obs;
  final RxList<int> matchedCardIds = <int>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isChecking = false.obs;
  final RxInt moves = 0.obs;
  final Rx<DateTime?> startTime = Rx<DateTime?>(null);
  final RxInt elapsedSeconds = 0.obs;
  Timer? _timer;
  final Random _random = Random();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    deckId = args?['deckId'] ?? 0;
    _loadData();
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  Future<void> _loadData() async {
    deck.value = await _deckRepo.getDeckById(deckId);
    final allCards = await _flashcardRepo.getFlashcardsByDeck(deckId);

    // Take max 6 cards for matching (12 tiles total)
    final cardsForGame = allCards.take(6).toList();

    // Create tiles: one for front, one for back of each card
    final gameTiles = <MatchTile>[];
    int tileId = 0;
    for (final card in cardsForGame) {
      gameTiles.add(MatchTile(
        id: tileId++,
        text: card.frontText,
        isFront: true,
        cardId: card.id,
      ));
      gameTiles.add(MatchTile(
        id: tileId++,
        text: card.backText,
        isFront: false,
        cardId: card.id,
      ));
    }

    // Shuffle tiles
    gameTiles.shuffle(_random);
    tiles.assignAll(gameTiles);

    // Start timer
    startTime.value = DateTime.now();
    _startTimer();

    isLoading.value = false;
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (startTime.value != null) {
        elapsedSeconds.value =
            DateTime.now().difference(startTime.value!).inSeconds;
      }
    });
  }

  /// Format elapsed time as mm:ss
  String get formattedTime {
    final minutes = elapsedSeconds.value ~/ 60;
    final seconds = elapsedSeconds.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// Check if tile is selected
  bool isTileSelected(int tileId) {
    return selectedTileIds.contains(tileId);
  }

  /// Check if tile's card is matched
  bool isTileMatched(int cardId) {
    return matchedCardIds.contains(cardId);
  }

  /// Select a tile
  Future<void> selectTile(int tileId) async {
    if (isChecking.value) return;

    final tile = tiles.firstWhere((t) => t.id == tileId);

    // Don't select already matched tiles
    if (isTileMatched(tile.cardId)) return;

    // Don't select same tile
    if (selectedTileIds.contains(tileId)) return;

    selectedTileIds.add(tileId);

    // If two tiles selected, check for match
    if (selectedTileIds.length == 2) {
      moves.value++;
      isChecking.value = true;

      final tile1 = tiles.firstWhere((t) => t.id == selectedTileIds[0]);
      final tile2 = tiles.firstWhere((t) => t.id == selectedTileIds[1]);

      // Check if same card (one front, one back)
      if (tile1.cardId == tile2.cardId && tile1.isFront != tile2.isFront) {
        // Match!
        matchedCardIds.add(tile1.cardId);

        await Future.delayed(const Duration(milliseconds: 300));
        selectedTileIds.clear();
        isChecking.value = false;

        // Check if game complete
        if (isGameComplete) {
          _timer?.cancel();
          _showCompletionDialog();
        }
      } else {
        // No match - reset after delay
        await Future.delayed(const Duration(milliseconds: 800));
        selectedTileIds.clear();
        isChecking.value = false;
      }
    }
  }

  /// Check if all matches found
  bool get isGameComplete {
    return matchedCardIds.length == tiles.length ~/ 2;
  }

  /// Number of pairs found
  int get pairsFound => matchedCardIds.length;

  /// Total pairs
  int get totalPairs => tiles.length ~/ 2;

  /// Restart game
  void restart() {
    tiles.shuffle(_random);
    selectedTileIds.clear();
    matchedCardIds.clear();
    moves.value = 0;
    elapsedSeconds.value = 0;
    startTime.value = DateTime.now();
    _timer?.cancel();
    _startTimer();
  }

  void _showCompletionDialog() {
    Get.dialog(
      AlertDialog(
        title: Row(
          children: [
            Icon(Icons.celebration, color: Colors.amber[600], size: 32),
            const SizedBox(width: 12),
            Text('completed'.tr),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('⏱️ ${'time'.tr}: $formattedTime'),
            const SizedBox(height: 8),
            Text('🎯 ${'moves'.tr}: ${moves.value}'),
            const SizedBox(height: 16),
            Text(
              moves.value <= totalPairs + 2
                  ? 'Trí nhớ tuyệt vời! 🧠'
                  : moves.value <= totalPairs * 2
                      ? 'Tốt lắm! 👍'
                      : 'Cố gắng thêm nhé! 💪',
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
            child: Text('play_again'.tr),
          ),
        ],
      ),
    );
  }
}
