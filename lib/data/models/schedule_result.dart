import 'package:flutter_schedule/data/models/lesson_model.dart';

/// Ответ сервера с расписанием.
class ScheduleResult {
  /// Дата, за которую реально отданы данные (поле `date` в ответе).
  final String date;

  final List<Lesson> lessons;

  /// Даты, в которые у преподавателя/кабинета есть занятия.
  /// Сервер отдаёт поле `dates` только в запросах без `?date=`.
  final List<String> availableDates;

  /// Данные взяты из локального кэша.
  final bool fromCache;

  const ScheduleResult({
    required this.date,
    required this.lessons,
    this.availableDates = const [],
    this.fromCache = false,
  });
}
