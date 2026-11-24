import 'package:bloc/bloc.dart';
import 'package:date_n_time/date_n_time.dart';
import 'package:flutter_schedule/data/exceptions/exceptions.dart';
import 'package:flutter_schedule/data/models/filter_model.dart';
import 'package:flutter_schedule/data/use_cases/lessons_repo_use_cases.dart';
import 'package:flutter_schedule/domain/lessons_state.dart';

class LessonsCubit extends Cubit<LessonsState> {
  LessonsCubit(this._lessonsRepo) : super(const LessonsState());

  final LessonsRepoUseCases _lessonsRepo;

  int _requestId = 0;

  /// Подтягивает список доступных дат и выбирает стартовую.
  ///
  /// Если сегодняшняя дата есть на сервере — выбирается она. Иначе берётся
  /// ближайшая прошедшая дата, а если расписание только в будущем — первая
  /// доступная. Возвращает `null`, если дат на сервере нет вообще.
  Future<String?> resolveInitialDate() async {
    var dates = state.availableDates;

    try {
      dates = await _lessonsRepo.getAvailableDates();
    } catch (_) {
      // Список дат не критичен для старта: ниже сработает обычная
      // обработка ошибок загрузки расписания.
    }

    if (!isClosed) {
      emit(state.copyWith(availableDates: dates));
    }

    return _pickInitialDate(dates, LocalDate.now().toString());
  }

  static String? _pickInitialDate(List<String> dates, String today) {
    if (dates.isEmpty) return null;
    if (dates.contains(today)) return today;

    final earlier = dates.where((date) => date.compareTo(today) < 0).toList();
    if (earlier.isNotEmpty) return earlier.last;

    return dates.first;
  }

  Future<void> loadSchedule(LocalDate date, Filter filter) {
    return _load(date, filter, refresh: false);
  }

  Future<void> refreshSchedule(LocalDate date, Filter filter) {
    return _load(date, filter, refresh: true);
  }

  Future<void> _load(
    LocalDate date,
    Filter filter, {
    required bool refresh,
  }) async {
    final requestId = ++_requestId;
    final requested = date.toString();
    final sameRequest =
        state.requestedDate == requested && state.filter == filter;

    emit(
      state.copyWith(
        status: LessonsStatus.loading,
        requestedDate: requested,
        filter: filter,
        lessons: sameRequest || refresh ? state.lessons : const [],
        errorMessage: null,
        latestDate: null,
        fromCache: false,
      ),
    );

    try {
      final result = refresh
          ? await _lessonsRepo.refreshLessons(date, filter)
          : await _lessonsRepo.getLessons(date, filter);

      if (isClosed || requestId != _requestId) return;

      emit(
        state.copyWith(
          status: LessonsStatus.success,
          lessons: result.lessons,
          date: result.date,
          fromCache: result.fromCache,
          errorMessage: null,
          latestDate: null,
        ),
      );
    } on ScheduleNotFoundException catch (error) {
      final dates = await _reloadDates();
      if (isClosed || requestId != _requestId) return;

      emit(
        state.copyWith(
          status: LessonsStatus.notFound,
          errorMessage: error.message,
          latestDate: error.latestDate,
          availableDates: dates,
          fromCache: false,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed || requestId != _requestId) return;

      emit(
        state.copyWith(
          status: LessonsStatus.error,
          errorMessage: _messageFor(error),
          fromCache: false,
        ),
      );
    } catch (_) {
      if (isClosed || requestId != _requestId) return;

      emit(
        state.copyWith(
          status: LessonsStatus.error,
          errorMessage: 'Не удалось загрузить расписание',
          fromCache: false,
        ),
      );
    }
  }

  Future<List<String>> _reloadDates() async {
    try {
      return await _lessonsRepo.getAvailableDates();
    } catch (_) {
      return state.availableDates;
    }
  }

  String _messageFor(ApiException error) {
    return switch (error) {
      NetworkException(:final message) => message,
      ServerException() => 'Сервер временно недоступен',
      RateLimitException(:final message) => message,
      UnauthorizedException() => 'Сервер отклонил запрос',
      BadRequestException(:final message) => message,
      ApiFormatException(:final message) => message,
      _ => error.message,
    };
  }
}
