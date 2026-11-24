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
  /// На desktop и web сервер обычно доступен на localhost.
  static String get defaultBaseUrl {
    if (kIsWeb) return 'http://localhost:8000';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'http://10.0.2.2:8000',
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

    return base.replace(
      pathSegments: [...baseSegments, ...pathSegments],
      queryParameters: params == null || params.isEmpty ? null : params,
    );
  }

  static String _normalize(String raw) {
    var value = raw.trim();
    if (value.isEmpty) {
      throw const FormatException('Адрес сервера не может быть пустым');
    }

    if (!value.contains('://')) {
      value = 'http://$value';
    }

    final uri = Uri.tryParse(value);
    if (uri == null || uri.host.isEmpty) {
      throw FormatException('Некорректный адрес сервера: $raw');
    }

    final path = uri.path.endsWith('/')
        ? uri.path.substring(0, uri.path.length - 1)
        : uri.path;

    return uri.replace(path: path).toString();
  }
}

/// Глобальный конфиг. Читается сетевым слоем при каждом запросе, поэтому
/// смена адреса сразу применяется без пересоздания репозиториев.
final ApiConfig apiConfig = ApiConfig();
