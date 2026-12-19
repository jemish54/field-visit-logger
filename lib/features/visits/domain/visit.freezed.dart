// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'visit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Visit {

/// Client-generated UUID; doubles as the server's idempotency key.
 String get id; String get shopName; Outcome get outcome; String get note; DateTime get createdAt;/// Shop-front photo, relative to the app's photo store.
@_local String? get photoFile;@_local SyncStatus get syncStatus;/// Failed server attempts since the last success or manual retry.
@_local int get attempts;@_local String? get lastError;
/// Create a copy of Visit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VisitCopyWith<Visit> get copyWith => _$VisitCopyWithImpl<Visit>(this as Visit, _$identity);

  /// Serializes this Visit to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Visit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Visit&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.shopName, _this.shopName) || other.shopName == _this.shopName)&&(identical(other.outcome, _this.outcome) || other.outcome == _this.outcome)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.photoFile, _this.photoFile) || other.photoFile == _this.photoFile)&&(identical(other.syncStatus, _this.syncStatus) || other.syncStatus == _this.syncStatus)&&(identical(other.attempts, _this.attempts) || other.attempts == _this.attempts)&&(identical(other.lastError, _this.lastError) || other.lastError == _this.lastError));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Visit;
  return Object.hash(runtimeType,_this.id,_this.shopName,_this.outcome,_this.note,_this.createdAt,_this.photoFile,_this.syncStatus,_this.attempts,_this.lastError);
}

@override
String toString() {
  final _this = this as Visit;
  return 'Visit(id: ${_this.id}, shopName: ${_this.shopName}, outcome: ${_this.outcome}, note: ${_this.note}, createdAt: ${_this.createdAt}, photoFile: ${_this.photoFile}, syncStatus: ${_this.syncStatus}, attempts: ${_this.attempts}, lastError: ${_this.lastError})';
}


}

/// @nodoc
abstract mixin class $VisitCopyWith<$Res>  {
  factory $VisitCopyWith(Visit value, $Res Function(Visit) _then) = _$VisitCopyWithImpl;
@useResult
$Res call({
 String id, String shopName, Outcome outcome, String note, DateTime createdAt,@_local String? photoFile,@_local SyncStatus syncStatus,@_local int attempts,@_local String? lastError
});




}
/// @nodoc
class _$VisitCopyWithImpl<$Res>
    implements $VisitCopyWith<$Res> {
  _$VisitCopyWithImpl(this._self, this._then);

  final Visit _self;
  final $Res Function(Visit) _then;

/// Create a copy of Visit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? shopName = null,Object? outcome = null,Object? note = null,Object? createdAt = null,Object? photoFile = freezed,Object? syncStatus = null,Object? attempts = null,Object? lastError = freezed,}) {
  return _then(Visit(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,shopName: null == shopName ? _self.shopName : shopName // ignore: cast_nullable_to_non_nullable
as String,outcome: null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as Outcome,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,photoFile: freezed == photoFile ? _self.photoFile : photoFile // ignore: cast_nullable_to_non_nullable
as String?,syncStatus: null == syncStatus ? _self.syncStatus : syncStatus // ignore: cast_nullable_to_non_nullable
as SyncStatus,attempts: null == attempts ? _self.attempts : attempts // ignore: cast_nullable_to_non_nullable
as int,lastError: freezed == lastError ? _self.lastError : lastError // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Visit].
extension VisitPatterns on Visit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Visit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Visit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Visit value)  $default,){
final _that = this;
switch (_that) {
case _Visit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Visit value)?  $default,){
final _that = this;
switch (_that) {
case _Visit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String shopName,  Outcome outcome,  String note,  DateTime createdAt, @_local  String? photoFile, @_local  SyncStatus syncStatus, @_local  int attempts, @_local  String? lastError)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Visit() when $default != null:
return $default(_that.id,_that.shopName,_that.outcome,_that.note,_that.createdAt,_that.photoFile,_that.syncStatus,_that.attempts,_that.lastError);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String shopName,  Outcome outcome,  String note,  DateTime createdAt, @_local  String? photoFile, @_local  SyncStatus syncStatus, @_local  int attempts, @_local  String? lastError)  $default,) {final _that = this;
switch (_that) {
case _Visit():
return $default(_that.id,_that.shopName,_that.outcome,_that.note,_that.createdAt,_that.photoFile,_that.syncStatus,_that.attempts,_that.lastError);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String shopName,  Outcome outcome,  String note,  DateTime createdAt, @_local  String? photoFile, @_local  SyncStatus syncStatus, @_local  int attempts, @_local  String? lastError)?  $default,) {final _that = this;
switch (_that) {
case _Visit() when $default != null:
return $default(_that.id,_that.shopName,_that.outcome,_that.note,_that.createdAt,_that.photoFile,_that.syncStatus,_that.attempts,_that.lastError);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Visit implements Visit {
  const _Visit({required this.id, required this.shopName, required this.outcome, required this.note, required this.createdAt, @_local this.photoFile, @_local this.syncStatus = SyncStatus.pending, @_local this.attempts = 0, @_local this.lastError});
  factory _Visit.fromJson(Map<String, dynamic> json) => _$VisitFromJson(json);

/// Client-generated UUID; doubles as the server's idempotency key.
@override final  String id;
@override final  String shopName;
@override final  Outcome outcome;
@override final  String note;
@override final  DateTime createdAt;
/// Shop-front photo, relative to the app's photo store.
@override@_local final  String? photoFile;
@override@_local final  SyncStatus syncStatus;
/// Failed server attempts since the last success or manual retry.
@override@_local final  int attempts;
@override@_local final  String? lastError;

/// Create a copy of Visit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VisitCopyWith<_Visit> get copyWith => __$VisitCopyWithImpl<_Visit>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VisitToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Visit&&(identical(other.id, id) || other.id == id)&&(identical(other.shopName, shopName) || other.shopName == shopName)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&(identical(other.note, note) || other.note == note)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.photoFile, photoFile) || other.photoFile == photoFile)&&(identical(other.syncStatus, syncStatus) || other.syncStatus == syncStatus)&&(identical(other.attempts, attempts) || other.attempts == attempts)&&(identical(other.lastError, lastError) || other.lastError == lastError));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,shopName,outcome,note,createdAt,photoFile,syncStatus,attempts,lastError);
}

@override
String toString() {
    return 'Visit(id: $id, shopName: $shopName, outcome: $outcome, note: $note, createdAt: $createdAt, photoFile: $photoFile, syncStatus: $syncStatus, attempts: $attempts, lastError: $lastError)';
}


}

/// @nodoc
abstract mixin class _$VisitCopyWith<$Res> implements $VisitCopyWith<$Res> {
  factory _$VisitCopyWith(_Visit value, $Res Function(_Visit) _then) = __$VisitCopyWithImpl;
@override @useResult
$Res call({
 String id, String shopName, Outcome outcome, String note, DateTime createdAt,@_local String? photoFile,@_local SyncStatus syncStatus,@_local int attempts,@_local String? lastError
});




}
/// @nodoc
class __$VisitCopyWithImpl<$Res>
    implements _$VisitCopyWith<$Res> {
  __$VisitCopyWithImpl(this._self, this._then);

  final _Visit _self;
  final $Res Function(_Visit) _then;

/// Create a copy of Visit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? shopName = null,Object? outcome = null,Object? note = null,Object? createdAt = null,Object? photoFile = freezed,Object? syncStatus = null,Object? attempts = null,Object? lastError = freezed,}) {
  return _then(_Visit(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,shopName: null == shopName ? _self.shopName : shopName // ignore: cast_nullable_to_non_nullable
as String,outcome: null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as Outcome,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,photoFile: freezed == photoFile ? _self.photoFile : photoFile // ignore: cast_nullable_to_non_nullable
as String?,syncStatus: null == syncStatus ? _self.syncStatus : syncStatus // ignore: cast_nullable_to_non_nullable
as SyncStatus,attempts: null == attempts ? _self.attempts : attempts // ignore: cast_nullable_to_non_nullable
as int,lastError: freezed == lastError ? _self.lastError : lastError // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
