import 'package:drift/drift.dart';
import '../database/database.dart';
import '../models/flashcard_model.dart';

/// Repository for Flashcard operations
class FlashcardRepository {
  final AppDatabase _db;

  FlashcardRepository(this._db);

  /// Watch flashcards by deck
  Stream<List<FlashcardModel>> watchFlashcardsByDeck(int deckId) {
    return _db.watchFlashcardsByDeck(deckId).map(
          (cards) => cards.map(_mapToModel).toList(),
        );
  }

  /// Get flashcards by deck
  Future<List<FlashcardModel>> getFlashcardsByDeck(int deckId) async {
    final cards = await _db.getFlashcardsByDeck(deckId);
    return cards.map(_mapToModel).toList();
  }

  /// Get flashcard by id
  Future<FlashcardModel?> getFlashcardById(int id) async {
    final card = await _db.getFlashcardById(id);
    return card != null ? _mapToModel(card) : null;
  }

  /// Create a new flashcard
  Future<int> createFlashcard({
    required int deckId,
    required String frontText,
    required String backText,
    int difficulty = 0,
  }) {
    return _db.insertFlashcard(FlashcardsCompanion(
      deckId: Value(deckId),
      frontText: Value(frontText),
      backText: Value(backText),
      difficulty: Value(difficulty),
    ));
  }

  /// Update a flashcard
  Future<bool> updateFlashcard(FlashcardModel card) {
    return _db.updateFlashcard(Flashcard(
      id: card.id,
      deckId: card.deckId,
      frontText: card.frontText,
      backText: card.backText,
      difficulty: card.difficulty,
      lastReviewed: card.lastReviewed,
      nextReview: card.nextReview,
    ));
  }

  /// Update flashcard after review (spaced repetition)
  Future<bool> updateAfterReview(FlashcardModel card, CardDifficulty rating) {
    final now = DateTime.now();
    final nextReview = card.calculateNextReview(rating);

    return _db.updateFlashcard(Flashcard(
      id: card.id,
      deckId: card.deckId,
      frontText: card.frontText,
      backText: card.backText,
      difficulty: rating.value,
      lastReviewed: now,
      nextReview: nextReview,
    ));
  }

  /// Delete a flashcard
  Future<int> deleteFlashcard(int id) {
    return _db.deleteFlashcard(id);
  }

  /// Search flashcards by text
  Future<List<FlashcardModel>> searchFlashcards(
      int deckId, String query) async {
    final cards = await _db.searchFlashcards(deckId, query);
    return cards.map(_mapToModel).toList();
  }

  /// Filter flashcards by difficulty
  Future<List<FlashcardModel>> filterByDifficulty(
      int deckId, int difficulty) async {
    final cards = await _db.filterByDifficulty(deckId, difficulty);
    return cards.map(_mapToModel).toList();
  }

  /// Get cards due for review
  Future<List<FlashcardModel>> getCardsDueForReview(int deckId) async {
    final cards = await _db.getCardsDueForReview(deckId);
    return cards.map(_mapToModel).toList();
  }

  /// Bulk import flashcards
  Future<int> bulkImport(int deckId, List<Map<String, String>> cards) async {
    int count = 0;
    for (final card in cards) {
      await createFlashcard(
        deckId: deckId,
        frontText: card['front'] ?? '',
        backText: card['back'] ?? '',
      );
      count++;
    }
    return count;
  }

  /// Map database Flashcard to FlashcardModel
  FlashcardModel _mapToModel(Flashcard card) {
    return FlashcardModel(
      id: card.id,
      deckId: card.deckId,
      frontText: card.frontText,
      backText: card.backText,
      difficulty: card.difficulty,
      lastReviewed: card.lastReviewed,
      nextReview: card.nextReview,
    );
  }
}
