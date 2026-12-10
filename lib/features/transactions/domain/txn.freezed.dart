// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'txn.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Txn {

 int get id; int get accountId; TxnType get type; int get amountMinor; Currency get currency; TxnCategory? get category; String get note; DateTime get date; int? get transferId;
/// Create a copy of Txn
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TxnCopyWith<Txn> get copyWith => _$TxnCopyWithImpl<Txn>(this as Txn, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Txn;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Txn&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.amountMinor, _this.amountMinor) || other.amountMinor == _this.amountMinor)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.transferId, _this.transferId) || other.transferId == _this.transferId));
}


@override
int get hashCode {
  final _this = this as Txn;
  return Object.hash(runtimeType,_this.id,_this.accountId,_this.type,_this.amountMinor,_this.currency,_this.category,_this.note,_this.date,_this.transferId);
}

@override
String toString() {
  final _this = this as Txn;
  return 'Txn(id: ${_this.id}, accountId: ${_this.accountId}, type: ${_this.type}, amountMinor: ${_this.amountMinor}, currency: ${_this.currency}, category: ${_this.category}, note: ${_this.note}, date: ${_this.date}, transferId: ${_this.transferId})';
}


}

/// @nodoc
abstract mixin class $TxnCopyWith<$Res>  {
  factory $TxnCopyWith(Txn value, $Res Function(Txn) _then) = _$TxnCopyWithImpl;
@useResult
$Res call({
 int id, int accountId, TxnType type, int amountMinor, Currency currency, TxnCategory? category, String note, DateTime date, int? transferId
});




}
/// @nodoc
class _$TxnCopyWithImpl<$Res>
    implements $TxnCopyWith<$Res> {
  _$TxnCopyWithImpl(this._self, this._then);

  final Txn _self;
  final $Res Function(Txn) _then;

/// Create a copy of Txn
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? accountId = null,Object? type = null,Object? amountMinor = null,Object? currency = null,Object? category = freezed,Object? note = null,Object? date = null,Object? transferId = freezed,}) {
  return _then(Txn(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TxnType,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as TxnCategory?,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,transferId: freezed == transferId ? _self.transferId : transferId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [Txn].
extension TxnPatterns on Txn {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Txn value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Txn() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Txn value)  $default,){
final _that = this;
switch (_that) {
case _Txn():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Txn value)?  $default,){
final _that = this;
switch (_that) {
case _Txn() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int accountId,  TxnType type,  int amountMinor,  Currency currency,  TxnCategory? category,  String note,  DateTime date,  int? transferId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Txn() when $default != null:
return $default(_that.id,_that.accountId,_that.type,_that.amountMinor,_that.currency,_that.category,_that.note,_that.date,_that.transferId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int accountId,  TxnType type,  int amountMinor,  Currency currency,  TxnCategory? category,  String note,  DateTime date,  int? transferId)  $default,) {final _that = this;
switch (_that) {
case _Txn():
return $default(_that.id,_that.accountId,_that.type,_that.amountMinor,_that.currency,_that.category,_that.note,_that.date,_that.transferId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int accountId,  TxnType type,  int amountMinor,  Currency currency,  TxnCategory? category,  String note,  DateTime date,  int? transferId)?  $default,) {final _that = this;
switch (_that) {
case _Txn() when $default != null:
return $default(_that.id,_that.accountId,_that.type,_that.amountMinor,_that.currency,_that.category,_that.note,_that.date,_that.transferId);case _:
  return null;

}
}

}

/// @nodoc


class _Txn implements Txn {
  const _Txn({this.id = 0, required this.accountId, required this.type, required this.amountMinor, required this.currency, this.category, this.note = '', required this.date, this.transferId});
  

@override@JsonKey() final  int id;
@override final  int accountId;
@override final  TxnType type;
@override final  int amountMinor;
@override final  Currency currency;
@override final  TxnCategory? category;
@override@JsonKey() final  String note;
@override final  DateTime date;
@override final  int? transferId;

/// Create a copy of Txn
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TxnCopyWith<_Txn> get copyWith => __$TxnCopyWithImpl<_Txn>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Txn&&(identical(other.id, id) || other.id == id)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.type, type) || other.type == type)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.category, category) || other.category == category)&&(identical(other.note, note) || other.note == note)&&(identical(other.date, date) || other.date == date)&&(identical(other.transferId, transferId) || other.transferId == transferId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,accountId,type,amountMinor,currency,category,note,date,transferId);
}

@override
String toString() {
    return 'Txn(id: $id, accountId: $accountId, type: $type, amountMinor: $amountMinor, currency: $currency, category: $category, note: $note, date: $date, transferId: $transferId)';
}


}

/// @nodoc
abstract mixin class _$TxnCopyWith<$Res> implements $TxnCopyWith<$Res> {
  factory _$TxnCopyWith(_Txn value, $Res Function(_Txn) _then) = __$TxnCopyWithImpl;
@override @useResult
$Res call({
 int id, int accountId, TxnType type, int amountMinor, Currency currency, TxnCategory? category, String note, DateTime date, int? transferId
});




}
/// @nodoc
class __$TxnCopyWithImpl<$Res>
    implements _$TxnCopyWith<$Res> {
  __$TxnCopyWithImpl(this._self, this._then);

  final _Txn _self;
  final $Res Function(_Txn) _then;

/// Create a copy of Txn
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? accountId = null,Object? type = null,Object? amountMinor = null,Object? currency = null,Object? category = freezed,Object? note = null,Object? date = null,Object? transferId = freezed,}) {
  return _then(_Txn(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TxnType,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as TxnCategory?,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,transferId: freezed == transferId ? _self.transferId : transferId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
