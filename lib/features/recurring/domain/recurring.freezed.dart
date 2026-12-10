// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recurring.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RecurringRule {

 int get id; String get name; int get accountId; int get amountMinor; TxnCategory get category; Frequency get frequency;/// Occurrence 0. Later ones are computed from it, so a rule that starts on
/// the 31st returns to the 31st after shorter months.
 DateTime get startDate;/// The first occurrence not yet recorded.
 int get nextIndex; bool get subscription; bool get remind; bool get active;
/// Create a copy of RecurringRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecurringRuleCopyWith<RecurringRule> get copyWith => _$RecurringRuleCopyWithImpl<RecurringRule>(this as RecurringRule, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RecurringRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecurringRule&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.amountMinor, _this.amountMinor) || other.amountMinor == _this.amountMinor)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.frequency, _this.frequency) || other.frequency == _this.frequency)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.nextIndex, _this.nextIndex) || other.nextIndex == _this.nextIndex)&&(identical(other.subscription, _this.subscription) || other.subscription == _this.subscription)&&(identical(other.remind, _this.remind) || other.remind == _this.remind)&&(identical(other.active, _this.active) || other.active == _this.active));
}


@override
int get hashCode {
  final _this = this as RecurringRule;
  return Object.hash(runtimeType,_this.id,_this.name,_this.accountId,_this.amountMinor,_this.category,_this.frequency,_this.startDate,_this.nextIndex,_this.subscription,_this.remind,_this.active);
}

@override
String toString() {
  final _this = this as RecurringRule;
  return 'RecurringRule(id: ${_this.id}, name: ${_this.name}, accountId: ${_this.accountId}, amountMinor: ${_this.amountMinor}, category: ${_this.category}, frequency: ${_this.frequency}, startDate: ${_this.startDate}, nextIndex: ${_this.nextIndex}, subscription: ${_this.subscription}, remind: ${_this.remind}, active: ${_this.active})';
}


}

/// @nodoc
abstract mixin class $RecurringRuleCopyWith<$Res>  {
  factory $RecurringRuleCopyWith(RecurringRule value, $Res Function(RecurringRule) _then) = _$RecurringRuleCopyWithImpl;
@useResult
$Res call({
 int id, String name, int accountId, int amountMinor, TxnCategory category, Frequency frequency, DateTime startDate, int nextIndex, bool subscription, bool remind, bool active
});




}
/// @nodoc
class _$RecurringRuleCopyWithImpl<$Res>
    implements $RecurringRuleCopyWith<$Res> {
  _$RecurringRuleCopyWithImpl(this._self, this._then);

  final RecurringRule _self;
  final $Res Function(RecurringRule) _then;

/// Create a copy of RecurringRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? accountId = null,Object? amountMinor = null,Object? category = null,Object? frequency = null,Object? startDate = null,Object? nextIndex = null,Object? subscription = null,Object? remind = null,Object? active = null,}) {
  return _then(RecurringRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as int,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as TxnCategory,frequency: null == frequency ? _self.frequency : frequency // ignore: cast_nullable_to_non_nullable
as Frequency,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,nextIndex: null == nextIndex ? _self.nextIndex : nextIndex // ignore: cast_nullable_to_non_nullable
as int,subscription: null == subscription ? _self.subscription : subscription // ignore: cast_nullable_to_non_nullable
as bool,remind: null == remind ? _self.remind : remind // ignore: cast_nullable_to_non_nullable
as bool,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [RecurringRule].
extension RecurringRulePatterns on RecurringRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecurringRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecurringRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecurringRule value)  $default,){
final _that = this;
switch (_that) {
case _RecurringRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecurringRule value)?  $default,){
final _that = this;
switch (_that) {
case _RecurringRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  int accountId,  int amountMinor,  TxnCategory category,  Frequency frequency,  DateTime startDate,  int nextIndex,  bool subscription,  bool remind,  bool active)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecurringRule() when $default != null:
return $default(_that.id,_that.name,_that.accountId,_that.amountMinor,_that.category,_that.frequency,_that.startDate,_that.nextIndex,_that.subscription,_that.remind,_that.active);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  int accountId,  int amountMinor,  TxnCategory category,  Frequency frequency,  DateTime startDate,  int nextIndex,  bool subscription,  bool remind,  bool active)  $default,) {final _that = this;
switch (_that) {
case _RecurringRule():
return $default(_that.id,_that.name,_that.accountId,_that.amountMinor,_that.category,_that.frequency,_that.startDate,_that.nextIndex,_that.subscription,_that.remind,_that.active);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  int accountId,  int amountMinor,  TxnCategory category,  Frequency frequency,  DateTime startDate,  int nextIndex,  bool subscription,  bool remind,  bool active)?  $default,) {final _that = this;
switch (_that) {
case _RecurringRule() when $default != null:
return $default(_that.id,_that.name,_that.accountId,_that.amountMinor,_that.category,_that.frequency,_that.startDate,_that.nextIndex,_that.subscription,_that.remind,_that.active);case _:
  return null;

}
}

}

/// @nodoc


class _RecurringRule extends RecurringRule {
  const _RecurringRule({this.id = 0, required this.name, required this.accountId, required this.amountMinor, required this.category, required this.frequency, required this.startDate, this.nextIndex = 0, this.subscription = false, this.remind = false, this.active = true}): super._();
  

@override@JsonKey() final  int id;
@override final  String name;
@override final  int accountId;
@override final  int amountMinor;
@override final  TxnCategory category;
@override final  Frequency frequency;
/// Occurrence 0. Later ones are computed from it, so a rule that starts on
/// the 31st returns to the 31st after shorter months.
@override final  DateTime startDate;
/// The first occurrence not yet recorded.
@override@JsonKey() final  int nextIndex;
@override@JsonKey() final  bool subscription;
@override@JsonKey() final  bool remind;
@override@JsonKey() final  bool active;

/// Create a copy of RecurringRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecurringRuleCopyWith<_RecurringRule> get copyWith => __$RecurringRuleCopyWithImpl<_RecurringRule>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecurringRule&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.category, category) || other.category == category)&&(identical(other.frequency, frequency) || other.frequency == frequency)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.nextIndex, nextIndex) || other.nextIndex == nextIndex)&&(identical(other.subscription, subscription) || other.subscription == subscription)&&(identical(other.remind, remind) || other.remind == remind)&&(identical(other.active, active) || other.active == active));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,accountId,amountMinor,category,frequency,startDate,nextIndex,subscription,remind,active);
}

@override
String toString() {
    return 'RecurringRule(id: $id, name: $name, accountId: $accountId, amountMinor: $amountMinor, category: $category, frequency: $frequency, startDate: $startDate, nextIndex: $nextIndex, subscription: $subscription, remind: $remind, active: $active)';
}


}

/// @nodoc
abstract mixin class _$RecurringRuleCopyWith<$Res> implements $RecurringRuleCopyWith<$Res> {
  factory _$RecurringRuleCopyWith(_RecurringRule value, $Res Function(_RecurringRule) _then) = __$RecurringRuleCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, int accountId, int amountMinor, TxnCategory category, Frequency frequency, DateTime startDate, int nextIndex, bool subscription, bool remind, bool active
});




}
/// @nodoc
class __$RecurringRuleCopyWithImpl<$Res>
    implements _$RecurringRuleCopyWith<$Res> {
  __$RecurringRuleCopyWithImpl(this._self, this._then);

  final _RecurringRule _self;
  final $Res Function(_RecurringRule) _then;

/// Create a copy of RecurringRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? accountId = null,Object? amountMinor = null,Object? category = null,Object? frequency = null,Object? startDate = null,Object? nextIndex = null,Object? subscription = null,Object? remind = null,Object? active = null,}) {
  return _then(_RecurringRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as int,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as TxnCategory,frequency: null == frequency ? _self.frequency : frequency // ignore: cast_nullable_to_non_nullable
as Frequency,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,nextIndex: null == nextIndex ? _self.nextIndex : nextIndex // ignore: cast_nullable_to_non_nullable
as int,subscription: null == subscription ? _self.subscription : subscription // ignore: cast_nullable_to_non_nullable
as bool,remind: null == remind ? _self.remind : remind // ignore: cast_nullable_to_non_nullable
as bool,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
