// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'frankfurter_api.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LatestRates {

 String get date; Map<String, double> get rates;
/// Create a copy of LatestRates
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LatestRatesCopyWith<LatestRates> get copyWith => _$LatestRatesCopyWithImpl<LatestRates>(this as LatestRates, _$identity);

  /// Serializes this LatestRates to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LatestRates;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LatestRates&&(identical(other.date, _this.date) || other.date == _this.date)&&const DeepCollectionEquality().equals(other.rates, _this.rates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LatestRates;
  return Object.hash(runtimeType,_this.date,const DeepCollectionEquality().hash(_this.rates));
}

@override
String toString() {
  final _this = this as LatestRates;
  return 'LatestRates(date: ${_this.date}, rates: ${_this.rates})';
}


}

/// @nodoc
abstract mixin class $LatestRatesCopyWith<$Res>  {
  factory $LatestRatesCopyWith(LatestRates value, $Res Function(LatestRates) _then) = _$LatestRatesCopyWithImpl;
@useResult
$Res call({
 String date, Map<String, double> rates
});




}
/// @nodoc
class _$LatestRatesCopyWithImpl<$Res>
    implements $LatestRatesCopyWith<$Res> {
  _$LatestRatesCopyWithImpl(this._self, this._then);

  final LatestRates _self;
  final $Res Function(LatestRates) _then;

/// Create a copy of LatestRates
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? rates = null,}) {
  return _then(LatestRates(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,rates: null == rates ? _self.rates : rates // ignore: cast_nullable_to_non_nullable
as Map<String, double>,
  ));
}

}


/// Adds pattern-matching-related methods to [LatestRates].
extension LatestRatesPatterns on LatestRates {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LatestRates value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LatestRates() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LatestRates value)  $default,){
final _that = this;
switch (_that) {
case _LatestRates():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LatestRates value)?  $default,){
final _that = this;
switch (_that) {
case _LatestRates() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String date,  Map<String, double> rates)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LatestRates() when $default != null:
return $default(_that.date,_that.rates);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String date,  Map<String, double> rates)  $default,) {final _that = this;
switch (_that) {
case _LatestRates():
return $default(_that.date,_that.rates);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String date,  Map<String, double> rates)?  $default,) {final _that = this;
switch (_that) {
case _LatestRates() when $default != null:
return $default(_that.date,_that.rates);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LatestRates implements LatestRates {
  const _LatestRates({required this.date, required  Map<String, double> rates}): _rates = rates;
  factory _LatestRates.fromJson(Map<String, dynamic> json) => _$LatestRatesFromJson(json);

@override final  String date;
 final  Map<String, double> _rates;
@override Map<String, double> get rates {
  if (_rates is EqualUnmodifiableMapView) return _rates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_rates);
}


/// Create a copy of LatestRates
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LatestRatesCopyWith<_LatestRates> get copyWith => __$LatestRatesCopyWithImpl<_LatestRates>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LatestRatesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LatestRates&&(identical(other.date, date) || other.date == date)&&const DeepCollectionEquality().equals(other.rates, _rates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,const DeepCollectionEquality().hash(_rates));
}

@override
String toString() {
    return 'LatestRates(date: $date, rates: $rates)';
}


}

/// @nodoc
abstract mixin class _$LatestRatesCopyWith<$Res> implements $LatestRatesCopyWith<$Res> {
  factory _$LatestRatesCopyWith(_LatestRates value, $Res Function(_LatestRates) _then) = __$LatestRatesCopyWithImpl;
@override @useResult
$Res call({
 String date, Map<String, double> rates
});




}
/// @nodoc
class __$LatestRatesCopyWithImpl<$Res>
    implements _$LatestRatesCopyWith<$Res> {
  __$LatestRatesCopyWithImpl(this._self, this._then);

  final _LatestRates _self;
  final $Res Function(_LatestRates) _then;

/// Create a copy of LatestRates
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? rates = null,}) {
  return _then(_LatestRates(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,rates: null == rates ? _self._rates : rates // ignore: cast_nullable_to_non_nullable
as Map<String, double>,
  ));
}


}


/// @nodoc
mixin _$RateSeries {

/// yyyy-MM-dd to currency code to rate.
 Map<String, Map<String, double>> get rates;
/// Create a copy of RateSeries
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RateSeriesCopyWith<RateSeries> get copyWith => _$RateSeriesCopyWithImpl<RateSeries>(this as RateSeries, _$identity);

  /// Serializes this RateSeries to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RateSeries;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RateSeries&&const DeepCollectionEquality().equals(other.rates, _this.rates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RateSeries;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.rates));
}

@override
String toString() {
  final _this = this as RateSeries;
  return 'RateSeries(rates: ${_this.rates})';
}


}

/// @nodoc
abstract mixin class $RateSeriesCopyWith<$Res>  {
  factory $RateSeriesCopyWith(RateSeries value, $Res Function(RateSeries) _then) = _$RateSeriesCopyWithImpl;
@useResult
$Res call({
 Map<String, Map<String, double>> rates
});




}
/// @nodoc
class _$RateSeriesCopyWithImpl<$Res>
    implements $RateSeriesCopyWith<$Res> {
  _$RateSeriesCopyWithImpl(this._self, this._then);

  final RateSeries _self;
  final $Res Function(RateSeries) _then;

/// Create a copy of RateSeries
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rates = null,}) {
  return _then(RateSeries(
rates: null == rates ? _self.rates : rates // ignore: cast_nullable_to_non_nullable
as Map<String, Map<String, double>>,
  ));
}

}


/// Adds pattern-matching-related methods to [RateSeries].
extension RateSeriesPatterns on RateSeries {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RateSeries value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RateSeries() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RateSeries value)  $default,){
final _that = this;
switch (_that) {
case _RateSeries():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RateSeries value)?  $default,){
final _that = this;
switch (_that) {
case _RateSeries() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, Map<String, double>> rates)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RateSeries() when $default != null:
return $default(_that.rates);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, Map<String, double>> rates)  $default,) {final _that = this;
switch (_that) {
case _RateSeries():
return $default(_that.rates);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, Map<String, double>> rates)?  $default,) {final _that = this;
switch (_that) {
case _RateSeries() when $default != null:
return $default(_that.rates);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RateSeries implements RateSeries {
  const _RateSeries({required  Map<String, Map<String, double>> rates}): _rates = rates;
  factory _RateSeries.fromJson(Map<String, dynamic> json) => _$RateSeriesFromJson(json);

/// yyyy-MM-dd to currency code to rate.
 final  Map<String, Map<String, double>> _rates;
/// yyyy-MM-dd to currency code to rate.
@override Map<String, Map<String, double>> get rates {
  if (_rates is EqualUnmodifiableMapView) return _rates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_rates);
}


/// Create a copy of RateSeries
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RateSeriesCopyWith<_RateSeries> get copyWith => __$RateSeriesCopyWithImpl<_RateSeries>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RateSeriesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RateSeries&&const DeepCollectionEquality().equals(other.rates, _rates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_rates));
}

@override
String toString() {
    return 'RateSeries(rates: $rates)';
}


}

/// @nodoc
abstract mixin class _$RateSeriesCopyWith<$Res> implements $RateSeriesCopyWith<$Res> {
  factory _$RateSeriesCopyWith(_RateSeries value, $Res Function(_RateSeries) _then) = __$RateSeriesCopyWithImpl;
@override @useResult
$Res call({
 Map<String, Map<String, double>> rates
});




}
/// @nodoc
class __$RateSeriesCopyWithImpl<$Res>
    implements _$RateSeriesCopyWith<$Res> {
  __$RateSeriesCopyWithImpl(this._self, this._then);

  final _RateSeries _self;
  final $Res Function(_RateSeries) _then;

/// Create a copy of RateSeries
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rates = null,}) {
  return _then(_RateSeries(
rates: null == rates ? _self._rates : rates // ignore: cast_nullable_to_non_nullable
as Map<String, Map<String, double>>,
  ));
}


}

// dart format on
