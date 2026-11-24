import 'package:flutter_schedule/data/models/filter_model.dart';
import 'package:flutter_schedule/data/models/lesson_model.dart';

enum LessonsStatus { initial, loading, success, notFound, error }

class LessonsState {
  final LessonsStatus status;

  /// Последнее успешно загруженное расписание.
  ///
  /// При ошибке или 404 не очищается, чтобы не терять уже показанные данные.
  final List<Lesson> lessons;

  final String? errorMessage;

  /// Дата, которую запросил пользователь (`YYYY-MM-DD`).
  final String? requestedDate;

  /// Дата, за которую сервер реально отдал данные.
  final String? date;

  /// Все даты, за которые на сервере есть расписание.
  final List<String> availableDates;

  /// Фильтр, для которого загружены [lessons].
  final Filter? filter;

  /// Данные взяты из локального кэша.
  final bool fromCache;

  /// Подсказка последней доступной даты из ответа 404.
  final String? latestDate;

  const LessonsState({
    this.status = LessonsStatus.initial,
    this.lessons = const [],
    this.errorMessage,
    this.requestedDate,
    this.date,
    this.availableDates = const [],
    this.filter,
    this.fromCache = false,
    this.latestDate,
  });

  bool get hasLessons => lessons.isNotEmpty;

  /// Ближайшая дата, которую можно предложить пользователю, если на
  /// выбранный день расписания нет. Не хардкодится: берётся из ответа
  /// сервера (`detail` в 404) или из `/getDates`.
  String? get suggestedDate {
    final target = requestedDate;
    final latest = latestDate;

    if (latest != null && latest != target) return latest;

    if (availableDates.isEmpty) return null;
    if (target == null) return availableDates.last;

    final alternatives = availableDates.where((d) => d != target).toList();
    if (alternatives.isEmpty) return null;

    for (final candidate in alternatives) {
      if (candidate.compareTo(target) > 0) return candidate;
    }

    return alternatives.last;
  }

  static const Object _unset = Object();

  LessonsState copyWith({
    LessonsStatus? status,
    List<Lesson>? lessons,
    Object? errorMessage = _unset,
    Object? requestedDate = _unset,
    Object? date = _unset,
    List<String>? availableDates,
    Object? filter = _unset,
    bool? fromCache,
    Object? latestDate = _unset,
  }) {
    return LessonsState(
      status: status ?? this.status,
      lessons: lessons ?? this.lessons,
      errorMessage: identical(errorMessage, _unset)
          ? this.errorMessage
          : errorMessage as String?,
      requestedDate: identical(requestedDate, _unset)
          ? this.requestedDate
          : requestedDate as String?,
      date: identical(date, _unset) ? this.date : date as String?,
      availableDates: availableDates ?? this.availableDates,
      filter: identical(filter, _unset) ? this.filter : filter as Filter?,
      fromCache: fromCache ?? this.fromCache,
      latestDate: identical(latestDate, _unset)
          ? this.latestDate
          : latestDate as String?,
    );
  }
}
