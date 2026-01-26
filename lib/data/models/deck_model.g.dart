// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deck_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$DeckModelImpl _$$DeckModelImplFromJson(Map<String, dynamic> json) =>
    _$DeckModelImpl(
      id: (json['id'] as num).toInt(),
      folderId: (json['folderId'] as num?)?.toInt(),
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
      cardCount: (json['cardCount'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$$DeckModelImplToJson(_$DeckModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'folderId': instance.folderId,
      'name': instance.name,
      'description': instance.description,
      'createdAt': instance.createdAt.toIso8601String(),
      'cardCount': instance.cardCount,
    };
