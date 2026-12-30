import 'dart:async';

import 'package:dio/dio.dart';
import 'package:pos_app/core/config/env.dart';
import 'package:pos_app/core/network/auth_interceptor.dart';
import 'package:pos_app/core/network/error_interceptor.dart';
import 'package:pos_app/core/network/server_reachability_provider.dart';
import 'package:pos_app/core/session/session_expired_provider.dart';
import 'package:pos_app/core/storage/token_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'api_client.g.dart';

@Riverpod(keepAlive: true)
TokenStorage tokenStorage(Ref ref) => SecureTokenStorage();

/// Cliente HTTP único de la app. Las pantallas nunca lo usan directamente:
/// solo los datasources de cada feature.
@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final candidates = Env.apiBaseUrls;
  final options = BaseOptions(
    baseUrl: '${candidates.first}${Env.apiPrefix}',
    // Timeouts cortos en conexión para fallar rápido al cambiar de red o caer el servidor.
    connectTimeout: const Duration(seconds: 4),
    sendTimeout: const Duration(seconds: 12),
    receiveTimeout: const Duration(seconds: 12),
    contentType: Headers.jsonContentType,
    responseType: ResponseType.json,
  );
  final dio = Dio(options);
  final refreshDio = Dio(options);
  final probeDio = Dio(
    BaseOptions(
      connectTimeout: const Duration(milliseconds: 1500),
      sendTimeout: const Duration(milliseconds: 1500),
      receiveTimeout: const Duration(milliseconds: 1500),
      validateStatus: (status) => status != null && status < 500,
    ),
  );

  dio.interceptors.addAll([
    AuthInterceptor(
      tokenStorage: ref.watch(tokenStorageProvider),
      refreshDio: refreshDio,
      retryDio: dio,
      onSessionExpired: () => ref.read(sessionExpiredProvider.notifier).notify(),
    ),
    if (candidates.length > 1)
      _BaseUrlFailoverInterceptor(
        candidates: candidates,
        dio: dio,
        refreshDio: refreshDio,
        probeDio: probeDio,
      ),
    ErrorInterceptor(
      onReachabilityChanged: ({required reachable}) {
        ref.read(serverOfflineProvider.notifier).set(offline: !reachable);
      },
    ),
  ]);

  ref.onDispose(() {
    dio.close();
    refreshDio.close();
    probeDio.close();
  });
  return dio;
}

/// Si se configuraron varias URLs (`API_BASE_URL` + `API_FALLBACK_URLS`), busca
/// la primera alcanzable cuando falla la conexión y actualiza `dio` y `refreshDio`.
///
/// Solo reintenta `connectionError` en escrituras (nunca `timeout`) para evitar
/// duplicar peticiones que sí pudieron llegar al servidor.
class _BaseUrlFailoverInterceptor extends Interceptor {
  _BaseUrlFailoverInterceptor({
    required this.candidates,
    required this.dio,
    required this.refreshDio,
    required this.probeDio,
  });

  static const String _retriedKey = 'failover_retried';
  static const Duration _probeCooldown = Duration(seconds: 10);
  static const Set<String> _safeMethods = {'GET', 'HEAD', 'OPTIONS'};

  final List<String> candidates;
  final Dio dio;
  final Dio refreshDio;
  final Dio probeDio;

  Completer<String?>? _probing;
  DateTime? _lastFailedProbeAt;

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    final alreadyRetried = options.extra[_retriedKey] == true;
    final isSafe = _safeMethods.contains(options.method.toUpperCase());
    final canFailover =
        err.response == null &&
        (err.type == DioExceptionType.connectionError ||
            (isSafe && err.type == DioExceptionType.connectionTimeout));

    if (!canFailover || alreadyRetried) {
      handler.next(err);
      return;
    }

    final currentBase = Env.normalizeBaseUrl(
      options.baseUrl.replaceFirst(RegExp('${RegExp.escape(Env.apiPrefix)}\$'), ''),
    );
    final winner = await _findActiveCandidate(currentBase);
    if (winner == null || winner == currentBase) {
      handler.next(err);
      return;
    }

    final fullBaseUrl = '$winner${Env.apiPrefix}';
    dio.options.baseUrl = fullBaseUrl;
    refreshDio.options.baseUrl = fullBaseUrl;
    options
      ..extra[_retriedKey] = true
      ..baseUrl = fullBaseUrl;
    try {
      handler.resolve(await dio.fetch<dynamic>(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  Future<String?> _findActiveCandidate(String failedBase) async {
    final inFlight = _probing;
    if (inFlight != null) return inFlight.future;

    final lastFail = _lastFailedProbeAt;
    if (lastFail != null && DateTime.now().difference(lastFail) < _probeCooldown) {
      return null;
    }

    final completer = Completer<String?>();
    _probing = completer;
    String? winner;
    try {
      for (final candidate in candidates) {
        if (candidate == failedBase) continue;
        try {
          // `auth/me/` sin token responde 401 inmediato sin consultar la BD.
          final response = await probeDio.get<dynamic>('$candidate${Env.apiPrefix}auth/me/');
          if (response.statusCode != null && response.statusCode! < 500) {
            winner = candidate;
            break;
          }
        } on DioException {
          // Probar el siguiente candidato.
        }
      }
      _lastFailedProbeAt = winner == null ? DateTime.now() : null;
    } finally {
      _probing = null;
      completer.complete(winner);
    }
    return winner;
  }
}
