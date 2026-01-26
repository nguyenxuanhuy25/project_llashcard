import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'database.g.dart';

/// Folders table - stores folder/category information
class Folders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 255)();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get color => text().withDefault(const Constant('#6366F1'))();
  TextColumn get icon => text().withDefault(const Constant('folder'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Decks table - stores deck information
class Decks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get folderId => integer()
      .nullable()
      .references(Folders, #id, onDelete: KeyAction.setNull)();
  TextColumn get name => text().withLength(min: 1, max: 255)();
  TextColumn get description => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Flashcards table - stores flashcard data with spaced repetition fields
class Flashcards extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get deckId =>
      integer().references(Decks, #id, onDelete: KeyAction.cascade)();
  TextColumn get frontText => text()();
  TextColumn get backText => text()();
  IntColumn get difficulty => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastReviewed => dateTime().nullable()();
  DateTimeColumn get nextReview => dateTime().nullable()();
}

/// Test Results table - stores test history
class TestResults extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get deckId =>
      integer().references(Decks, #id, onDelete: KeyAction.cascade)();
  IntColumn get correctCount => integer()();
  IntColumn get totalCount => integer()();
  RealColumn get scorePercent => real()();
  IntColumn get timeSeconds => integer()();
  DateTimeColumn get completedAt =>
      dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(tables: [Folders, Decks, Flashcards, TestResults])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 3;

  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      // Save to C:\Users\<user>\AppData\Roaming\com.flashcard_classroom\
      String appDataPath;
      if (Platform.isWindows) {
        appDataPath =
            p.join(Platform.environment['APPDATA']!, 'com.flashcard_classroom');
      } else {
        final dbFolder = await getApplicationSupportDirectory();
        appDataPath = p.join(dbFolder.path, 'com.flashcard_classroom');
      }

      final appFolder = Directory(appDataPath);
      if (!await appFolder.exists()) {
        await appFolder.create(recursive: true);
      }
      final file = File(p.join(appFolder.path, 'flashcard_classroom.db'));
      return NativeDatabase.createInBackground(file);
    });
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) => m.createAll(),
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            // Add folders table
            await m.createTable(folders);
            // Add folderId column to decks
            await m.addColumn(decks, decks.folderId);
          }
          if (from < 3) {
            // Add test results table
            await m.createTable(testResults);
          }
        },
      );

  // ===================== FOLDER OPERATIONS =====================

  /// Get all folders as a stream
  Stream<List<Folder>> watchAllFolders() {
    return (select(folders)..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch();
  }

  /// Get all folders once
  Future<List<Folder>> getAllFolders() {
    return (select(folders)..orderBy([(t) => OrderingTerm.asc(t.name)])).get();
  }

  /// Get folder by id
  Future<Folder?> getFolderById(int id) {
    return (select(folders)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  /// Insert a new folder
  Future<int> insertFolder(FoldersCompanion folder) {
    return into(folders).insert(folder);
  }

  /// Update a folder
  Future<bool> updateFolder(Folder folder) {
    return update(folders).replace(folder);
  }

  /// Delete a folder (decks remain but become unassigned)
  Future<int> deleteFolder(int id) {
    return (delete(folders)..where((t) => t.id.equals(id))).go();
  }

  // ===================== DECK OPERATIONS =====================

  /// Get all decks as a stream
  Stream<List<Deck>> watchAllDecks() {
    return (select(decks)..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  /// Get decks by folder id
  Stream<List<Deck>> watchDecksByFolder(int? folderId) {
    if (folderId == null) {
      return (select(decks)
            ..where((t) => t.folderId.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .watch();
    }
    return (select(decks)
          ..where((t) => t.folderId.equals(folderId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  /// Get all decks once
  Future<List<Deck>> getAllDecks() {
    return (select(decks)..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  /// Get decks by folder
  Future<List<Deck>> getDecksByFolder(int? folderId) {
    if (folderId == null) {
      return (select(decks)
            ..where((t) => t.folderId.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();
    }
    return (select(decks)
          ..where((t) => t.folderId.equals(folderId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  /// Get deck by id
  Future<Deck?> getDeckById(int id) {
    return (select(decks)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  /// Insert a new deck
  Future<int> insertDeck(DecksCompanion deck) {
    return into(decks).insert(deck);
  }

  /// Update a deck
  Future<bool> updateDeck(Deck deck) {
    return update(decks).replace(deck);
  }

  /// Delete a deck (cascades to flashcards)
  Future<int> deleteDeck(int id) {
    return (delete(decks)..where((t) => t.id.equals(id))).go();
  }

  /// Get deck count by folder
  Future<int> getDeckCountByFolder(int folderId) async {
    final query = selectOnly(decks)
      ..addColumns([decks.id.count()])
      ..where(decks.folderId.equals(folderId));
    final result = await query.getSingle();
    return result.read(decks.id.count()) ?? 0;
  }

  // ===================== FLASHCARD OPERATIONS =====================

  /// Watch flashcards by deck id
  Stream<List<Flashcard>> watchFlashcardsByDeck(int deckId) {
    return (select(flashcards)..where((t) => t.deckId.equals(deckId))).watch();
  }

  /// Get flashcards by deck id
  Future<List<Flashcard>> getFlashcardsByDeck(int deckId) {
    return (select(flashcards)..where((t) => t.deckId.equals(deckId))).get();
  }

  /// Get flashcard by id
  Future<Flashcard?> getFlashcardById(int id) {
    return (select(flashcards)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  /// Insert a new flashcard
  Future<int> insertFlashcard(FlashcardsCompanion flashcard) {
    return into(flashcards).insert(flashcard);
  }

  /// Update a flashcard
  Future<bool> updateFlashcard(Flashcard flashcard) {
    return update(flashcards).replace(flashcard);
  }

  /// Delete a flashcard
  Future<int> deleteFlashcard(int id) {
    return (delete(flashcards)..where((t) => t.id.equals(id))).go();
  }

  /// Get flashcard count by deck
  Future<int> getFlashcardCountByDeck(int deckId) async {
    final query = selectOnly(flashcards)
      ..addColumns([flashcards.id.count()])
      ..where(flashcards.deckId.equals(deckId));
    final result = await query.getSingle();
    return result.read(flashcards.id.count()) ?? 0;
  }

  /// Get total flashcard count by folder
  Future<int> getFlashcardCountByFolder(int folderId) async {
    final folderDecks = await getDecksByFolder(folderId);
    int total = 0;
    for (final deck in folderDecks) {
      total += await getFlashcardCountByDeck(deck.id);
    }
    return total;
  }

  /// Get cards due for review
  Future<List<Flashcard>> getCardsDueForReview(int deckId) {
    final now = DateTime.now();
    return (select(flashcards)
          ..where((t) => t.deckId.equals(deckId))
          ..where((t) =>
              t.nextReview.isNull() | t.nextReview.isSmallerOrEqualValue(now)))
        .get();
  }

  /// Search flashcards by text
  Future<List<Flashcard>> searchFlashcards(int deckId, String query) {
    final pattern = '%$query%';
    return (select(flashcards)
          ..where((t) => t.deckId.equals(deckId))
          ..where((t) => t.frontText.like(pattern) | t.backText.like(pattern)))
        .get();
  }

  /// Filter flashcards by difficulty
  Future<List<Flashcard>> filterByDifficulty(int deckId, int difficulty) {
    return (select(flashcards)
          ..where((t) => t.deckId.equals(deckId))
          ..where((t) => t.difficulty.equals(difficulty)))
        .get();
  }

  // ===================== TEST RESULTS OPERATIONS =====================

  /// Get test results by deck as a stream
  Stream<List<TestResult>> watchTestResultsByDeck(int deckId) {
    return (select(testResults)
          ..where((t) => t.deckId.equals(deckId))
          ..orderBy([(t) => OrderingTerm.desc(t.completedAt)]))
        .watch();
  }

  /// Get test results by deck
  Future<List<TestResult>> getTestResultsByDeck(int deckId) {
    return (select(testResults)
          ..where((t) => t.deckId.equals(deckId))
          ..orderBy([(t) => OrderingTerm.desc(t.completedAt)]))
        .get();
  }

  /// Insert a test result
  Future<int> insertTestResult(TestResultsCompanion result) {
    return into(testResults).insert(result);
  }

  /// Get best score for a deck
  Future<TestResult?> getBestScore(int deckId) {
    return (select(testResults)
          ..where((t) => t.deckId.equals(deckId))
          ..orderBy([(t) => OrderingTerm.desc(t.scorePercent)])
          ..limit(1))
        .getSingleOrNull();
  }

  /// Delete test result
  Future<int> deleteTestResult(int id) {
    return (delete(testResults)..where((t) => t.id.equals(id))).go();
  }

  /// Delete all test results for a deck
  Future<int> deleteTestResultsByDeck(int deckId) {
    return (delete(testResults)..where((t) => t.deckId.equals(deckId))).go();
  }
}
