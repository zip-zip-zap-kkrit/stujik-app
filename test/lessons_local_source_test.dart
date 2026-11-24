import 'dart:io';

import 'package:flutter_schedule/data/datasources/lessons_local_source.dart';
import 'package:flutter_schedule/data/models/filter_model.dart';
import 'package:flutter_schedule/data/models/lesson_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('schedule_hive_test');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(LessonAdapter());
    }
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test('cache is isolated by filter type, value and date', () async {
    final cache = LessonsLocalSource();
    const filter = Filter(type: FilterTypes.group, value: '9ПР-2.25');

    final lesson = Lesson.fromJson({
      'date': '2026-11-24',
      'group': '9ПР-2.25',
      'lessonNumber': 2,
      'number': '2',
      'subject': 'Математика',
      'DO': 1,
    });

    await cache.write(filter, '2026-11-24', [lesson]);

    final sameQuery = await cache.read(filter, '2026-11-24');
    final otherDate = await cache.read(filter, '2026-11-23');
    final otherFilter = await cache.read(
      const Filter(type: FilterTypes.teacher, value: '9ПР-2.25'),
      '2026-11-24',
    );

    expect(sameQuery?.lessons.single.subject, 'Математика');
    expect(sameQuery?.lessons.single.lessonNumber, 2);
    expect(sameQuery?.lessons.single.isDistance, isTrue);
    expect(otherDate, isNull);
    expect(otherFilter, isNull);
  });
}
