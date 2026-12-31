import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pos_app/core/domain/enums.dart';
import 'package:pos_app/features/exchange_rate/domain/entities/exchange_rate.dart';

/// Tasa activa guardada en caché local junto al momento en que se consultó.
typedef CachedActiveRate = ({ExchangeRate rate, DateTime fetchedAt});

/// Tasa BCV guardada en caché local junto al momento en que se consultó.
typedef CachedBcvRate = ({BcvRate rate, DateTime fetchedAt});

/// Recuerda la última tasa vista por tienda en el dispositivo y guarda la caché
/// local ligera (tasa activa por tienda, BCV compartida, catálogo y cola offline).
abstract interface class RateNoticeStorage {
  /// Id y valor (string decimal) de la última tasa vista en la tienda, o `null`.
  Future<({int id, String rate})?> read({required String branchCode});
  Future<void> save({required String branchCode, required int id, required String rate});

  Future<CachedActiveRate?> readCachedActiveRate({required String branchCode});
  Future<void> saveCachedActiveRate(
    ExchangeRate rate, {
    required String branchCode,
    required DateTime fetchedAt,
  });

  Future<CachedBcvRate?> readCachedBcvRate();
  Future<void> saveCachedBcvRate(BcvRate rate, {required DateTime fetchedAt});

  Future<String?> readCachedJson(String key);
  Future<void> saveCachedJson(String key, String jsonPayload);
  Future<void> deleteCachedJson(String key);
}

class SecureRateNoticeStorage implements RateNoticeStorage {
  SecureRateNoticeStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _bcvRateKey = 'cached_bcv_rate';
  static String _lastSeenKey(String branchCode) => 'last_seen_rate_$branchCode';
  static String _activeRateKey(String branchCode) => 'cached_active_rate_$branchCode';

  /// Límite de tamaño para no frenar el Keystore con catálogos muy grandes.
  static const int maxCachedJsonBytes = 256 * 1024;

  final FlutterSecureStorage _storage;

  @override
  Future<({int id, String rate})?> read({required String branchCode}) async {
    final parts = (await _storage.read(key: _lastSeenKey(branchCode)))?.split('|');
    if (parts == null || parts.length != 2) return null;
    final id = int.tryParse(parts[0]);
    return id == null ? null : (id: id, rate: parts[1]);
  }

  @override
  Future<void> save({required String branchCode, required int id, required String rate}) =>
      _storage.write(key: _lastSeenKey(branchCode), value: '$id|$rate');

  @override
  Future<CachedActiveRate?> readCachedActiveRate({required String branchCode}) async {
    final raw = await _storage.read(key: _activeRateKey(branchCode));
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic>) return null;
      final fetchedAt = DateTime.tryParse(map['fetched_at'] as String? ?? '');
      final rate = Decimal.tryParse(map['usd_to_ves_rate'] as String? ?? '');
      final createdAt = DateTime.tryParse(map['created_at'] as String? ?? '');
      if (fetchedAt == null || rate == null || createdAt == null) return null;
      final effective = map['effective_date'] as String?;
      return (
        rate: ExchangeRate(
          id: map['id'] as int,
          rate: rate,
          source: RateSource.fromApi(map['source'] as String),
          effectiveDate: effective == null ? null : DateTime.tryParse(effective),
          createdBy: map['created_by'] as int?,
          createdAt: createdAt,
        ),
        fetchedAt: fetchedAt.toUtc(),
      );
    } on Object {
      return null;
    }
  }

  @override
  Future<void> saveCachedActiveRate(
    ExchangeRate rate, {
    required String branchCode,
    required DateTime fetchedAt,
  }) {
    final payload = jsonEncode({
      'id': rate.id,
      'usd_to_ves_rate': rate.rate.toString(),
      'source': rate.source.apiValue,
      'effective_date': rate.effectiveDate?.toIso8601String(),
      'created_by': rate.createdBy,
      'created_at': rate.createdAt.toUtc().toIso8601String(),
      'fetched_at': fetchedAt.toUtc().toIso8601String(),
    });
    return _storage.write(key: _activeRateKey(branchCode), value: payload);
  }

  @override
  Future<CachedBcvRate?> readCachedBcvRate() async {
    final raw = await _storage.read(key: _bcvRateKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic>) return null;
      final fetchedAt = DateTime.tryParse(map['fetched_at'] as String? ?? '');
      final rate = Decimal.tryParse(map['rate'] as String? ?? '');
      final updatedAt = DateTime.tryParse(map['updated_at'] as String? ?? '');
      if (fetchedAt == null || rate == null || updatedAt == null) return null;
      return (rate: BcvRate(rate: rate, updatedAt: updatedAt), fetchedAt: fetchedAt.toUtc());
    } on Object {
      return null;
    }
  }

  @override
  Future<void> saveCachedBcvRate(BcvRate rate, {required DateTime fetchedAt}) {
    final payload = jsonEncode({
      'rate': rate.rate.toString(),
      'updated_at': rate.updatedAt.toUtc().toIso8601String(),
      'fetched_at': fetchedAt.toUtc().toIso8601String(),
    });
    return _storage.write(key: _bcvRateKey, value: payload);
  }

  @override
  Future<String?> readCachedJson(String key) => _storage.read(key: key);

  @override
  Future<void> saveCachedJson(String key, String jsonPayload) async {
    if (utf8.encode(jsonPayload).length > maxCachedJsonBytes) return;
    await _storage.write(key: key, value: jsonPayload);
  }

  @override
  Future<void> deleteCachedJson(String key) => _storage.delete(key: key);
}

/// Almacén volátil para tests.
class InMemoryRateNoticeStorage implements RateNoticeStorage {
  InMemoryRateNoticeStorage([({int id, String rate})? initial]) {
    if (initial != null) _lastSeen['VILLA_LIBERTAD'] = initial;
  }

  final Map<String, ({int id, String rate})> _lastSeen = {};
  final Map<String, CachedActiveRate> _activeRates = {};
  CachedBcvRate? cachedBcvRate;
  final Map<String, String> jsonCache = {};

  ({int id, String rate})? get value => _lastSeen['VILLA_LIBERTAD'];
  set value(({int id, String rate})? next) {
    if (next == null) {
      _lastSeen.remove('VILLA_LIBERTAD');
    } else {
      _lastSeen['VILLA_LIBERTAD'] = next;
    }
  }

  @override
  Future<({int id, String rate})?> read({required String branchCode}) async =>
      _lastSeen[branchCode];

  @override
  Future<void> save({required String branchCode, required int id, required String rate}) async =>
      _lastSeen[branchCode] = (id: id, rate: rate);

  @override
  Future<CachedActiveRate?> readCachedActiveRate({required String branchCode}) async =>
      _activeRates[branchCode];

  @override
  Future<void> saveCachedActiveRate(
    ExchangeRate rate, {
    required String branchCode,
    required DateTime fetchedAt,
  }) async {
    _activeRates[branchCode] = (rate: rate, fetchedAt: fetchedAt.toUtc());
  }

  @override
  Future<CachedBcvRate?> readCachedBcvRate() async => cachedBcvRate;

  @override
  Future<void> saveCachedBcvRate(BcvRate rate, {required DateTime fetchedAt}) async {
    cachedBcvRate = (rate: rate, fetchedAt: fetchedAt.toUtc());
  }

  @override
  Future<String?> readCachedJson(String key) async => jsonCache[key];

  @override
  Future<void> saveCachedJson(String key, String jsonPayload) async => jsonCache[key] = jsonPayload;

  @override
  Future<void> deleteCachedJson(String key) async => jsonCache.remove(key);
}
