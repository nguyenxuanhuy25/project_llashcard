import 'package:freezed_annotation/freezed_annotation.dart';

part 'folder_model.freezed.dart';
part 'folder_model.g.dart';

/// Folder model with Freezed immutability
@freezed
class FolderModel with _$FolderModel {
  const factory FolderModel({
    required int id,
    required String name,
    @Default('') String description,
    @Default('#6366F1') String color,
    @Default('folder') String icon,
    required DateTime createdAt,
    @Default(0) int deckCount,
    @Default(0) int cardCount,
  }) = _FolderModel;

  factory FolderModel.fromJson(Map<String, dynamic> json) =>
      _$FolderModelFromJson(json);
}
