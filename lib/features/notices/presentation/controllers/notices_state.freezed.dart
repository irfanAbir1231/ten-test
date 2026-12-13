// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notices_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticesState {

 List<Notice> get notices; bool get loading; bool get refreshing; bool get unreadOnly; String get category; Set<String> get pending; bool get batchPending; String? get expandedId; String? get retainedId; NoticeFailure? get error; NoticeEvent? get event;
/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticesStateCopyWith<NoticesState> get copyWith => _$NoticesStateCopyWithImpl<NoticesState>(this as NoticesState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoticesState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticesState&&const DeepCollectionEquality().equals(other.notices, _this.notices)&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.refreshing, _this.refreshing) || other.refreshing == _this.refreshing)&&(identical(other.unreadOnly, _this.unreadOnly) || other.unreadOnly == _this.unreadOnly)&&(identical(other.category, _this.category) || other.category == _this.category)&&const DeepCollectionEquality().equals(other.pending, _this.pending)&&(identical(other.batchPending, _this.batchPending) || other.batchPending == _this.batchPending)&&(identical(other.expandedId, _this.expandedId) || other.expandedId == _this.expandedId)&&(identical(other.retainedId, _this.retainedId) || other.retainedId == _this.retainedId)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.event, _this.event) || other.event == _this.event));
}


@override
int get hashCode {
  final _this = this as NoticesState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.notices),_this.loading,_this.refreshing,_this.unreadOnly,_this.category,const DeepCollectionEquality().hash(_this.pending),_this.batchPending,_this.expandedId,_this.retainedId,_this.error,_this.event);
}

@override
String toString() {
  final _this = this as NoticesState;
  return 'NoticesState(notices: ${_this.notices}, loading: ${_this.loading}, refreshing: ${_this.refreshing}, unreadOnly: ${_this.unreadOnly}, category: ${_this.category}, pending: ${_this.pending}, batchPending: ${_this.batchPending}, expandedId: ${_this.expandedId}, retainedId: ${_this.retainedId}, error: ${_this.error}, event: ${_this.event})';
}


}

/// @nodoc
abstract mixin class $NoticesStateCopyWith<$Res>  {
  factory $NoticesStateCopyWith(NoticesState value, $Res Function(NoticesState) _then) = _$NoticesStateCopyWithImpl;
@useResult
$Res call({
 List<Notice> notices, bool loading, bool refreshing, bool unreadOnly, String category, Set<String> pending, bool batchPending, String? expandedId, String? retainedId, NoticeFailure? error, NoticeEvent? event
});




}
/// @nodoc
class _$NoticesStateCopyWithImpl<$Res>
    implements $NoticesStateCopyWith<$Res> {
  _$NoticesStateCopyWithImpl(this._self, this._then);

  final NoticesState _self;
  final $Res Function(NoticesState) _then;

/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? notices = null,Object? loading = null,Object? refreshing = null,Object? unreadOnly = null,Object? category = null,Object? pending = null,Object? batchPending = null,Object? expandedId = freezed,Object? retainedId = freezed,Object? error = freezed,Object? event = freezed,}) {
  return _then(NoticesState(
notices: null == notices ? _self.notices : notices // ignore: cast_nullable_to_non_nullable
as List<Notice>,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,refreshing: null == refreshing ? _self.refreshing : refreshing // ignore: cast_nullable_to_non_nullable
as bool,unreadOnly: null == unreadOnly ? _self.unreadOnly : unreadOnly // ignore: cast_nullable_to_non_nullable
as bool,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as Set<String>,batchPending: null == batchPending ? _self.batchPending : batchPending // ignore: cast_nullable_to_non_nullable
as bool,expandedId: freezed == expandedId ? _self.expandedId : expandedId // ignore: cast_nullable_to_non_nullable
as String?,retainedId: freezed == retainedId ? _self.retainedId : retainedId // ignore: cast_nullable_to_non_nullable
as String?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as NoticeFailure?,event: freezed == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as NoticeEvent?,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticesState].
extension NoticesStatePatterns on NoticesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticesState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticesState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticesState value)  $default,){
final _that = this;
switch (_that) {
case _NoticesState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticesState value)?  $default,){
final _that = this;
switch (_that) {
case _NoticesState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Notice> notices,  bool loading,  bool refreshing,  bool unreadOnly,  String category,  Set<String> pending,  bool batchPending,  String? expandedId,  String? retainedId,  NoticeFailure? error,  NoticeEvent? event)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticesState() when $default != null:
return $default(_that.notices,_that.loading,_that.refreshing,_that.unreadOnly,_that.category,_that.pending,_that.batchPending,_that.expandedId,_that.retainedId,_that.error,_that.event);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Notice> notices,  bool loading,  bool refreshing,  bool unreadOnly,  String category,  Set<String> pending,  bool batchPending,  String? expandedId,  String? retainedId,  NoticeFailure? error,  NoticeEvent? event)  $default,) {final _that = this;
switch (_that) {
case _NoticesState():
return $default(_that.notices,_that.loading,_that.refreshing,_that.unreadOnly,_that.category,_that.pending,_that.batchPending,_that.expandedId,_that.retainedId,_that.error,_that.event);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Notice> notices,  bool loading,  bool refreshing,  bool unreadOnly,  String category,  Set<String> pending,  bool batchPending,  String? expandedId,  String? retainedId,  NoticeFailure? error,  NoticeEvent? event)?  $default,) {final _that = this;
switch (_that) {
case _NoticesState() when $default != null:
return $default(_that.notices,_that.loading,_that.refreshing,_that.unreadOnly,_that.category,_that.pending,_that.batchPending,_that.expandedId,_that.retainedId,_that.error,_that.event);case _:
  return null;

}
}

}

/// @nodoc


class _NoticesState extends NoticesState {
  const _NoticesState({ List<Notice> notices = const [], this.loading = true, this.refreshing = false, this.unreadOnly = false, this.category = 'all',  Set<String> pending = const {}, this.batchPending = false, this.expandedId, this.retainedId, this.error, this.event}): _notices = notices,_pending = pending,super._();
  

 final  List<Notice> _notices;
@override@JsonKey() List<Notice> get notices {
  if (_notices is EqualUnmodifiableListView) return _notices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notices);
}

@override@JsonKey() final  bool loading;
@override@JsonKey() final  bool refreshing;
@override@JsonKey() final  bool unreadOnly;
@override@JsonKey() final  String category;
 final  Set<String> _pending;
@override@JsonKey() Set<String> get pending {
  if (_pending is EqualUnmodifiableSetView) return _pending;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_pending);
}

@override@JsonKey() final  bool batchPending;
@override final  String? expandedId;
@override final  String? retainedId;
@override final  NoticeFailure? error;
@override final  NoticeEvent? event;

/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticesStateCopyWith<_NoticesState> get copyWith => __$NoticesStateCopyWithImpl<_NoticesState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticesState&&const DeepCollectionEquality().equals(other.notices, _notices)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.refreshing, refreshing) || other.refreshing == refreshing)&&(identical(other.unreadOnly, unreadOnly) || other.unreadOnly == unreadOnly)&&(identical(other.category, category) || other.category == category)&&const DeepCollectionEquality().equals(other.pending, _pending)&&(identical(other.batchPending, batchPending) || other.batchPending == batchPending)&&(identical(other.expandedId, expandedId) || other.expandedId == expandedId)&&(identical(other.retainedId, retainedId) || other.retainedId == retainedId)&&(identical(other.error, error) || other.error == error)&&(identical(other.event, event) || other.event == event));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_notices),loading,refreshing,unreadOnly,category,const DeepCollectionEquality().hash(_pending),batchPending,expandedId,retainedId,error,event);
}

@override
String toString() {
    return 'NoticesState(notices: $notices, loading: $loading, refreshing: $refreshing, unreadOnly: $unreadOnly, category: $category, pending: $pending, batchPending: $batchPending, expandedId: $expandedId, retainedId: $retainedId, error: $error, event: $event)';
}


}

/// @nodoc
abstract mixin class _$NoticesStateCopyWith<$Res> implements $NoticesStateCopyWith<$Res> {
  factory _$NoticesStateCopyWith(_NoticesState value, $Res Function(_NoticesState) _then) = __$NoticesStateCopyWithImpl;
@override @useResult
$Res call({
 List<Notice> notices, bool loading, bool refreshing, bool unreadOnly, String category, Set<String> pending, bool batchPending, String? expandedId, String? retainedId, NoticeFailure? error, NoticeEvent? event
});




}
/// @nodoc
class __$NoticesStateCopyWithImpl<$Res>
    implements _$NoticesStateCopyWith<$Res> {
  __$NoticesStateCopyWithImpl(this._self, this._then);

  final _NoticesState _self;
  final $Res Function(_NoticesState) _then;

/// Create a copy of NoticesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? notices = null,Object? loading = null,Object? refreshing = null,Object? unreadOnly = null,Object? category = null,Object? pending = null,Object? batchPending = null,Object? expandedId = freezed,Object? retainedId = freezed,Object? error = freezed,Object? event = freezed,}) {
  return _then(_NoticesState(
notices: null == notices ? _self._notices : notices // ignore: cast_nullable_to_non_nullable
as List<Notice>,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,refreshing: null == refreshing ? _self.refreshing : refreshing // ignore: cast_nullable_to_non_nullable
as bool,unreadOnly: null == unreadOnly ? _self.unreadOnly : unreadOnly // ignore: cast_nullable_to_non_nullable
as bool,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,pending: null == pending ? _self._pending : pending // ignore: cast_nullable_to_non_nullable
as Set<String>,batchPending: null == batchPending ? _self.batchPending : batchPending // ignore: cast_nullable_to_non_nullable
as bool,expandedId: freezed == expandedId ? _self.expandedId : expandedId // ignore: cast_nullable_to_non_nullable
as String?,retainedId: freezed == retainedId ? _self.retainedId : retainedId // ignore: cast_nullable_to_non_nullable
as String?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as NoticeFailure?,event: freezed == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as NoticeEvent?,
  ));
}


}

// dart format on
