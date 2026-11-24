import 'package:flutter_schedule/data/datasources/api_client.dart';
import 'package:flutter_schedule/data/exceptions/exceptions.dart';
import 'package:flutter_schedule/data/models/lesson_model.dart';
import 'package:flutter_schedule/data/models/schedule_result.dart';

/// Запросы расписания к серверу.
///
/// Используются только читаемые маршруты (`/getLessonBy...`), дата всегда
/// передаётся query-параметром `?date=YYYY-MM-DD`.
class LessonsRemoteSource {
  LessonsRemoteSource({required this.api});

  final ApiClient api;

  Future<ScheduleResult> getLessonsByGroup({
    required String group,
    required String date,
  }) {
    return _fetch(['getLessonByGroup', group], date);
  }

  Future<ScheduleResult> getLessonsByTeacher({
    required String teacher,
    required String date,
  }) {
    return _fetch(['getLessonByTeacher', teacher], date);
  }

  Future<ScheduleResult> getLessonsByRoom({
    required String room,
    required String date,
  }) {
    return _fetch(['getLessonByRoom', room], date);
  }

  Future<ScheduleResult> _fetch(List<String> path, String date) async {
    final json = await api.getJson(path, query: {'date': date});

    final rawSchedule = json['schedule'];
    if (rawSchedule is! List) {
      throw const ApiFormatException('В ответе нет списка schedule');
    }

    final lessons = <Lesson>[];
    for (final item in rawSchedule) {
      if (item is! Map) {
        throw const ApiFormatException('Некорректная запись расписания');
      }
      lessons.add(Lesson.fromJson(Map<String, dynamic>.from(item)));
    }
    lessons.sort((a, b) => a.lessonNumber.compareTo(b.lessonNumber));

    final rawDates = json['dates'];
    final availableDates = rawDates is List
        ? rawDates.map((value) => value.toString()).toList()
        : const <String>[];

    return ScheduleResult(
      date: json['date']?.toString() ?? date,
      lessons: lessons,
      availableDates: availableDates,
    );
  }
}
