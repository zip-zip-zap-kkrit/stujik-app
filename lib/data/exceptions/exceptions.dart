/// Базовое исключение слоя данных.
///
/// Все сетевые и серверные ошибки приводятся к этому типу, чтобы UI-слой
/// не зависел от `http` и умел показывать понятное сообщение.
class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => message;
}

/// Не удалось связаться с сервером: нет сети, неверный адрес, таймаут.
class NetworkException extends ApiException {
  const NetworkException([super.message = 'Нет подключения к серверу']);
}

/// Сервер ответил 5xx.
class ServerException extends ApiException {
  final int statusCode;

  const ServerException(this.statusCode, [String? message])
    : super(message ?? 'Сервер временно недоступен');

  @override
  String toString() => 'ServerException($statusCode): $message';
}

/// Сервер ответил 404.
///
/// Для отсутствующей даты сервер присылает подсказку в `detail`, из которой
/// извлекается [latestDate]. Это значение нельзя хардкодить — оно приходит
/// только из API.
class ScheduleNotFoundException extends ApiException {
  final String? latestDate;

  const ScheduleNotFoundException([
    super.message = 'Расписание не найдено',
    this.latestDate,
  ]);
}

/// Сервер ответил 400/413.
class BadRequestException extends ApiException {
  const BadRequestException([super.message = 'Некорректный запрос']);
}

/// Сервер ответил 401/403.
class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message = 'Доступ запрещён']);
}

/// Сервер ответил 429.
class RateLimitException extends ApiException {
  const RateLimitException([
    super.message = 'Слишком много запросов. Попробуйте позже',
  ]);
}

/// Ответ пришёл, но его структура не совпадает с ожидаемой.
class ApiFormatException extends ApiException {
  const ApiFormatException([super.message = 'Сервер вернул неожиданный ответ']);
}
