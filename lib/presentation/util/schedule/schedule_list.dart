import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_schedule/data/models/lesson_model.dart';
import 'package:flutter_schedule/domain/notes_cubit.dart';
import 'package:flutter_schedule/presentation/util/schedule/schedule_list_item.dart';

class ScheduleList extends StatelessWidget {
  final List<Lesson> lessons;

  /// Заметки в формате `group|lessonNumber -> текст`.
  final Map<String, String> notes;

  /// Нижний отступ списка. Нужен, чтобы последние пары можно было
  /// доскроллить из-под нижней панели/datepicker'а.
  final double bottomPadding;

  const ScheduleList({
    super.key,
    required this.lessons,
    required this.notes,
    this.bottomPadding = 16.0,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(bottom: bottomPadding),
      itemCount: lessons.length,
      itemBuilder: (context, index) {
        final lesson = lessons[index];

        return ScheduleListItem(
              lesson: lesson,
              note: notes[NotesCubit.keyFor(lesson.group, lesson.lessonNumber)],
              index: index,
              count: lessons.length,
            )
            .animate(delay: Duration(milliseconds: index * 20))
            .fadeIn(duration: const Duration(milliseconds: 150))
            .scaleY(
              begin: 0,
              end: 1,
              duration: const Duration(milliseconds: 120),
              curve: Curves.easeOutBack,
              alignment: Alignment.topCenter,
            );
      },
    );
  }
}
