// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'knives_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Knife {

 String get id; String get name;/// Short descriptor under the title — e.g., "Petty 6\" · VG-10".
/// Free text; nullable until the user sets type / steel / length.
 String? get subLabel;/// Locked-but-soft category tag — chef, paring, petty, gyuto, etc.
 String? get type;/// Physical blade length, inches. The 06-add-knife screen uses
/// inches; conversion to cm happens at the display layer if the
/// "Units" Settings preference is metric.
 double? get lengthInches;/// Steel description as free text (e.g., "VG-10", "1095").
 String? get steel;/// Target bevel angle in degrees. The Add-knife screen clamps 5–40;
/// Pre-session clamps 8–30 — pick a canonical range during turn 2.
 double get targetAngle; BevelType get bevelType;/// Optional free-text note (e.g., "watch the kissaki near the tip").
 String? get notes;/// Path / URI to the user's photo. Null falls back to the diagonal
/// stripe placeholder.
 String? get photoPath;/// Visual hint passed to [KnifePhoto]. `placeholder` swaps the
/// surface to canvas for unconfirmed frames.
 KnifeTone get tone;/// Most recent sharpening session timestamp. Null = never sharpened.
 DateTime? get lastSharpenedAt;/// Cumulative stroke count across all sessions. Used for the
/// "lifetime strokes" stat on Knife detail.
 int get lifetimeStrokes; DateTime get createdAt;
/// Create a copy of Knife
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$KnifeCopyWith<Knife> get copyWith => _$KnifeCopyWithImpl<Knife>(this as Knife, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Knife&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.subLabel, subLabel) || other.subLabel == subLabel)&&(identical(other.type, type) || other.type == type)&&(identical(other.lengthInches, lengthInches) || other.lengthInches == lengthInches)&&(identical(other.steel, steel) || other.steel == steel)&&(identical(other.targetAngle, targetAngle) || other.targetAngle == targetAngle)&&(identical(other.bevelType, bevelType) || other.bevelType == bevelType)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.photoPath, photoPath) || other.photoPath == photoPath)&&(identical(other.tone, tone) || other.tone == tone)&&(identical(other.lastSharpenedAt, lastSharpenedAt) || other.lastSharpenedAt == lastSharpenedAt)&&(identical(other.lifetimeStrokes, lifetimeStrokes) || other.lifetimeStrokes == lifetimeStrokes)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,subLabel,type,lengthInches,steel,targetAngle,bevelType,notes,photoPath,tone,lastSharpenedAt,lifetimeStrokes,createdAt);

@override
String toString() {
  return 'Knife(id: $id, name: $name, subLabel: $subLabel, type: $type, lengthInches: $lengthInches, steel: $steel, targetAngle: $targetAngle, bevelType: $bevelType, notes: $notes, photoPath: $photoPath, tone: $tone, lastSharpenedAt: $lastSharpenedAt, lifetimeStrokes: $lifetimeStrokes, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $KnifeCopyWith<$Res>  {
  factory $KnifeCopyWith(Knife value, $Res Function(Knife) _then) = _$KnifeCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? subLabel, String? type, double? lengthInches, String? steel, double targetAngle, BevelType bevelType, String? notes, String? photoPath, KnifeTone tone, DateTime? lastSharpenedAt, int lifetimeStrokes, DateTime createdAt
});




}
/// @nodoc
class _$KnifeCopyWithImpl<$Res>
    implements $KnifeCopyWith<$Res> {
  _$KnifeCopyWithImpl(this._self, this._then);

  final Knife _self;
  final $Res Function(Knife) _then;

/// Create a copy of Knife
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? subLabel = freezed,Object? type = freezed,Object? lengthInches = freezed,Object? steel = freezed,Object? targetAngle = null,Object? bevelType = null,Object? notes = freezed,Object? photoPath = freezed,Object? tone = null,Object? lastSharpenedAt = freezed,Object? lifetimeStrokes = null,Object? createdAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,subLabel: freezed == subLabel ? _self.subLabel : subLabel // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,lengthInches: freezed == lengthInches ? _self.lengthInches : lengthInches // ignore: cast_nullable_to_non_nullable
as double?,steel: freezed == steel ? _self.steel : steel // ignore: cast_nullable_to_non_nullable
as String?,targetAngle: null == targetAngle ? _self.targetAngle : targetAngle // ignore: cast_nullable_to_non_nullable
as double,bevelType: null == bevelType ? _self.bevelType : bevelType // ignore: cast_nullable_to_non_nullable
as BevelType,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,photoPath: freezed == photoPath ? _self.photoPath : photoPath // ignore: cast_nullable_to_non_nullable
as String?,tone: null == tone ? _self.tone : tone // ignore: cast_nullable_to_non_nullable
as KnifeTone,lastSharpenedAt: freezed == lastSharpenedAt ? _self.lastSharpenedAt : lastSharpenedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lifetimeStrokes: null == lifetimeStrokes ? _self.lifetimeStrokes : lifetimeStrokes // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Knife].
extension KnifePatterns on Knife {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Knife value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Knife() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Knife value)  $default,){
final _that = this;
switch (_that) {
case _Knife():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Knife value)?  $default,){
final _that = this;
switch (_that) {
case _Knife() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? subLabel,  String? type,  double? lengthInches,  String? steel,  double targetAngle,  BevelType bevelType,  String? notes,  String? photoPath,  KnifeTone tone,  DateTime? lastSharpenedAt,  int lifetimeStrokes,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Knife() when $default != null:
return $default(_that.id,_that.name,_that.subLabel,_that.type,_that.lengthInches,_that.steel,_that.targetAngle,_that.bevelType,_that.notes,_that.photoPath,_that.tone,_that.lastSharpenedAt,_that.lifetimeStrokes,_that.createdAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? subLabel,  String? type,  double? lengthInches,  String? steel,  double targetAngle,  BevelType bevelType,  String? notes,  String? photoPath,  KnifeTone tone,  DateTime? lastSharpenedAt,  int lifetimeStrokes,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _Knife():
return $default(_that.id,_that.name,_that.subLabel,_that.type,_that.lengthInches,_that.steel,_that.targetAngle,_that.bevelType,_that.notes,_that.photoPath,_that.tone,_that.lastSharpenedAt,_that.lifetimeStrokes,_that.createdAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? subLabel,  String? type,  double? lengthInches,  String? steel,  double targetAngle,  BevelType bevelType,  String? notes,  String? photoPath,  KnifeTone tone,  DateTime? lastSharpenedAt,  int lifetimeStrokes,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _Knife() when $default != null:
return $default(_that.id,_that.name,_that.subLabel,_that.type,_that.lengthInches,_that.steel,_that.targetAngle,_that.bevelType,_that.notes,_that.photoPath,_that.tone,_that.lastSharpenedAt,_that.lifetimeStrokes,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _Knife implements Knife {
  const _Knife({required this.id, required this.name, this.subLabel, this.type, this.lengthInches, this.steel, required this.targetAngle, this.bevelType = BevelType.double, this.notes, this.photoPath, this.tone = KnifeTone.regular, this.lastSharpenedAt, this.lifetimeStrokes = 0, required this.createdAt});
  

@override final  String id;
@override final  String name;
/// Short descriptor under the title — e.g., "Petty 6\" · VG-10".
/// Free text; nullable until the user sets type / steel / length.
@override final  String? subLabel;
/// Locked-but-soft category tag — chef, paring, petty, gyuto, etc.
@override final  String? type;
/// Physical blade length, inches. The 06-add-knife screen uses
/// inches; conversion to cm happens at the display layer if the
/// "Units" Settings preference is metric.
@override final  double? lengthInches;
/// Steel description as free text (e.g., "VG-10", "1095").
@override final  String? steel;
/// Target bevel angle in degrees. The Add-knife screen clamps 5–40;
/// Pre-session clamps 8–30 — pick a canonical range during turn 2.
@override final  double targetAngle;
@override@JsonKey() final  BevelType bevelType;
/// Optional free-text note (e.g., "watch the kissaki near the tip").
@override final  String? notes;
/// Path / URI to the user's photo. Null falls back to the diagonal
/// stripe placeholder.
@override final  String? photoPath;
/// Visual hint passed to [KnifePhoto]. `placeholder` swaps the
/// surface to canvas for unconfirmed frames.
@override@JsonKey() final  KnifeTone tone;
/// Most recent sharpening session timestamp. Null = never sharpened.
@override final  DateTime? lastSharpenedAt;
/// Cumulative stroke count across all sessions. Used for the
/// "lifetime strokes" stat on Knife detail.
@override@JsonKey() final  int lifetimeStrokes;
@override final  DateTime createdAt;

/// Create a copy of Knife
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$KnifeCopyWith<_Knife> get copyWith => __$KnifeCopyWithImpl<_Knife>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Knife&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.subLabel, subLabel) || other.subLabel == subLabel)&&(identical(other.type, type) || other.type == type)&&(identical(other.lengthInches, lengthInches) || other.lengthInches == lengthInches)&&(identical(other.steel, steel) || other.steel == steel)&&(identical(other.targetAngle, targetAngle) || other.targetAngle == targetAngle)&&(identical(other.bevelType, bevelType) || other.bevelType == bevelType)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.photoPath, photoPath) || other.photoPath == photoPath)&&(identical(other.tone, tone) || other.tone == tone)&&(identical(other.lastSharpenedAt, lastSharpenedAt) || other.lastSharpenedAt == lastSharpenedAt)&&(identical(other.lifetimeStrokes, lifetimeStrokes) || other.lifetimeStrokes == lifetimeStrokes)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,subLabel,type,lengthInches,steel,targetAngle,bevelType,notes,photoPath,tone,lastSharpenedAt,lifetimeStrokes,createdAt);

@override
String toString() {
  return 'Knife(id: $id, name: $name, subLabel: $subLabel, type: $type, lengthInches: $lengthInches, steel: $steel, targetAngle: $targetAngle, bevelType: $bevelType, notes: $notes, photoPath: $photoPath, tone: $tone, lastSharpenedAt: $lastSharpenedAt, lifetimeStrokes: $lifetimeStrokes, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$KnifeCopyWith<$Res> implements $KnifeCopyWith<$Res> {
  factory _$KnifeCopyWith(_Knife value, $Res Function(_Knife) _then) = __$KnifeCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? subLabel, String? type, double? lengthInches, String? steel, double targetAngle, BevelType bevelType, String? notes, String? photoPath, KnifeTone tone, DateTime? lastSharpenedAt, int lifetimeStrokes, DateTime createdAt
});




}
/// @nodoc
class __$KnifeCopyWithImpl<$Res>
    implements _$KnifeCopyWith<$Res> {
  __$KnifeCopyWithImpl(this._self, this._then);

  final _Knife _self;
  final $Res Function(_Knife) _then;

/// Create a copy of Knife
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? subLabel = freezed,Object? type = freezed,Object? lengthInches = freezed,Object? steel = freezed,Object? targetAngle = null,Object? bevelType = null,Object? notes = freezed,Object? photoPath = freezed,Object? tone = null,Object? lastSharpenedAt = freezed,Object? lifetimeStrokes = null,Object? createdAt = null,}) {
  return _then(_Knife(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,subLabel: freezed == subLabel ? _self.subLabel : subLabel // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,lengthInches: freezed == lengthInches ? _self.lengthInches : lengthInches // ignore: cast_nullable_to_non_nullable
as double?,steel: freezed == steel ? _self.steel : steel // ignore: cast_nullable_to_non_nullable
as String?,targetAngle: null == targetAngle ? _self.targetAngle : targetAngle // ignore: cast_nullable_to_non_nullable
as double,bevelType: null == bevelType ? _self.bevelType : bevelType // ignore: cast_nullable_to_non_nullable
as BevelType,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,photoPath: freezed == photoPath ? _self.photoPath : photoPath // ignore: cast_nullable_to_non_nullable
as String?,tone: null == tone ? _self.tone : tone // ignore: cast_nullable_to_non_nullable
as KnifeTone,lastSharpenedAt: freezed == lastSharpenedAt ? _self.lastSharpenedAt : lastSharpenedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lifetimeStrokes: null == lifetimeStrokes ? _self.lifetimeStrokes : lifetimeStrokes // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
