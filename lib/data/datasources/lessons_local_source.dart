import 'package:flutter_schedule/data/models/filter_model.dart';
import 'package:flutter_schedule/data/models/lesson_model.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Запись из кэша расписания.
class CachedLessons {
  final List<Lesson> lessons;
  final DateTime savedAt;

  const CachedLessons({required this.lessons, required this.savedAt});

  bool isFresh(Duration ttl) {
    return DateTime.now().difference(savedAt) < ttl;
  }
}

/// Локальный кэш расписания в Hive.
///
/// Кэш привязан к фильтру (тип + значение) и дате, поэтому расписания разных
/// групп и преподавателей не перемешиваются.
class LessonsLocalSource {
  static const String _boxName = 'scheduleCacheBox';

  Box<dynamic>? _box;

  Future<Box<dynamic>> _openBox() async {
    final current = _box;
    if (current != null && current.isOpen) return current;

    final box = await Hive.openBox<dynamic>(_boxName);
    _box = box;
    return box;
  }

  String _key(Filter filter, String date) {
    return '${filter.type}|${filter.value}|$date';
  }

  Future<CachedLessons?> read(Filter filter, String date) async {
    try {
      final box = await _openBox();
      final key = _key(filter, date);

      final raw = box.get('$key.data');
      if (raw is! List) return null;

      final lessons = raw.whereType<Lesson>().toList();
      if (lessons.isEmpty) return null;

      final savedAtMs = box.get('$key.savedAt');
      final savedAt = savedAtMs is int
          ? DateTime.fromMillisecondsSinceEpoch(savedAtMs)
          : DateTime.fromMillisecondsSinceEpoch(0);

      return CachedLessons(lessons: lessons, savedAt: savedAt);
    } catch (_) {
      // Кэш необязателен: при любой проблеме Hive работаем без него.
      return null;
    }
  }

  Future<void> write(Filter filter, String date, List<Lesson> lessons) async {
    if (lessons.isEmpty) return;

    try {
      final box = await _openBox();
      final key = _key(filter, date);

      await box.put('$key.data', lessons);
      await box.put('$key.savedAt', DateTime.now().millisecondsSinceEpoch);
    } catch (_) {
      // Не смогли сохранить кэш — расписание уже показано пользователю.
    }
  }

  Future<void> clear(Filter filter, String date) async {
    try {
      final box = await _openBox();
      final key = _key(filter, date);

      await box.delete('$key.data');
      await box.delete('$key.savedAt');
    } catch (_) {
      // Ничего страшного: старый кэш будет перезаписан.
    }
  }
}
