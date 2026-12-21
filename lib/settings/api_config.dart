import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Настройки подключения к серверу расписания.
///
/// Адрес хранится вместе со схемой (`http://host:port`). Если пользователь
/// вводит адрес без схемы, она добавляется автоматически.
class ApiConfig extends ChangeNotifier {
  ApiConfig({String? initialBaseUrl})
    : _baseUrl = _normalize(initialBaseUrl ?? defaultBaseUrl);

  static const String _prefsKey = 'api_base_url';

  /// `10.0.2.2` — это `127.0.0.1` хоста из Android-эмулятора.
  /// На desktop сервер обычно доступен на localhost.
  /// Web по умолчанию работает через относительный `/api` на том же домене,
  /// поэтому production-сборка не зависит от localhost и не требует CORS.
  static String get defaultBaseUrl {
    if (kIsWeb) return '/api';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'https://stujik.ninewer.online',
      _ => 'http://127.0.0.1:8000',
    };
  }

  String _baseUrl;

  String get baseUrl => _baseUrl;

  /// Загружает сохранённый адрес. Ошибки чтения не критичны — остаётся
  /// значение по умолчанию.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_prefsKey);
      if (saved != null && saved.trim().isNotEmpty) {
        _baseUrl = _normalize(saved);
        notifyListeners();
      }
    } catch (_) {
      // Настройки недоступны — работаем со значением по умолчанию.
    }
  }

  /// Сохраняет новый адрес сервера.
  ///
  /// Бросает [FormatException], если адрес не удаётся разобрать.
  Future<void> setBaseUrl(String newUrl) async {
    final normalized = _normalize(newUrl);
    if (normalized == _baseUrl) return;

    _baseUrl = normalized;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, normalized);
  }

  /// Собирает URL запроса.
  ///
  /// [pathSegments] кодируются по отдельности, поэтому кириллица и слэш
  /// внутри значения (например, кабинет `318/418`) попадают в URL корректно.
  Uri endpoint(List<String> pathSegments, {Map<String, String>? query}) {
    final base = Uri.parse(_baseUrl);
    final baseSegments = base.pathSegments.where((s) => s.isNotEmpty);
    final params = query == null
        ? null
        : Map<String, String>.fromEntries(
            query.entries.where((entry) => entry.value.isNotEmpty),
          );

    final result = base.replace(
      pathSegments: [...baseSegments, ...pathSegments],
      queryParameters: params == null || params.isEmpty ? null : params,
    );

    // Uri.replace(pathSegments:) теряет ведущий `/` у относительного адреса.
    if (!base.hasScheme && base.path.startsWith('/')) {
      return result.replace(path: '/${result.path}');
    }
    return result;
  }

  static String _normalize(String raw) {
    var value = raw.trim();
    if (value.isEmpty) {
      throw const FormatException('Адрес сервера не может быть пустым');
    }

    // Относительный путь (например, `/api`) используется web-версией на том
    // же домене, что и backend. Протокол-относительные `//host` не принимаем.
    if (value.startsWith('/') && !value.startsWith('//')) {
      final relative = Uri.tryParse(value);
      if (relative == null) {
        throw FormatException('Некорректный адрес сервера: $raw');
      }
      return _withoutTrailingSlash(relative).toString();
    }

    if (!value.contains('://')) {
      value = 'http://$value';
    }

    final uri = Uri.tryParse(value);
    if (uri == null || uri.host.isEmpty) {
      throw FormatException('Некорректный адрес сервера: $raw');
    }

    return _withoutTrailingSlash(uri).toString();
  }

  static Uri _withoutTrailingSlash(Uri uri) {
    final path = uri.path.endsWith('/')
        ? uri.path.substring(0, uri.path.length - 1)
        : uri.path;
    return uri.replace(path: path);
  }
}

/// Глобальный конфиг. Читается сетевым слоем при каждом запросе, поэтому
/// смена адреса сразу применяется без пересоздания репозиториев.
final ApiConfig apiConfig = ApiConfig();
