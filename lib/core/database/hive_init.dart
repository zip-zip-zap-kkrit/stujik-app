import 'package:flutter_schedule/data/models/filter_model.dart';
import 'package:flutter_schedule/data/models/lesson_model.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Инициализация Hive.
///
/// Адаптеры регистрируются один раз, данные на диске не удаляются: кэш
/// расписания и заметки должны переживать перезапуск приложения.
Future<void> initHive() async {
  await Hive.initFlutter();

  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(LessonAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(FilterAdapter());
  }
}
