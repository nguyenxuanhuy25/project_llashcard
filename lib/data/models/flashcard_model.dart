import 'package:freezed_annotation/freezed_annotation.dart';

part 'flashcard_model.freezed.dart';
part 'flashcard_model.g.dart';

/// Difficulty levels for spaced repetition
enum CardDifficulty {
  easy(0),
  medium(1),
  hard(2);

  final int value;
  const CardDifficulty(this.value);

  static CardDifficulty fromValue(int value) {
    return CardDifficulty.values.firstWhere(
      (e) => e.value == value,
      orElse: () => CardDifficulty.medium,
    );
  }
}

/// Immutable Flashcard model for app layer
@freezed
class FlashcardModel with _$FlashcardModel {
  const factory FlashcardModel({
    required int id,
    required int deckId,
    required String frontText,
    required String backText,
    @Default(0) int difficulty,
    String? imageBase64,
    List<String>? options,
    DateTime? lastReviewed,
    DateTime? nextReview,
  }) = _FlashcardModel;

  factory FlashcardModel.fromJson(Map<String, dynamic> json) =>
      _$FlashcardModelFromJson(json);
}

/// Extension for difficulty helpers
extension FlashcardModelX on FlashcardModel {
  CardDifficulty get difficultyLevel => CardDifficulty.fromValue(difficulty);

  /// Calculate next review date based on spaced repetition
  DateTime calculateNextReview(CardDifficulty rating) {
    final now = DateTime.now();
    switch (rating) {
      case CardDifficulty.easy:
        return now.add(const Duration(days: 7));
      case CardDifficulty.medium:
        return now.add(const Duration(days: 3));
      case CardDifficulty.hard:
        return now.add(const Duration(days: 1));
    }
  }
}
