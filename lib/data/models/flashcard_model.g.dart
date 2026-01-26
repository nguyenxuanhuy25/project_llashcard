// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flashcard_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$FlashcardModelImpl _$$FlashcardModelImplFromJson(Map<String, dynamic> json) =>
    _$FlashcardModelImpl(
      id: (json['id'] as num).toInt(),
      deckId: (json['deckId'] as num).toInt(),
      frontText: json['frontText'] as String,
      backText: json['backText'] as String,
      difficulty: (json['difficulty'] as num?)?.toInt() ?? 0,
      imageBase64: json['imageBase64'] as String?,
      options:
          (json['options'] as List<dynamic>?)?.map((e) => e as String).toList(),
      lastReviewed: json['lastReviewed'] == null
          ? null
          : DateTime.parse(json['lastReviewed'] as String),
      nextReview: json['nextReview'] == null
          ? null
          : DateTime.parse(json['nextReview'] as String),
    );

Map<String, dynamic> _$$FlashcardModelImplToJson(
        _$FlashcardModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'deckId': instance.deckId,
      'frontText': instance.frontText,
      'backText': instance.backText,
      'difficulty': instance.difficulty,
      'imageBase64': instance.imageBase64,
      'options': instance.options,
      'lastReviewed': instance.lastReviewed?.toIso8601String(),
      'nextReview': instance.nextReview?.toIso8601String(),
    };
