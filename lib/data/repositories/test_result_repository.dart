import 'package:drift/drift.dart';
import '../database/database.dart';

/// Model for test result
class TestResultModel {
  final int id;
  final int deckId;
  final int correctCount;
  final int totalCount;
  final double scorePercent;
  final int timeSeconds;
  final DateTime completedAt;

  TestResultModel({
    required this.id,
    required this.deckId,
    required this.correctCount,
    required this.totalCount,
    required this.scorePercent,
    required this.timeSeconds,
    required this.completedAt,
  });

  factory TestResultModel.fromDb(TestResult result) {
    return TestResultModel(
      id: result.id,
      deckId: result.deckId,
      correctCount: result.correctCount,
      totalCount: result.totalCount,
      scorePercent: result.scorePercent,
      timeSeconds: result.timeSeconds,
      completedAt: result.completedAt,
    );
  }

  String get formattedTime {
    final mins = timeSeconds ~/ 60;
    final secs = timeSeconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  String get formattedDate {
    return '${completedAt.day}/${completedAt.month}/${completedAt.year}';
  }

  String get formattedDateTime {
    return '${completedAt.day}/${completedAt.month} ${completedAt.hour}:${completedAt.minute.toString().padLeft(2, '0')}';
  }
}

/// Repository for test results
class TestResultRepository {
  final AppDatabase _db;

  TestResultRepository(this._db);

  /// Watch test results by deck
  Stream<List<TestResultModel>> watchByDeck(int deckId) {
    return _db.watchTestResultsByDeck(deckId).map(
          (list) => list.map((r) => TestResultModel.fromDb(r)).toList(),
        );
  }

  /// Get test results by deck
  Future<List<TestResultModel>> getByDeck(int deckId) async {
    final results = await _db.getTestResultsByDeck(deckId);
    return results.map((r) => TestResultModel.fromDb(r)).toList();
  }

  /// Save a test result
  Future<int> save({
    required int deckId,
    required int correctCount,
    required int totalCount,
    required double scorePercent,
    required int timeSeconds,
  }) {
    return _db.insertTestResult(
      TestResultsCompanion(
        deckId: Value(deckId),
        correctCount: Value(correctCount),
        totalCount: Value(totalCount),
        scorePercent: Value(scorePercent),
        timeSeconds: Value(timeSeconds),
      ),
    );
  }

  /// Get best score for a deck
  Future<TestResultModel?> getBestScore(int deckId) async {
    final result = await _db.getBestScore(deckId);
    return result != null ? TestResultModel.fromDb(result) : null;
  }

  /// Delete a test result
  Future<int> delete(int id) {
    return _db.deleteTestResult(id);
  }

  /// Delete all results for a deck
  Future<int> deleteAllByDeck(int deckId) {
    return _db.deleteTestResultsByDeck(deckId);
  }
}
