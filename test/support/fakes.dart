import 'package:date_n_time/date_n_time.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_schedule/data/exceptions/exceptions.dart';
import 'package:flutter_schedule/data/models/filter_model.dart';
import 'package:flutter_schedule/data/models/lesson_model.dart';
import 'package:flutter_schedule/data/models/schedule_result.dart';
import 'package:flutter_schedule/data/use_cases/filter_repo_use_cases.dart';
import 'package:flutter_schedule/data/use_cases/lessons_repo_use_cases.dart';
import 'package:flutter_schedule/data/use_cases/notes_repo_use_cases.dart';
import 'package:flutter_schedule/domain/filters_cubit.dart';
import 'package:flutter_schedule/domain/lessons_cubit.dart';
import 'package:flutter_schedule/domain/notes_cubit.dart';
import 'package:flutter_schedule/presentation/navigation/app_router.dart';
import 'package:flutter_schedule/presentation/pages/schedule_page.dart';

class FakeLessonsRepo implements LessonsRepoUseCases {
  FakeLessonsRepo.success(this.lessons)
    : notFoundLatestDate = null,
      date = '2026-11-20';

  FakeLessonsRepo.notFound(this.notFoundLatestDate)
    : lessons = const [],
      date = null;

  final List<Lesson> lessons;
  final String? notFoundLatestDate;
  final String? date;

  @override
  Future<List<String>> getAvailableDates() async {
    return ['2000-01-01', '2000-01-02'];
  }

  @override
  Future<ScheduleResult> getLessons(LocalDate date, Filter filter) async {
    return _result();
  }

  @override
  Future<ScheduleResult> refreshLessons(LocalDate date, Filter filter) async {
    return _result();
  }

  ScheduleResult _result() {
    final latest = notFoundLatestDate;
    if (latest != null) {
      throw ScheduleNotFoundException(
        'Расписание не найдено. Последняя доступная дата: $latest',
        latest,
      );
    }
    return ScheduleResult(date: date!, lessons: lessons);
  }
}

class FakeFiltersRepo implements FilterRepoUseCases {
  FakeFiltersRepo({Filter? selected})
    : _selected =
          selected ?? const Filter(type: FilterTypes.group, value: '9ПР-2.25');

  static const _groups = [
    Filter(type: FilterTypes.group, value: '9ПР-2.25'),
    Filter(type: FilterTypes.group, value: '9АБД-1.25П'),
  ];

  Filter? _selected;
  final List<Filter> _saved = [];

  @override
  Future<void> deleteFilter(Filter filter) async {
    _saved.removeWhere((item) => item == filter);
  }

  @override
  Future<List<Filter>> getFilters(
    String type, {
    bool forceRefresh = false,
  }) async {
    if (type == FilterTypes.group) return _groups;
    return [
      Filter(
        type: type,
        value: 'Тестовый ${FilterTypes.label(type).toLowerCase()}',
      ),
    ];
  }

  @override
  Future<List<Filter>> getSavedFilters() async {
    return List<Filter>.unmodifiable(_saved);
  }

  @override
  Future<Filter?> getSelectedFilter() async => _selected;

  @override
  Future<void> saveFilter(Filter filter) async {
    if (!_saved.contains(filter)) _saved.add(filter);
  }

  @override
  Future<void> saveSelectedFilter(Filter filter) async {
    _selected = filter;
  }
}

class FakeNotesRepo implements NotesRepoUseCases {
  @override
  Future<Map<int, String>> editNote(
    LocalDate date,
    String group,
    int number,
    String newNote,
  ) async {
    return {number: newNote};
  }

  @override
  Future<Map<int, String>> getNotes(LocalDate date, String group) async {
    return {1: 'Подготовить доклад'};
  }
}

Lesson sampleLesson() {
  return Lesson.fromJson({
    'id': 1,
    'date': '2026-11-20',
    'group': '9ПР-2.25',
    'lessonNumber': 1,
    'number': '1',
    'subject': 'Основы проектной деятельности',
    'teacher': 'Боярская Т.А.',
    'room': '401',
    'DO': 0,
  });
}

List<Lesson> sampleLessons(int count) {
  return List.generate(count, (index) {
    final number = index + 1;
    return Lesson.fromJson({
      'id': number,
      'date': '2000-01-02',
      'group': '9ПР-2.25',
      'lessonNumber': number,
      'number': '$number',
      'subject': 'Пара $number',
      'teacher': 'Преподаватель',
      'room': '${300 + number}',
      'DO': 0,
    });
  });
}

/// Экран расписания без shell — для изолированных тестов страницы.
Widget buildSchedulePageTestApp(LessonsRepoUseCases lessonsRepo) {
  return MaterialApp(
    home: MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => LessonsCubit(lessonsRepo)),
        BlocProvider(create: (_) => FiltersCubit(FakeFiltersRepo())),
        BlocProvider(create: (_) => NotesCubit(FakeNotesRepo())),
      ],
      child: const SchedulePage(),
    ),
  );
}

/// Приложение с настоящим роутером и нижней навигацией.
Widget buildRoutedTestApp(
  LessonsRepoUseCases lessonsRepo, {
  String initialLocation = AppRoutes.schedule,
}) {
  return MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => LessonsCubit(lessonsRepo)),
      BlocProvider(create: (_) => FiltersCubit(FakeFiltersRepo())),
      BlocProvider(create: (_) => NotesCubit(FakeNotesRepo())),
    ],
    child: MaterialApp.router(
      routerConfig: createAppRouter(initialLocation: initialLocation),
    ),
  );
}
