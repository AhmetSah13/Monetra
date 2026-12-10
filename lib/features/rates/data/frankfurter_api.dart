import 'package:dio/dio.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/money.dart';
import '../domain/rates.dart';

part 'frankfurter_api.freezed.dart';
part 'frankfurter_api.g.dart';

@freezed
abstract class LatestRates with _$LatestRates {
  const factory LatestRates({
    required String date,
    required Map<String, double> rates,
  }) = _LatestRates;

  factory LatestRates.fromJson(Map<String, dynamic> json) =>
      _$LatestRatesFromJson(json);
}

@freezed
abstract class RateSeries with _$RateSeries {
  const factory RateSeries({
    /// yyyy-MM-dd to currency code to rate.
    required Map<String, Map<String, double>> rates,
  }) = _RateSeries;

  factory RateSeries.fromJson(Map<String, dynamic> json) =>
      _$RateSeriesFromJson(json);
}

/// Official public Frankfurter API; no key or account is needed.
class FrankfurterApi {
  FrankfurterApi(this._dio);
  final Dio _dio;

  static final _query = {
    'base': Currency.eur.code,
    'symbols': [
      for (final c in Currency.values)
        if (c != Currency.eur) c.code,
    ].join(','),
  };

  Future<LatestRates> latest() async => LatestRates.fromJson(
    (await _dio.get<Map<String, dynamic>>(
      '/v1/latest',
      queryParameters: _query,
    )).data!,
  );

  Future<RateSeries> series(DateTime from, DateTime to) async =>
      RateSeries.fromJson(
        (await _dio.get<Map<String, dynamic>>(
          '/v1/${dayKey(from)}..${dayKey(to)}',
          queryParameters: _query,
        )).data!,
      );
}
