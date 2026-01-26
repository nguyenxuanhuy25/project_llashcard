import 'package:drift/drift.dart';
import '../database/database.dart';
import '../models/deck_model.dart';

/// Repository for Deck operations
class DeckRepository {
  final AppDatabase _db;

  DeckRepository(this._db);

  /// Watch all decks with card count
  Stream<List<DeckModel>> watchAllDecks() {
    return _db.watchAllDecks().asyncMap((decks) async {
      final result = <DeckModel>[];
      for (final deck in decks) {
        final count = await _db.getFlashcardCountByDeck(deck.id);
        result.add(_mapToModel(deck, count));
      }
      return result;
    });
  }

  /// Watch decks by folder
  Stream<List<DeckModel>> watchDecksByFolder(int? folderId) {
    return _db.watchDecksByFolder(folderId).asyncMap((decks) async {
      final result = <DeckModel>[];
      for (final deck in decks) {
        final count = await _db.getFlashcardCountByDeck(deck.id);
        result.add(_mapToModel(deck, count));
      }
      return result;
    });
  }

  /// Get all decks with card count
  Future<List<DeckModel>> getAllDecks() async {
    final decks = await _db.getAllDecks();
    final result = <DeckModel>[];
    for (final deck in decks) {
      final count = await _db.getFlashcardCountByDeck(deck.id);
      result.add(_mapToModel(deck, count));
    }
    return result;
  }

  /// Get decks by folder
  Future<List<DeckModel>> getDecksByFolder(int? folderId) async {
    final decks = await _db.getDecksByFolder(folderId);
    final result = <DeckModel>[];
    for (final deck in decks) {
      final count = await _db.getFlashcardCountByDeck(deck.id);
      result.add(_mapToModel(deck, count));
    }
    return result;
  }

  /// Get deck by id
  Future<DeckModel?> getDeckById(int id) async {
    final deck = await _db.getDeckById(id);
    if (deck == null) return null;
    final count = await _db.getFlashcardCountByDeck(id);
    return _mapToModel(deck, count);
  }

  /// Create a new deck
  Future<int> createDeck({
    required String name,
    String description = '',
    int? folderId,
  }) {
    return _db.insertDeck(DecksCompanion(
      name: Value(name),
      description: Value(description),
      folderId: Value(folderId),
    ));
  }

  /// Update an existing deck
  Future<bool> updateDeck(DeckModel deck) {
    return _db.updateDeck(Deck(
      id: deck.id,
      folderId: deck.folderId,
      name: deck.name,
      description: deck.description,
      createdAt: deck.createdAt,
    ));
  }

  /// Delete a deck
  Future<int> deleteDeck(int id) {
    return _db.deleteDeck(id);
  }

  /// Move deck to folder
  Future<bool> moveDeckToFolder(int deckId, int? folderId) async {
    final deck = await _db.getDeckById(deckId);
    if (deck == null) return false;
    return _db.updateDeck(Deck(
      id: deck.id,
      folderId: folderId,
      name: deck.name,
      description: deck.description,
      createdAt: deck.createdAt,
    ));
  }

  /// Map database Deck to DeckModel
  DeckModel _mapToModel(Deck deck, int cardCount) {
    return DeckModel(
      id: deck.id,
      folderId: deck.folderId,
      name: deck.name,
      description: deck.description,
      createdAt: deck.createdAt,
      cardCount: cardCount,
    );
  }
}
