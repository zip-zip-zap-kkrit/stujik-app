import 'package:date_n_time/date_n_time.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_schedule/data/models/lesson_model.dart';
import 'package:flutter_schedule/domain/notes_cubit.dart';
import 'package:flutter_schedule/presentation/util/useful/overflow_marquee.dart';
import 'package:flutter_solar_icons/linear/pen_new_square.dart';
import 'package:flutter_schedule/presentation/util/useful/animated_tap_icon.dart';

class ScheduleListItem extends StatelessWidget {
  final Lesson lesson;
  final String? note;
  final int index;
  final int count;

  const ScheduleListItem({
    super.key,
    required this.lesson,
    required this.note,
    required this.index,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final noteText = note?.trim() ?? '';
    final hasNote = noteText.isNotEmpty;

    return GestureDetector(
      // onTap: () => _editNote(context),
      onLongPress: hasNote ? () => _clearNote(context) : null,
      child: AnimatedSize(
        duration: Duration(milliseconds: 200),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutBack,
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(24.0),
          ),
          margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 4.0),
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 45,
                    height: 45,
                    margin: const EdgeInsets.all(4.0),
                    // padding: const EdgeInsets.symmetric(
                    //   horizontal: 12.0,
                    //   vertical: 4.0,
                    // ),
                    decoration: BoxDecoration(
                      color: colors.onSurfaceVariant,
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      lesson.number,
                      style: Theme.of(context).textTheme.headlineLarge
                          ?.copyWith(
                            color: Theme.of(context).colorScheme.surface,
                          ),
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // const SizedBox(height: 4.0),
                        SizedBox(
                          // height: 24,
                          child: Text(
                            lesson.subject,
                            softWrap: true,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                  height: 1.0,
                                ),
                          ),
                        ),
                        if (lesson.teacher.isNotEmpty)
                          SizedBox(
                            // height: 18,
                            child: OverflowMarquee(
                              text: lesson.teacher,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurface,
                                  ),
                            ),
                          ),
                        if (lesson.isDistance)
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              'ДО',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: colors.primary),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  if (lesson.room.isNotEmpty)
                    Container(
                      width: 80,
                      // height: 45,
                      alignment: AlignmentDirectional.center,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4.0,
                        vertical: 4.0,
                      ),
                      // margin: const EdgeInsets.all(4.0),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: Text(
                        lesson.room,
                        style: Theme.of(context).textTheme.headlineLarge
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.surface,
                              height: 1,
                            ),
                        softWrap: true,
                      ),
                    ),
                ],
              ),
              SizedBox(height: 8.0),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedTapIcon(
                    onTap: () => _editNote(context),
                    padding: EdgeInsetsGeometry.symmetric(horizontal: 12.0),
                    pressedScale: .8,
                    icon: PenNewSquareLinearIcon(
                      size: 32,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (hasNote)
                    Expanded(
                      child: SizedBox(
                        // height: 24,
                        child: Text(
                          noteText,
                          softWrap: true,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                                height: 1.0,
                              ),
                        ),
                      ),
                    ),
                  SizedBox.square(dimension: 10),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  LocalDate? _parseDate() {
    try {
      return LocalDate.parse(lesson.date);
    } catch (_) {
      return null;
    }
  }

  Future<void> _editNote(BuildContext context) async {
    final date = _parseDate();
    if (date == null) return;

    final result = await showDialog<String>(
      context: context,
      builder: (_) => _NoteDialog(
        title: 'Заметка · пара ${lesson.number}',
        initialValue: note ?? '',
      ),
    );

    if (result == null || !context.mounted) return;

    await context.read<NotesCubit>().editNote(
      date,
      lesson.group,
      lesson.lessonNumber,
      result.trim(),
    );
  }

  Future<void> _clearNote(BuildContext context) async {
    final date = _parseDate();
    if (date == null) return;

    await context.read<NotesCubit>().editNote(
      date,
      lesson.group,
      lesson.lessonNumber,
      '',
    );
  }
}

class _NoteDialog extends StatefulWidget {
  final String title;
  final String initialValue;

  const _NoteDialog({required this.title, required this.initialValue});

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLines: 4,
        minLines: 1,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'Например: подготовить доклад',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
        if (widget.initialValue.isNotEmpty)
          TextButton(
            onPressed: () => Navigator.of(context).pop(''),
            child: const Text('Удалить'),
          ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('Сохранить'),
        ),
      ],
    );
  }
}
