import 'package:date_n_time/date_n_time.dart';
import 'package:flutter_schedule/data/use_cases/notes_repo_use_cases.dart';
import 'package:hive_flutter/hive_flutter.dart';

class NotesRepo implements NotesRepoUseCases {
  static const String _boxName = 'notesBox';

  String _key(LocalDate date, String group) => '${date}_$group';

  @override
  Future<Map<int, String>> getNotes(LocalDate date, String group) async {
    try {
      final box = await Hive.openBox<Map<dynamic, dynamic>>(_boxName);
      final stored = box.get(_key(date, group));

      if (stored == null) return <int, String>{};

      final notes = <int, String>{};
      stored.forEach((key, value) {
        final number = int.tryParse(key.toString());
        if (number == null) return;

        final text = value?.toString() ?? '';
        if (text.isNotEmpty) notes[number] = text;
      });

      return notes;
    } catch (_) {
      // Заметки не должны ломать показ расписания.
      return <int, String>{};
    }
  }

  @override
  Future<Map<int, String>> editNote(
    LocalDate date,
    String group,
    int number,
    String newNote,
  ) async {
    final notes = await getNotes(date, group);

    if (newNote.trim().isEmpty) {
      notes.remove(number);
    } else {
      notes[number] = newNote;
    }

    try {
      final box = await Hive.openBox<Map<dynamic, dynamic>>(_boxName);
      if (notes.isEmpty) {
        await box.delete(_key(date, group));
      } else {
        await box.put(_key(date, group), notes);
      }
    } catch (_) {
      // Изменение не сохранилось, но интерфейс остаётся рабочим.
    }

    return notes;
  }
}
