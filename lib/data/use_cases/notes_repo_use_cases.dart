import 'package:date_n_time/date_n_time.dart';

abstract class NotesRepoUseCases {
  Future<Map<int, String>> getNotes(LocalDate date, String group);

  Future<Map<int, String>> editNote(
    LocalDate date,
    String group,
    int number,
    String newNote,
  );
}
