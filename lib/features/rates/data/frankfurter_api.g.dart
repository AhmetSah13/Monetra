// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'frankfurter_api.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LatestRates _$LatestRatesFromJson(Map<String, dynamic> json) => _LatestRates(
  date: json['date'] as String,
  rates: (json['rates'] as Map<String, dynamic>).map(
    (k, e) => MapEntry(k, (e as num).toDouble()),
  ),
);

Map<String, dynamic> _$LatestRatesToJson(_LatestRates instance) =>
    <String, dynamic>{'date': instance.date, 'rates': instance.rates};

_RateSeries _$RateSeriesFromJson(Map<String, dynamic> json) => _RateSeries(
  rates: (json['rates'] as Map<String, dynamic>).map(
    (k, e) => MapEntry(
      k,
      (e as Map<String, dynamic>).map(
        (k, e) => MapEntry(k, (e as num).toDouble()),
      ),
    ),
  ),
);

Map<String, dynamic> _$RateSeriesToJson(_RateSeries instance) =>
    <String, dynamic>{'rates': instance.rates};
