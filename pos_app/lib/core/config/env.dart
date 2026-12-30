/// Configuración inyectada en tiempo de compilación con `--dart-define`.
abstract final class Env {
  static const String _defaultLocalUrl = 'http://localhost:8000';

  /// URL base principal del backend, sin `/api/v1`. Con `adb reverse` es `http://localhost:8000`.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: _defaultLocalUrl,
  );

  /// URLs alternativas separadas por comas (LAN, dominio o fallback), sin `/api/v1`.
  /// Ejemplo: `--dart-define=API_FALLBACK_URLS=https://api.tienda.com,http://192.168.1.50:8000`
  static const String apiFallbackUrls = String.fromEnvironment('API_FALLBACK_URLS');

  /// Prefijo de todas las rutas de la API.
  static const String apiPrefix = '/api/v1/';

  /// `true` si la compilación no recibió ninguna URL distinta del `localhost` por defecto.
  /// En un teléfono físico sin `adb reverse`, `localhost` apunta al propio teléfono.
  static bool get usesLocalhostOnly {
    final urls = apiBaseUrls;
    return urls.length == 1 && _isLocalhost(urls.first);
  }

  /// Lista ordenada y sin duplicados de URLs candidatas (sin barra final).
  static List<String> get apiBaseUrls {
    final seen = <String>{};
    final result = <String>[];
    void add(String raw) {
      final normalized = normalizeBaseUrl(raw);
      if (normalized.isNotEmpty && seen.add(normalized)) result.add(normalized);
    }

    add(apiBaseUrl);
    for (final raw in apiFallbackUrls.split(',')) {
      add(raw);
    }
    // Si se definieron rutas explícitas (LAN/dominio), no intentar localhost por defecto.
    if (result.length > 1) {
      result.removeWhere((url) => _isLocalhost(url) && url == _defaultLocalUrl);
    }
    return List.unmodifiable(result.isEmpty ? const [_defaultLocalUrl] : result);
  }

  /// Quita espacios y barras finales para concatenar `/api/v1/` sin duplicar `/`.
  static String normalizeBaseUrl(String raw) {
    var value = raw.trim();
    while (value.endsWith('/')) {
      value = value.substring(0, value.length - 1);
    }
    return value;
  }

  static bool _isLocalhost(String url) {
    final host = Uri.tryParse(url)?.host.toLowerCase();
    return host == 'localhost' || host == '127.0.0.1';
  }
}
