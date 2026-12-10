// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_preferences.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppPreferences {

 ThemeMode get themeMode; Currency get currency; NumberStyle get numberStyle; AppLanguage get language; DateStyle get dateStyle;
/// Create a copy of AppPreferences
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppPreferencesCopyWith<AppPreferences> get copyWith => _$AppPreferencesCopyWithImpl<AppPreferences>(this as AppPreferences, _$identity);

  /// Serializes this AppPreferences to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppPreferences;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppPreferences&&(identical(other.themeMode, _this.themeMode) || other.themeMode == _this.themeMode)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.numberStyle, _this.numberStyle) || other.numberStyle == _this.numberStyle)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.dateStyle, _this.dateStyle) || other.dateStyle == _this.dateStyle));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppPreferences;
  return Object.hash(runtimeType,_this.themeMode,_this.currency,_this.numberStyle,_this.language,_this.dateStyle);
}

@override
String toString() {
  final _this = this as AppPreferences;
  return 'AppPreferences(themeMode: ${_this.themeMode}, currency: ${_this.currency}, numberStyle: ${_this.numberStyle}, language: ${_this.language}, dateStyle: ${_this.dateStyle})';
}


}

/// @nodoc
abstract mixin class $AppPreferencesCopyWith<$Res>  {
  factory $AppPreferencesCopyWith(AppPreferences value, $Res Function(AppPreferences) _then) = _$AppPreferencesCopyWithImpl;
@useResult
$Res call({
 ThemeMode themeMode, Currency currency, NumberStyle numberStyle, AppLanguage language, DateStyle dateStyle
});




}
/// @nodoc
class _$AppPreferencesCopyWithImpl<$Res>
    implements $AppPreferencesCopyWith<$Res> {
  _$AppPreferencesCopyWithImpl(this._self, this._then);

  final AppPreferences _self;
  final $Res Function(AppPreferences) _then;

/// Create a copy of AppPreferences
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? themeMode = null,Object? currency = null,Object? numberStyle = null,Object? language = null,Object? dateStyle = null,}) {
  return _then(AppPreferences(
themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as ThemeMode,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,numberStyle: null == numberStyle ? _self.numberStyle : numberStyle // ignore: cast_nullable_to_non_nullable
as NumberStyle,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as AppLanguage,dateStyle: null == dateStyle ? _self.dateStyle : dateStyle // ignore: cast_nullable_to_non_nullable
as DateStyle,
  ));
}

}


/// Adds pattern-matching-related methods to [AppPreferences].
extension AppPreferencesPatterns on AppPreferences {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppPreferences value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppPreferences() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppPreferences value)  $default,){
final _that = this;
switch (_that) {
case _AppPreferences():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppPreferences value)?  $default,){
final _that = this;
switch (_that) {
case _AppPreferences() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ThemeMode themeMode,  Currency currency,  NumberStyle numberStyle,  AppLanguage language,  DateStyle dateStyle)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppPreferences() when $default != null:
return $default(_that.themeMode,_that.currency,_that.numberStyle,_that.language,_that.dateStyle);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ThemeMode themeMode,  Currency currency,  NumberStyle numberStyle,  AppLanguage language,  DateStyle dateStyle)  $default,) {final _that = this;
switch (_that) {
case _AppPreferences():
return $default(_that.themeMode,_that.currency,_that.numberStyle,_that.language,_that.dateStyle);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ThemeMode themeMode,  Currency currency,  NumberStyle numberStyle,  AppLanguage language,  DateStyle dateStyle)?  $default,) {final _that = this;
switch (_that) {
case _AppPreferences() when $default != null:
return $default(_that.themeMode,_that.currency,_that.numberStyle,_that.language,_that.dateStyle);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppPreferences implements AppPreferences {
  const _AppPreferences({this.themeMode = ThemeMode.system, this.currency = Currency.lira, this.numberStyle = NumberStyle.automatic, this.language = AppLanguage.system, this.dateStyle = DateStyle.written});
  factory _AppPreferences.fromJson(Map<String, dynamic> json) => _$AppPreferencesFromJson(json);

@override@JsonKey() final  ThemeMode themeMode;
@override@JsonKey() final  Currency currency;
@override@JsonKey() final  NumberStyle numberStyle;
@override@JsonKey() final  AppLanguage language;
@override@JsonKey() final  DateStyle dateStyle;

/// Create a copy of AppPreferences
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppPreferencesCopyWith<_AppPreferences> get copyWith => __$AppPreferencesCopyWithImpl<_AppPreferences>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppPreferencesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppPreferences&&(identical(other.themeMode, themeMode) || other.themeMode == themeMode)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.numberStyle, numberStyle) || other.numberStyle == numberStyle)&&(identical(other.language, language) || other.language == language)&&(identical(other.dateStyle, dateStyle) || other.dateStyle == dateStyle));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,themeMode,currency,numberStyle,language,dateStyle);
}

@override
String toString() {
    return 'AppPreferences(themeMode: $themeMode, currency: $currency, numberStyle: $numberStyle, language: $language, dateStyle: $dateStyle)';
}


}

/// @nodoc
abstract mixin class _$AppPreferencesCopyWith<$Res> implements $AppPreferencesCopyWith<$Res> {
  factory _$AppPreferencesCopyWith(_AppPreferences value, $Res Function(_AppPreferences) _then) = __$AppPreferencesCopyWithImpl;
@override @useResult
$Res call({
 ThemeMode themeMode, Currency currency, NumberStyle numberStyle, AppLanguage language, DateStyle dateStyle
});




}
/// @nodoc
class __$AppPreferencesCopyWithImpl<$Res>
    implements _$AppPreferencesCopyWith<$Res> {
  __$AppPreferencesCopyWithImpl(this._self, this._then);

  final _AppPreferences _self;
  final $Res Function(_AppPreferences) _then;

/// Create a copy of AppPreferences
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? themeMode = null,Object? currency = null,Object? numberStyle = null,Object? language = null,Object? dateStyle = null,}) {
  return _then(_AppPreferences(
themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as ThemeMode,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,numberStyle: null == numberStyle ? _self.numberStyle : numberStyle // ignore: cast_nullable_to_non_nullable
as NumberStyle,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as AppLanguage,dateStyle: null == dateStyle ? _self.dateStyle : dateStyle // ignore: cast_nullable_to_non_nullable
as DateStyle,
  ));
}


}

// dart format on
