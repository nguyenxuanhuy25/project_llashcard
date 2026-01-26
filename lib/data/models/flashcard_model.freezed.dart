// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'flashcard_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

FlashcardModel _$FlashcardModelFromJson(Map<String, dynamic> json) {
  return _FlashcardModel.fromJson(json);
}

/// @nodoc
mixin _$FlashcardModel {
  int get id => throw _privateConstructorUsedError;
  int get deckId => throw _privateConstructorUsedError;
  String get frontText => throw _privateConstructorUsedError;
  String get backText => throw _privateConstructorUsedError;
  int get difficulty => throw _privateConstructorUsedError;
  String? get imageBase64 => throw _privateConstructorUsedError;
  List<String>? get options => throw _privateConstructorUsedError;
  DateTime? get lastReviewed => throw _privateConstructorUsedError;
  DateTime? get nextReview => throw _privateConstructorUsedError;

  /// Serializes this FlashcardModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of FlashcardModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $FlashcardModelCopyWith<FlashcardModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $FlashcardModelCopyWith<$Res> {
  factory $FlashcardModelCopyWith(
          FlashcardModel value, $Res Function(FlashcardModel) then) =
      _$FlashcardModelCopyWithImpl<$Res, FlashcardModel>;
  @useResult
  $Res call(
      {int id,
      int deckId,
      String frontText,
      String backText,
      int difficulty,
      String? imageBase64,
      List<String>? options,
      DateTime? lastReviewed,
      DateTime? nextReview});
}

/// @nodoc
class _$FlashcardModelCopyWithImpl<$Res, $Val extends FlashcardModel>
    implements $FlashcardModelCopyWith<$Res> {
  _$FlashcardModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of FlashcardModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? deckId = null,
    Object? frontText = null,
    Object? backText = null,
    Object? difficulty = null,
    Object? imageBase64 = freezed,
    Object? options = freezed,
    Object? lastReviewed = freezed,
    Object? nextReview = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      deckId: null == deckId
          ? _value.deckId
          : deckId // ignore: cast_nullable_to_non_nullable
              as int,
      frontText: null == frontText
          ? _value.frontText
          : frontText // ignore: cast_nullable_to_non_nullable
              as String,
      backText: null == backText
          ? _value.backText
          : backText // ignore: cast_nullable_to_non_nullable
              as String,
      difficulty: null == difficulty
          ? _value.difficulty
          : difficulty // ignore: cast_nullable_to_non_nullable
              as int,
      imageBase64: freezed == imageBase64
          ? _value.imageBase64
          : imageBase64 // ignore: cast_nullable_to_non_nullable
              as String?,
      options: freezed == options
          ? _value.options
          : options // ignore: cast_nullable_to_non_nullable
              as List<String>?,
      lastReviewed: freezed == lastReviewed
          ? _value.lastReviewed
          : lastReviewed // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      nextReview: freezed == nextReview
          ? _value.nextReview
          : nextReview // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$FlashcardModelImplCopyWith<$Res>
    implements $FlashcardModelCopyWith<$Res> {
  factory _$$FlashcardModelImplCopyWith(_$FlashcardModelImpl value,
          $Res Function(_$FlashcardModelImpl) then) =
      __$$FlashcardModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      int deckId,
      String frontText,
      String backText,
      int difficulty,
      String? imageBase64,
      List<String>? options,
      DateTime? lastReviewed,
      DateTime? nextReview});
}

/// @nodoc
class __$$FlashcardModelImplCopyWithImpl<$Res>
    extends _$FlashcardModelCopyWithImpl<$Res, _$FlashcardModelImpl>
    implements _$$FlashcardModelImplCopyWith<$Res> {
  __$$FlashcardModelImplCopyWithImpl(
      _$FlashcardModelImpl _value, $Res Function(_$FlashcardModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of FlashcardModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? deckId = null,
    Object? frontText = null,
    Object? backText = null,
    Object? difficulty = null,
    Object? imageBase64 = freezed,
    Object? options = freezed,
    Object? lastReviewed = freezed,
    Object? nextReview = freezed,
  }) {
    return _then(_$FlashcardModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      deckId: null == deckId
          ? _value.deckId
          : deckId // ignore: cast_nullable_to_non_nullable
              as int,
      frontText: null == frontText
          ? _value.frontText
          : frontText // ignore: cast_nullable_to_non_nullable
              as String,
      backText: null == backText
          ? _value.backText
          : backText // ignore: cast_nullable_to_non_nullable
              as String,
      difficulty: null == difficulty
          ? _value.difficulty
          : difficulty // ignore: cast_nullable_to_non_nullable
              as int,
      imageBase64: freezed == imageBase64
          ? _value.imageBase64
          : imageBase64 // ignore: cast_nullable_to_non_nullable
              as String?,
      options: freezed == options
          ? _value._options
          : options // ignore: cast_nullable_to_non_nullable
              as List<String>?,
      lastReviewed: freezed == lastReviewed
          ? _value.lastReviewed
          : lastReviewed // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      nextReview: freezed == nextReview
          ? _value.nextReview
          : nextReview // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$FlashcardModelImpl implements _FlashcardModel {
  const _$FlashcardModelImpl(
      {required this.id,
      required this.deckId,
      required this.frontText,
      required this.backText,
      this.difficulty = 0,
      this.imageBase64,
      final List<String>? options,
      this.lastReviewed,
      this.nextReview})
      : _options = options;

  factory _$FlashcardModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$FlashcardModelImplFromJson(json);

  @override
  final int id;
  @override
  final int deckId;
  @override
  final String frontText;
  @override
  final String backText;
  @override
  @JsonKey()
  final int difficulty;
  @override
  final String? imageBase64;
  final List<String>? _options;
  @override
  List<String>? get options {
    final value = _options;
    if (value == null) return null;
    if (_options is EqualUnmodifiableListView) return _options;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  final DateTime? lastReviewed;
  @override
  final DateTime? nextReview;

  @override
  String toString() {
    return 'FlashcardModel(id: $id, deckId: $deckId, frontText: $frontText, backText: $backText, difficulty: $difficulty, imageBase64: $imageBase64, options: $options, lastReviewed: $lastReviewed, nextReview: $nextReview)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$FlashcardModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.deckId, deckId) || other.deckId == deckId) &&
            (identical(other.frontText, frontText) ||
                other.frontText == frontText) &&
            (identical(other.backText, backText) ||
                other.backText == backText) &&
            (identical(other.difficulty, difficulty) ||
                other.difficulty == difficulty) &&
            (identical(other.imageBase64, imageBase64) ||
                other.imageBase64 == imageBase64) &&
            const DeepCollectionEquality().equals(other._options, _options) &&
            (identical(other.lastReviewed, lastReviewed) ||
                other.lastReviewed == lastReviewed) &&
            (identical(other.nextReview, nextReview) ||
                other.nextReview == nextReview));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      deckId,
      frontText,
      backText,
      difficulty,
      imageBase64,
      const DeepCollectionEquality().hash(_options),
      lastReviewed,
      nextReview);

  /// Create a copy of FlashcardModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$FlashcardModelImplCopyWith<_$FlashcardModelImpl> get copyWith =>
      __$$FlashcardModelImplCopyWithImpl<_$FlashcardModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$FlashcardModelImplToJson(
      this,
    );
  }
}

abstract class _FlashcardModel implements FlashcardModel {
  const factory _FlashcardModel(
      {required final int id,
      required final int deckId,
      required final String frontText,
      required final String backText,
      final int difficulty,
      final String? imageBase64,
      final List<String>? options,
      final DateTime? lastReviewed,
      final DateTime? nextReview}) = _$FlashcardModelImpl;

  factory _FlashcardModel.fromJson(Map<String, dynamic> json) =
      _$FlashcardModelImpl.fromJson;

  @override
  int get id;
  @override
  int get deckId;
  @override
  String get frontText;
  @override
  String get backText;
  @override
  int get difficulty;
  @override
  String? get imageBase64;
  @override
  List<String>? get options;
  @override
  DateTime? get lastReviewed;
  @override
  DateTime? get nextReview;

  /// Create a copy of FlashcardModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$FlashcardModelImplCopyWith<_$FlashcardModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
