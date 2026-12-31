import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:pos_app/core/currency/money.dart';
import 'package:pos_app/core/network/paginated.dart';
import 'package:pos_app/features/exchange_rate/data/dtos/exchange_rate_dto.dart';

class ExchangeRateRemoteDataSource {
  const ExchangeRateRemoteDataSource(this._dio);

  final Dio _dio;

  Future<ExchangeRateDto> fetchCurrent({required String branchCode}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'exchange-rates/current/',
      queryParameters: {'branch': branchCode},
    );
    return ExchangeRateDto.fromJson(response.data!);
  }

  Future<Paginated<ExchangeRateDto>> fetchHistory({
    required String branchCode,
    required int page,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'exchange-rates/',
      queryParameters: {'branch': branchCode, 'page': page},
    );
    return Paginated.fromJson(response.data!, ExchangeRateDto.fromJson);
  }

  Future<ExchangeRateDto> register(Decimal rate, {required String branchCode}) async {
    final response = await _dio.post<Map<String, dynamic>>(
      'exchange-rates/',
      data: {'branch': branchCode, 'usd_to_ves_rate': rateToApi(rate)},
    );
    return ExchangeRateDto.fromJson(response.data!);
  }

  /// Devuelve la tasa activa y si la sincronización creó una nueva (HTTP 201).
  Future<(ExchangeRateDto, bool)> syncBcv({required String branchCode}) async {
    final response = await _dio.post<Map<String, dynamic>>(
      'exchange-rates/bcv/sync/',
      queryParameters: {'branch': branchCode},
    );
    return (ExchangeRateDto.fromJson(response.data!), response.statusCode == 201);
  }

  Future<PricingSettingsDto> fetchPricingSettings({required String branchCode}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'pricing-settings/',
      queryParameters: {'branch': branchCode},
    );
    return PricingSettingsDto.fromJson(response.data!);
  }

  Future<PricingSettingsDto> updatePricingSettings({
    required String branchCode,
    String? rateMode,
    bool? roundVesUp,
  }) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      'pricing-settings/',
      data: {'branch': branchCode, 'rate_mode': ?rateMode, 'round_ves_up': ?roundVesUp},
    );
    return PricingSettingsDto.fromJson(response.data!);
  }

  Future<BcvRateDto> fetchBcv() async {
    final response = await _dio.get<Map<String, dynamic>>('exchange-rates/bcv/');
    return BcvRateDto.fromJson(response.data!);
  }
}
