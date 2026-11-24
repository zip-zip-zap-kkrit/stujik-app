import 'package:date_n_time/date_n_time.dart';
import 'package:flutter_schedule/data/datasources/api_client.dart';
import 'package:flutter_schedule/data/datasources/lessons_local_source.dart';
import 'package:flutter_schedule/data/datasources/lessons_remote_source.dart';
import 'package:flutter_schedule/data/exceptions/exceptions.dart';
import 'package:flutter_schedule/data/models/filter_model.dart';
import 'package:flutter_schedule/data/models/schedule_result.dart';
import 'package:flutter_schedule/data/use_cases/lessons_repo_use_cases.dart';

class LessonsRepo implements LessonsRepoUseCases {
  LessonsRepo({
    required ApiClient api,
    LessonsRemoteSource? remote,
    LessonsLocalSource? local,
    this.cacheTtl = const Duration(minutes: 10),
  }) : _api = api,
       _remote = remote ?? LessonsRemoteSource(api: api),
       _local = local ?? LessonsLocalSource();

  final ApiClient _api;
  final LessonsRemoteSource _remote;
  final LessonsLocalSource _local;

  /// Свежесть кэша. После истечения TTL данные запрашиваются заново,
  /// но при сетевой ошибке старый кэш всё равно можно показать.
  final Duration cacheTtl;

  static final RegExp _isoDate = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  @override
  Future<ScheduleResult> getLessons(LocalDate date, Filter filter) async {
    final day = date.toString();
    final cached = await _local.read(filter, day);

    if (cached != null && cached.isFresh(cacheTtl)) {
      return ScheduleResult(
        date: day,
        lessons: cached.lessons,
        fromCache: true,
      );
    }

    try {
      return await _fetchAndCache(day, filter);
    } on ScheduleNotFoundException {
      // 404 — достоверный ответ сервера. Показывать устаревший кэш нельзя.
      rethrow;
    } on BadRequestException {
      rethrow;
    } on NetworkException {
      if (cached == null) rethrow;
      return _cachedResult(cached, day);
    } on ServerException {
      if (cached == null) rethrow;
      return _cachedResult(cached, day);
    } on RateLimitException {
      if (cached == null) rethrow;
      return _cachedResult(cached, day);
    }
  }

  /// При сетевой ошибке можно показать старый кэш, чтобы экран не оставался
  /// пустым. Если кэша нет — ошибка пробрасывается дальше.
  ScheduleResult _cachedResult(CachedLessons cached, String date) {
    return ScheduleResult(date: date, lessons: cached.lessons, fromCache: true);
  }

  @override
  Future<ScheduleResult> refreshLessons(LocalDate date, Filter filter) {
    return _fetchAndCache(date.toString(), filter);
  }

  Future<ScheduleResult> _fetchAndCache(String date, Filter filter) async {
    final result = await _fetch(date, filter);
    await _local.write(filter, date, result.lessons);
    return result;
  }

  Future<ScheduleResult> _fetch(String date, Filter filter) {
    return switch (filter.type) {
      FilterTypes.group => _remote.getLessonsByGroup(
        group: filter.value,
        date: date,
      ),
      FilterTypes.teacher => _remote.getLessonsByTeacher(
        teacher: filter.value,
        date: date,
      ),
      FilterTypes.room => _remote.getLessonsByRoom(
        room: filter.value,
        date: date,
      ),
      _ => throw BadRequestException('Неизвестный тип фильтра: ${filter.type}'),
    };
  }

  @override
  Future<List<String>> getAvailableDates() async {
    final json = await _api.getJson(['getDates']);
    final rawDates = json['dates'];

    if (rawDates is! List) {
      throw const ApiFormatException('В ответе нет списка dates');
    }

    return rawDates
        .map((value) => value.toString())
        .where(_isoDate.hasMatch)
        .toSet()
        .toList()
      ..sort();
  }
}
