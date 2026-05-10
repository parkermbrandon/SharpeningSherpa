// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'history_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GritBreakdown {

/// Display label (e.g., "#1000").
 String get label; int get strokes;/// Fraction of strokes inside the tolerance band, 0–1.
 double get inBandFraction;
/// Create a copy of GritBreakdown
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GritBreakdownCopyWith<GritBreakdown> get copyWith => _$GritBreakdownCopyWithImpl<GritBreakdown>(this as GritBreakdown, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GritBreakdown&&(identical(other.label, label) || other.label == label)&&(identical(other.strokes, strokes) || other.strokes == strokes)&&(identical(other.inBandFraction, inBandFraction) || other.inBandFraction == inBandFraction));
}


@override
int get hashCode => Object.hash(runtimeType,label,strokes,inBandFraction);

@override
String toString() {
  return 'GritBreakdown(label: $label, strokes: $strokes, inBandFraction: $inBandFraction)';
}


}

/// @nodoc
abstract mixin class $GritBreakdownCopyWith<$Res>  {
  factory $GritBreakdownCopyWith(GritBreakdown value, $Res Function(GritBreakdown) _then) = _$GritBreakdownCopyWithImpl;
@useResult
$Res call({
 String label, int strokes, double inBandFraction
});




}
/// @nodoc
class _$GritBreakdownCopyWithImpl<$Res>
    implements $GritBreakdownCopyWith<$Res> {
  _$GritBreakdownCopyWithImpl(this._self, this._then);

  final GritBreakdown _self;
  final $Res Function(GritBreakdown) _then;

/// Create a copy of GritBreakdown
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? strokes = null,Object? inBandFraction = null,}) {
  return _then(_self.copyWith(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,strokes: null == strokes ? _self.strokes : strokes // ignore: cast_nullable_to_non_nullable
as int,inBandFraction: null == inBandFraction ? _self.inBandFraction : inBandFraction // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [GritBreakdown].
extension GritBreakdownPatterns on GritBreakdown {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GritBreakdown value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GritBreakdown() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GritBreakdown value)  $default,){
final _that = this;
switch (_that) {
case _GritBreakdown():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GritBreakdown value)?  $default,){
final _that = this;
switch (_that) {
case _GritBreakdown() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String label,  int strokes,  double inBandFraction)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GritBreakdown() when $default != null:
return $default(_that.label,_that.strokes,_that.inBandFraction);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String label,  int strokes,  double inBandFraction)  $default,) {final _that = this;
switch (_that) {
case _GritBreakdown():
return $default(_that.label,_that.strokes,_that.inBandFraction);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String label,  int strokes,  double inBandFraction)?  $default,) {final _that = this;
switch (_that) {
case _GritBreakdown() when $default != null:
return $default(_that.label,_that.strokes,_that.inBandFraction);case _:
  return null;

}
}

}

/// @nodoc


class _GritBreakdown implements GritBreakdown {
  const _GritBreakdown({required this.label, required this.strokes, required this.inBandFraction});
  

/// Display label (e.g., "#1000").
@override final  String label;
@override final  int strokes;
/// Fraction of strokes inside the tolerance band, 0–1.
@override final  double inBandFraction;

/// Create a copy of GritBreakdown
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GritBreakdownCopyWith<_GritBreakdown> get copyWith => __$GritBreakdownCopyWithImpl<_GritBreakdown>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GritBreakdown&&(identical(other.label, label) || other.label == label)&&(identical(other.strokes, strokes) || other.strokes == strokes)&&(identical(other.inBandFraction, inBandFraction) || other.inBandFraction == inBandFraction));
}


@override
int get hashCode => Object.hash(runtimeType,label,strokes,inBandFraction);

@override
String toString() {
  return 'GritBreakdown(label: $label, strokes: $strokes, inBandFraction: $inBandFraction)';
}


}

/// @nodoc
abstract mixin class _$GritBreakdownCopyWith<$Res> implements $GritBreakdownCopyWith<$Res> {
  factory _$GritBreakdownCopyWith(_GritBreakdown value, $Res Function(_GritBreakdown) _then) = __$GritBreakdownCopyWithImpl;
@override @useResult
$Res call({
 String label, int strokes, double inBandFraction
});




}
/// @nodoc
class __$GritBreakdownCopyWithImpl<$Res>
    implements _$GritBreakdownCopyWith<$Res> {
  __$GritBreakdownCopyWithImpl(this._self, this._then);

  final _GritBreakdown _self;
  final $Res Function(_GritBreakdown) _then;

/// Create a copy of GritBreakdown
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = null,Object? strokes = null,Object? inBandFraction = null,}) {
  return _then(_GritBreakdown(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,strokes: null == strokes ? _self.strokes : strokes // ignore: cast_nullable_to_non_nullable
as int,inBandFraction: null == inBandFraction ? _self.inBandFraction : inBandFraction // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc
mixin _$Session {

 String get id; String get knifeId;/// Denormalized for listings (Home, History, Knife detail) so we
/// don't fan out joins in the live UI.
 String get knifeName; DateTime get startedAt; Duration get duration; int get strokes;/// Fraction of session time inside the tolerance band, 0–1. Drives
/// the big "% in band" readout on Summary.
 double get inBandFraction;/// Average absolute deviation from target angle, degrees.
 double get avgDeviationDeg;/// Largest single-sample deviation, degrees.
 double get maxDeviationDeg;/// Computed at write time against this knife's prior sessions —
/// see `design/translation-notes.md` § Personal best.
 bool get isPersonalBest; double get targetAngleDeg; double get toleranceDeg;/// Sampled bevel-vs-time series — order ~100 samples per the Summary
/// spec. Empty for sessions older than the introduction of sampling.
 List<double> get bevelSeries;/// Per-grit breakdown for the Summary "By grit" card. Null for
/// pre-grit-tracking sessions.
 List<GritBreakdown>? get gritBreakdown;/// Optional user-authored note from the Summary "Add note" affordance.
 String? get note;
/// Create a copy of Session
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionCopyWith<Session> get copyWith => _$SessionCopyWithImpl<Session>(this as Session, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Session&&(identical(other.id, id) || other.id == id)&&(identical(other.knifeId, knifeId) || other.knifeId == knifeId)&&(identical(other.knifeName, knifeName) || other.knifeName == knifeName)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.strokes, strokes) || other.strokes == strokes)&&(identical(other.inBandFraction, inBandFraction) || other.inBandFraction == inBandFraction)&&(identical(other.avgDeviationDeg, avgDeviationDeg) || other.avgDeviationDeg == avgDeviationDeg)&&(identical(other.maxDeviationDeg, maxDeviationDeg) || other.maxDeviationDeg == maxDeviationDeg)&&(identical(other.isPersonalBest, isPersonalBest) || other.isPersonalBest == isPersonalBest)&&(identical(other.targetAngleDeg, targetAngleDeg) || other.targetAngleDeg == targetAngleDeg)&&(identical(other.toleranceDeg, toleranceDeg) || other.toleranceDeg == toleranceDeg)&&const DeepCollectionEquality().equals(other.bevelSeries, bevelSeries)&&const DeepCollectionEquality().equals(other.gritBreakdown, gritBreakdown)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode => Object.hash(runtimeType,id,knifeId,knifeName,startedAt,duration,strokes,inBandFraction,avgDeviationDeg,maxDeviationDeg,isPersonalBest,targetAngleDeg,toleranceDeg,const DeepCollectionEquality().hash(bevelSeries),const DeepCollectionEquality().hash(gritBreakdown),note);

@override
String toString() {
  return 'Session(id: $id, knifeId: $knifeId, knifeName: $knifeName, startedAt: $startedAt, duration: $duration, strokes: $strokes, inBandFraction: $inBandFraction, avgDeviationDeg: $avgDeviationDeg, maxDeviationDeg: $maxDeviationDeg, isPersonalBest: $isPersonalBest, targetAngleDeg: $targetAngleDeg, toleranceDeg: $toleranceDeg, bevelSeries: $bevelSeries, gritBreakdown: $gritBreakdown, note: $note)';
}


}

/// @nodoc
abstract mixin class $SessionCopyWith<$Res>  {
  factory $SessionCopyWith(Session value, $Res Function(Session) _then) = _$SessionCopyWithImpl;
@useResult
$Res call({
 String id, String knifeId, String knifeName, DateTime startedAt, Duration duration, int strokes, double inBandFraction, double avgDeviationDeg, double maxDeviationDeg, bool isPersonalBest, double targetAngleDeg, double toleranceDeg, List<double> bevelSeries, List<GritBreakdown>? gritBreakdown, String? note
});




}
/// @nodoc
class _$SessionCopyWithImpl<$Res>
    implements $SessionCopyWith<$Res> {
  _$SessionCopyWithImpl(this._self, this._then);

  final Session _self;
  final $Res Function(Session) _then;

/// Create a copy of Session
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? knifeId = null,Object? knifeName = null,Object? startedAt = null,Object? duration = null,Object? strokes = null,Object? inBandFraction = null,Object? avgDeviationDeg = null,Object? maxDeviationDeg = null,Object? isPersonalBest = null,Object? targetAngleDeg = null,Object? toleranceDeg = null,Object? bevelSeries = null,Object? gritBreakdown = freezed,Object? note = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,knifeId: null == knifeId ? _self.knifeId : knifeId // ignore: cast_nullable_to_non_nullable
as String,knifeName: null == knifeName ? _self.knifeName : knifeName // ignore: cast_nullable_to_non_nullable
as String,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration,strokes: null == strokes ? _self.strokes : strokes // ignore: cast_nullable_to_non_nullable
as int,inBandFraction: null == inBandFraction ? _self.inBandFraction : inBandFraction // ignore: cast_nullable_to_non_nullable
as double,avgDeviationDeg: null == avgDeviationDeg ? _self.avgDeviationDeg : avgDeviationDeg // ignore: cast_nullable_to_non_nullable
as double,maxDeviationDeg: null == maxDeviationDeg ? _self.maxDeviationDeg : maxDeviationDeg // ignore: cast_nullable_to_non_nullable
as double,isPersonalBest: null == isPersonalBest ? _self.isPersonalBest : isPersonalBest // ignore: cast_nullable_to_non_nullable
as bool,targetAngleDeg: null == targetAngleDeg ? _self.targetAngleDeg : targetAngleDeg // ignore: cast_nullable_to_non_nullable
as double,toleranceDeg: null == toleranceDeg ? _self.toleranceDeg : toleranceDeg // ignore: cast_nullable_to_non_nullable
as double,bevelSeries: null == bevelSeries ? _self.bevelSeries : bevelSeries // ignore: cast_nullable_to_non_nullable
as List<double>,gritBreakdown: freezed == gritBreakdown ? _self.gritBreakdown : gritBreakdown // ignore: cast_nullable_to_non_nullable
as List<GritBreakdown>?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Session].
extension SessionPatterns on Session {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Session value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Session() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Session value)  $default,){
final _that = this;
switch (_that) {
case _Session():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Session value)?  $default,){
final _that = this;
switch (_that) {
case _Session() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String knifeId,  String knifeName,  DateTime startedAt,  Duration duration,  int strokes,  double inBandFraction,  double avgDeviationDeg,  double maxDeviationDeg,  bool isPersonalBest,  double targetAngleDeg,  double toleranceDeg,  List<double> bevelSeries,  List<GritBreakdown>? gritBreakdown,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Session() when $default != null:
return $default(_that.id,_that.knifeId,_that.knifeName,_that.startedAt,_that.duration,_that.strokes,_that.inBandFraction,_that.avgDeviationDeg,_that.maxDeviationDeg,_that.isPersonalBest,_that.targetAngleDeg,_that.toleranceDeg,_that.bevelSeries,_that.gritBreakdown,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String knifeId,  String knifeName,  DateTime startedAt,  Duration duration,  int strokes,  double inBandFraction,  double avgDeviationDeg,  double maxDeviationDeg,  bool isPersonalBest,  double targetAngleDeg,  double toleranceDeg,  List<double> bevelSeries,  List<GritBreakdown>? gritBreakdown,  String? note)  $default,) {final _that = this;
switch (_that) {
case _Session():
return $default(_that.id,_that.knifeId,_that.knifeName,_that.startedAt,_that.duration,_that.strokes,_that.inBandFraction,_that.avgDeviationDeg,_that.maxDeviationDeg,_that.isPersonalBest,_that.targetAngleDeg,_that.toleranceDeg,_that.bevelSeries,_that.gritBreakdown,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String knifeId,  String knifeName,  DateTime startedAt,  Duration duration,  int strokes,  double inBandFraction,  double avgDeviationDeg,  double maxDeviationDeg,  bool isPersonalBest,  double targetAngleDeg,  double toleranceDeg,  List<double> bevelSeries,  List<GritBreakdown>? gritBreakdown,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _Session() when $default != null:
return $default(_that.id,_that.knifeId,_that.knifeName,_that.startedAt,_that.duration,_that.strokes,_that.inBandFraction,_that.avgDeviationDeg,_that.maxDeviationDeg,_that.isPersonalBest,_that.targetAngleDeg,_that.toleranceDeg,_that.bevelSeries,_that.gritBreakdown,_that.note);case _:
  return null;

}
}

}

/// @nodoc


class _Session implements Session {
  const _Session({required this.id, required this.knifeId, required this.knifeName, required this.startedAt, required this.duration, required this.strokes, required this.inBandFraction, required this.avgDeviationDeg, required this.maxDeviationDeg, this.isPersonalBest = false, required this.targetAngleDeg, required this.toleranceDeg, final  List<double> bevelSeries = const <double>[], final  List<GritBreakdown>? gritBreakdown, this.note}): _bevelSeries = bevelSeries,_gritBreakdown = gritBreakdown;
  

@override final  String id;
@override final  String knifeId;
/// Denormalized for listings (Home, History, Knife detail) so we
/// don't fan out joins in the live UI.
@override final  String knifeName;
@override final  DateTime startedAt;
@override final  Duration duration;
@override final  int strokes;
/// Fraction of session time inside the tolerance band, 0–1. Drives
/// the big "% in band" readout on Summary.
@override final  double inBandFraction;
/// Average absolute deviation from target angle, degrees.
@override final  double avgDeviationDeg;
/// Largest single-sample deviation, degrees.
@override final  double maxDeviationDeg;
/// Computed at write time against this knife's prior sessions —
/// see `design/translation-notes.md` § Personal best.
@override@JsonKey() final  bool isPersonalBest;
@override final  double targetAngleDeg;
@override final  double toleranceDeg;
/// Sampled bevel-vs-time series — order ~100 samples per the Summary
/// spec. Empty for sessions older than the introduction of sampling.
 final  List<double> _bevelSeries;
/// Sampled bevel-vs-time series — order ~100 samples per the Summary
/// spec. Empty for sessions older than the introduction of sampling.
@override@JsonKey() List<double> get bevelSeries {
  if (_bevelSeries is EqualUnmodifiableListView) return _bevelSeries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_bevelSeries);
}

/// Per-grit breakdown for the Summary "By grit" card. Null for
/// pre-grit-tracking sessions.
 final  List<GritBreakdown>? _gritBreakdown;
/// Per-grit breakdown for the Summary "By grit" card. Null for
/// pre-grit-tracking sessions.
@override List<GritBreakdown>? get gritBreakdown {
  final value = _gritBreakdown;
  if (value == null) return null;
  if (_gritBreakdown is EqualUnmodifiableListView) return _gritBreakdown;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Optional user-authored note from the Summary "Add note" affordance.
@override final  String? note;

/// Create a copy of Session
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SessionCopyWith<_Session> get copyWith => __$SessionCopyWithImpl<_Session>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Session&&(identical(other.id, id) || other.id == id)&&(identical(other.knifeId, knifeId) || other.knifeId == knifeId)&&(identical(other.knifeName, knifeName) || other.knifeName == knifeName)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.strokes, strokes) || other.strokes == strokes)&&(identical(other.inBandFraction, inBandFraction) || other.inBandFraction == inBandFraction)&&(identical(other.avgDeviationDeg, avgDeviationDeg) || other.avgDeviationDeg == avgDeviationDeg)&&(identical(other.maxDeviationDeg, maxDeviationDeg) || other.maxDeviationDeg == maxDeviationDeg)&&(identical(other.isPersonalBest, isPersonalBest) || other.isPersonalBest == isPersonalBest)&&(identical(other.targetAngleDeg, targetAngleDeg) || other.targetAngleDeg == targetAngleDeg)&&(identical(other.toleranceDeg, toleranceDeg) || other.toleranceDeg == toleranceDeg)&&const DeepCollectionEquality().equals(other._bevelSeries, _bevelSeries)&&const DeepCollectionEquality().equals(other._gritBreakdown, _gritBreakdown)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode => Object.hash(runtimeType,id,knifeId,knifeName,startedAt,duration,strokes,inBandFraction,avgDeviationDeg,maxDeviationDeg,isPersonalBest,targetAngleDeg,toleranceDeg,const DeepCollectionEquality().hash(_bevelSeries),const DeepCollectionEquality().hash(_gritBreakdown),note);

@override
String toString() {
  return 'Session(id: $id, knifeId: $knifeId, knifeName: $knifeName, startedAt: $startedAt, duration: $duration, strokes: $strokes, inBandFraction: $inBandFraction, avgDeviationDeg: $avgDeviationDeg, maxDeviationDeg: $maxDeviationDeg, isPersonalBest: $isPersonalBest, targetAngleDeg: $targetAngleDeg, toleranceDeg: $toleranceDeg, bevelSeries: $bevelSeries, gritBreakdown: $gritBreakdown, note: $note)';
}


}

/// @nodoc
abstract mixin class _$SessionCopyWith<$Res> implements $SessionCopyWith<$Res> {
  factory _$SessionCopyWith(_Session value, $Res Function(_Session) _then) = __$SessionCopyWithImpl;
@override @useResult
$Res call({
 String id, String knifeId, String knifeName, DateTime startedAt, Duration duration, int strokes, double inBandFraction, double avgDeviationDeg, double maxDeviationDeg, bool isPersonalBest, double targetAngleDeg, double toleranceDeg, List<double> bevelSeries, List<GritBreakdown>? gritBreakdown, String? note
});




}
/// @nodoc
class __$SessionCopyWithImpl<$Res>
    implements _$SessionCopyWith<$Res> {
  __$SessionCopyWithImpl(this._self, this._then);

  final _Session _self;
  final $Res Function(_Session) _then;

/// Create a copy of Session
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? knifeId = null,Object? knifeName = null,Object? startedAt = null,Object? duration = null,Object? strokes = null,Object? inBandFraction = null,Object? avgDeviationDeg = null,Object? maxDeviationDeg = null,Object? isPersonalBest = null,Object? targetAngleDeg = null,Object? toleranceDeg = null,Object? bevelSeries = null,Object? gritBreakdown = freezed,Object? note = freezed,}) {
  return _then(_Session(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,knifeId: null == knifeId ? _self.knifeId : knifeId // ignore: cast_nullable_to_non_nullable
as String,knifeName: null == knifeName ? _self.knifeName : knifeName // ignore: cast_nullable_to_non_nullable
as String,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration,strokes: null == strokes ? _self.strokes : strokes // ignore: cast_nullable_to_non_nullable
as int,inBandFraction: null == inBandFraction ? _self.inBandFraction : inBandFraction // ignore: cast_nullable_to_non_nullable
as double,avgDeviationDeg: null == avgDeviationDeg ? _self.avgDeviationDeg : avgDeviationDeg // ignore: cast_nullable_to_non_nullable
as double,maxDeviationDeg: null == maxDeviationDeg ? _self.maxDeviationDeg : maxDeviationDeg // ignore: cast_nullable_to_non_nullable
as double,isPersonalBest: null == isPersonalBest ? _self.isPersonalBest : isPersonalBest // ignore: cast_nullable_to_non_nullable
as bool,targetAngleDeg: null == targetAngleDeg ? _self.targetAngleDeg : targetAngleDeg // ignore: cast_nullable_to_non_nullable
as double,toleranceDeg: null == toleranceDeg ? _self.toleranceDeg : toleranceDeg // ignore: cast_nullable_to_non_nullable
as double,bevelSeries: null == bevelSeries ? _self._bevelSeries : bevelSeries // ignore: cast_nullable_to_non_nullable
as List<double>,gritBreakdown: freezed == gritBreakdown ? _self._gritBreakdown : gritBreakdown // ignore: cast_nullable_to_non_nullable
as List<GritBreakdown>?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
