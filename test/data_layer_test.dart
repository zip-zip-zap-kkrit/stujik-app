import 'dart:convert';

import 'package:flutter_schedule/data/datasources/api_client.dart';
import 'package:flutter_schedule/data/datasources/lessons_remote_source.dart';
import 'package:flutter_schedule/data/exceptions/exceptions.dart';
import 'package:flutter_schedule/data/models/lesson_model.dart';
import 'package:flutter_schedule/domain/lessons_state.dart';
import 'package:flutter_schedule/settings/api_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response _jsonResponse(Object data, {int statusCode = 200}) {
  return http.Response.bytes(
    utf8.encode(jsonEncode(data)),
    statusCode,
    headers: {'content-type': 'application/json'},
  );
}

Lesson _lessonJson({
  int lessonNumber = 1,
  String group = '9ПР-2.25',
  String date = '2026-11-24',
}) {
  return Lesson.fromJson({
    'id': 11,
    'date': date,
    'group': group,
    'lessonNumber': lessonNumber,
    'number': '$lessonNumber',
    'subject': 'Основы проектной деятельности',
    'teacher': 'Боярская Т.А.',
    'room': '401',
    'DO': 1,
  });
}

void main() {
  group('Lesson', () {
    test('parses server fields', () {
      final lesson = _lessonJson();

      expect(lesson.id, 11);
      expect(lesson.lessonNumber, 1);
      expect(lesson.number, '1');
      expect(lesson.subject, 'Основы проектной деятельности');
      expect(lesson.teacher, 'Боярская Т.А.');
      expect(lesson.room, '401');
      expect(lesson.isDistance, isTrue);
    });

    test('falls back to number when lessonNumber is missing', () {
      final lesson = Lesson.fromJson({
        'date': '2026-11-24',
        'group': '9ПР-2.25',
        'number': '3',
        'subject': 'Математика',
      });

      expect(lesson.lessonNumber, 3);
      expect(lesson.number, '3');
      expect(lesson.teacher, isEmpty);
      expect(lesson.room, isEmpty);
      expect(lesson.isDistance, isFalse);
    });
  });

  group('LessonsRemoteSource', () {
    test('loads group schedule and encodes cyrillic in path', () async {
      late Uri requested;
      final client = MockClient((request) async {
        requested = request.url;
        return _jsonResponse({
          'date': '2026-11-24',
          'group': '9ПР-2.25',
          'schedule': [
            {
              'id': 11,
              'date': '2026-11-24',
              'group': '9ПР-2.25',
              'lessonNumber': 1,
              'number': '1',
              'subject': 'Основы проектной деятельности',
              'teacher': 'Боярская Т.А.',
              'room': '401',
              'DO': 0,
            },
          ],
        });
      });

      final source = LessonsRemoteSource(api: ApiClient(client: client));
      final result = await source.getLessonsByGroup(
        group: '9ПР-2.25',
        date: '2026-11-24',
      );

      expect(result.date, '2026-11-24');
      expect(result.lessons, hasLength(1));
      expect(result.lessons.single.lessonNumber, 1);
      expect(requested.queryParameters['date'], '2026-11-24');
      expect(requested.pathSegments, ['getLessonByGroup', '9ПР-2.25']);
      expect(requested.toString(), contains('%D0%9F'));
    });

    test('keeps room with slash in a single encoded segment', () async {
      late Uri requested;
      final client = MockClient((request) async {
        requested = request.url;
        return _jsonResponse({
          'date': '2026-11-24',
          'room': '318/418',
          'schedule': <Object>[],
        });
      });

      final source = LessonsRemoteSource(api: ApiClient(client: client));
      await source.getLessonsByRoom(room: '318/418', date: '2026-11-24');

      expect(requested.toString(), contains('318%2F418'));
      expect(requested.pathSegments, ['getLessonByRoom', '318/418']);
    });

    test('uses readable teacher endpoint', () async {
      late Uri requested;
      final client = MockClient((request) async {
        requested = request.url;
        return _jsonResponse({
          'date': '2026-11-20',
          'teacher': 'Кетрова А.А.',
          'schedule': <Object>[],
        });
      });

      final source = LessonsRemoteSource(api: ApiClient(client: client));
      await source.getLessonsByTeacher(
        teacher: 'Кетрова А.А.',
        date: '2026-11-20',
      );

      expect(requested.pathSegments.first, 'getLessonByTeacher');
      expect(requested.pathSegments.last, 'Кетрова А.А.');
    });

    test('404 carries latest date from server detail', () async {
      final client = MockClient((request) async {
        return _jsonResponse({
          'detail':
              'Расписание на 2027-01-01 не найдено. '
              'Последняя доступная дата: 2026-11-24',
        }, statusCode: 404);
      });

      final source = LessonsRemoteSource(api: ApiClient(client: client));

      await expectLater(
        source.getLessonsByGroup(group: '9ПР-2.25', date: '2027-01-01'),
        throwsA(
          isA<ScheduleNotFoundException>().having(
            (error) => error.latestDate,
            'latestDate',
            '2026-11-24',
          ),
        ),
      );
    });

    test('404 without hint does not invent latest date', () async {
      final client = MockClient((request) async {
        return _jsonResponse({
          'detail': 'Расписание на 2027-01-01 не найдено',
        }, statusCode: 404);
      });

      final source = LessonsRemoteSource(api: ApiClient(client: client));

      await expectLater(
        source.getLessonsByGroup(group: '9ПР-2.25', date: '2027-01-01'),
        throwsA(
          isA<ScheduleNotFoundException>().having(
            (error) => error.latestDate,
            'latestDate',
            isNull,
          ),
        ),
      );
    });
  });

  group('ApiConfig', () {
    test('supports relative /api base for same-origin web deployment', () {
      final config = ApiConfig(initialBaseUrl: '/api/');

      expect(config.baseUrl, '/api');
      expect(
        config
            .endpoint(['getGroups'], query: {'date': '2026-11-24'})
            .toString(),
        '/api/getGroups?date=2026-11-24',
      );
      expect(
        config.endpoint(['getLessonByGroup', '9ПР-2.25']).pathSegments,
        ['api', 'getLessonByGroup', '9ПР-2.25'],
      );
    });

    test('keeps absolute backend address for mobile-style configs', () {
      final config = ApiConfig(initialBaseUrl: 'http://10.0.2.2:8000/');

      expect(config.baseUrl, 'http://10.0.2.2:8000');
      expect(
        config.endpoint(['getDates']).toString(),
        'http://10.0.2.2:8000/getDates',
      );
    });
  });

  group('LessonsState.suggestedDate', () {
    test('prefers latest date from 404 detail', () {
      const state = LessonsState(
        requestedDate: '2027-01-01',
        availableDates: ['2026-11-20', '2026-11-24'],
        latestDate: '2026-11-24',
      );

      expect(state.suggestedDate, '2026-11-24');
    });

    test('falls back to next available date', () {
      const state = LessonsState(
        requestedDate: '2026-11-23',
        availableDates: ['2026-11-20', '2026-11-24'],
      );

      expect(state.suggestedDate, '2026-11-24');
    });

    test('returns null when server has no dates', () {
      const state = LessonsState(requestedDate: '2026-11-23');

      expect(state.suggestedDate, isNull);
    });
  });
}
