import 'package:date_n_time/date_n_time.dart';
import 'package:flutter_schedule/data/models/filter_model.dart';
import 'package:flutter_schedule/data/models/schedule_result.dart';

abstract class LessonsRepoUseCases {
  /// Расписание с использованием кэша.
  Future<ScheduleResult> getLessons(LocalDate date, Filter filter);

  /// Принудительное обновление с сервера (pull-to-refresh).
  Future<ScheduleResult> refreshLessons(LocalDate date, Filter filter);

  /// Все даты, за которые на сервере есть базы расписания.
  Future<List<String>> getAvailableDates();
}
