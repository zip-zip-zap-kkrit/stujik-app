import 'dart:async';
import 'dart:convert';

import 'package:flutter_schedule/data/exceptions/exceptions.dart';
import 'package:flutter_schedule/settings/api_config.dart';
import 'package:http/http.dart' as http;

/// Тонкая обёртка над `http.Client` для сервера расписания.
///
/// Отвечает за:
/// - кодирование path-параметров (кириллица, пробелы, `/`);
/// - декодирование JSON в UTF-8;
/// - преобразование HTTP-статусов в типизированные исключения.
class ApiClient {
  ApiClient({http.Client? client, this.timeout = const Duration(seconds: 15)})
    : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  static final RegExp _datePattern = RegExp(r'\d{4}-\d{2}-\d{2}');
  static const String _latestDateMarker = 'Последняя доступная дата';

  Uri buildUri(List<String> pathSegments, {Map<String, String>? query}) {
    return apiConfig.endpoint(pathSegments, query: query);
  }

  Future<Map<String, dynamic>> getJson(
    List<String> pathSegments, {
    Map<String, String>? query,
  }) async {
    final uri = buildUri(pathSegments, query: query);

    final http.Response response;
    try {
      response = await _client.get(uri).timeout(Duration(milliseconds: 5000));
    } on TimeoutException {
      throw const NetworkException('Сервер не ответил вовремя');
    } on Exception catch (error) {
      // http.Client на разных платформах оборачивает сетевые ошибки
      // в разные типы, поэтому здесь общий перехват.
      throw NetworkException('Не удалось подключиться к серверу: $error');
    }

    final data = _decode(response);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (data is Map<String, dynamic>) return data;
      if (data is Map) return Map<String, dynamic>.from(data);
      throw const ApiFormatException('Сервер вернул не JSON-объект');
    }

    throw _errorFor(response.statusCode, data);
  }

  Object? _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;

    try {
      // `response.body` использует latin1, если сервер не указал charset.
      // Расписание содержит кириллицу, поэтому декодируем строго как UTF-8.
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      return null;
    }
  }

  ApiException _errorFor(int statusCode, Object? data) {
    final detail = _detail(data);

    if (statusCode >= 500) {
      return ServerException(statusCode, detail);
    }

    return switch (statusCode) {
      400 => BadRequestException(detail ?? 'Некорректный запрос'),
      401 || 403 => UnauthorizedException(detail ?? 'Доступ запрещён'),
      404 => ScheduleNotFoundException(
        detail ?? 'Расписание не найдено',
        _latestDateFrom(detail),
      ),
      413 => BadRequestException(detail ?? 'Слишком большой запрос'),
      429 => RateLimitException(
        detail ?? 'Слишком много запросов. Попробуйте позже',
      ),
      _ => ApiException(detail ?? 'Ошибка сервера: $statusCode'),
    };
  }

  String? _detail(Object? data) {
    if (data is Map) {
      final detail = data['detail'];
      if (detail != null) return detail.toString();
    }
    return null;
  }

  /// Достаёт подсказку из `detail`, например:
  /// "Расписание на 2026-11-23 не найдено. Последняя доступная дата: 2026-11-24".
  ///
  /// Дату берём только из фразы про последнюю доступную дату, чтобы не
  /// перепутать её с датой запроса в других сообщениях.
  String? _latestDateFrom(String? detail) {
    if (detail == null) return null;

    final markerIndex = detail.lastIndexOf(_latestDateMarker);
    if (markerIndex < 0) return null;

    final match = _datePattern.firstMatch(detail.substring(markerIndex));
    return match?.group(0);
  }
}
