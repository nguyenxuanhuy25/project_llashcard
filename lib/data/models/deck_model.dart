import 'package:freezed_annotation/freezed_annotation.dart';

part 'deck_model.freezed.dart';
part 'deck_model.g.dart';

/// Immutable Deck model for app layer
@freezed
class DeckModel with _$DeckModel {
  const factory DeckModel({
    required int id,
    int? folderId,
    required String name,
    @Default('') String description,
    required DateTime createdAt,
    @Default(0) int cardCount,
  }) = _DeckModel;

  factory DeckModel.fromJson(Map<String, dynamic> json) =>
      _$DeckModelFromJson(json);
}
