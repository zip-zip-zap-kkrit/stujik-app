import 'package:bloc/bloc.dart';
import 'package:date_n_time/date_n_time.dart';
import 'package:flutter_schedule/data/use_cases/notes_repo_use_cases.dart';

/// Заметки к парам.
///
/// Состояние — плоская карта `group|lessonNumber -> текст`, чтобы на одном
/// экране могли отображаться пары разных групп (расписание преподавателя
/// или кабинета).
class NotesCubit extends Cubit<Map<String, String>> {
  NotesCubit(this._notesRepo) : super(const {});

  final NotesRepoUseCases _notesRepo;

  static String keyFor(String group, int lessonNumber) {
    return '$group|$lessonNumber';
  }

  Future<void> loadNotes(LocalDate date, Iterable<String> groups) async {
    final result = <String, String>{};
    final uniqueGroups = groups.toSet();

    for (final group in uniqueGroups) {
      final notes = await _notesRepo.getNotes(date, group);
      notes.forEach((number, text) {
        if (text.isNotEmpty) {
          result[keyFor(group, number)] = text;
        }
      });
    }

    if (!isClosed) emit(result);
  }

  Future<void> editNote(
    LocalDate date,
    String group,
    int lessonNumber,
    String text,
  ) async {
    await _notesRepo.editNote(date, group, lessonNumber, text);

    final updated = Map<String, String>.from(state);
    final key = keyFor(group, lessonNumber);
    if (text.trim().isEmpty) {
      updated.remove(key);
    } else {
      updated[key] = text;
    }

    if (!isClosed) emit(updated);
  }
}
