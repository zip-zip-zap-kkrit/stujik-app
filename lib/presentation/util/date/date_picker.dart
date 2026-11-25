import 'package:date_n_time/date_n_time.dart';
import 'package:flutter/material.dart';
import 'package:flutter_schedule/presentation/util/date/date_picker_card.dart';
import 'package:flutter_solar_icons/linear/alt_arrow_left.dart';
import 'package:flutter_solar_icons/linear/alt_arrow_right.dart';

/// Недельный выбор даты.
///
/// Неделя всегда начинается с понедельника. Точки под датами показывают дни,
/// за которые на сервере реально есть расписание.
class DatePicker extends StatefulWidget {
  final LocalDate selectedDate;
  final LocalDate today;
  final Set<String> availableDates;
  final ValueChanged<LocalDate> onDateSelected;

  const DatePicker({
    super.key,
    required this.selectedDate,
    required this.today,
    required this.availableDates,
    required this.onDateSelected,
  });

  @override
  State<DatePicker> createState() => _DatePickerState();
}

class _DatePickerState extends State<DatePicker> {
  static const List<String> _monthNames = [
    'января',
    'февраля',
    'марта',
    'апреля',
    'мая',
    'июня',
    'июля',
    'августа',
    'сентября',
    'октября',
    'ноября',
    'декабря',
  ];

  static const List<String> _dayNames = [
    'Пн',
    'Вт',
    'Ср',
    'Чт',
    'Пт',
    'Сб',
    'Вс',
  ];

  late LocalDate _monday;

  @override
  void initState() {
    super.initState();
    _monday = _weekStart(widget.selectedDate);
  }

  @override
  void didUpdateWidget(DatePicker oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.selectedDate.toString() != widget.selectedDate.toString()) {
      final monday = _weekStart(widget.selectedDate);
      if (monday.toString() != _monday.toString()) {
        setState(() => _monday = monday);
      }
    }
  }

  LocalDate _weekStart(LocalDate date) {
    return date.minus(date.dayOfWeek.value - 1, ChronoUnit.days);
  }

  void _shiftWeek(int weeks) {
    setState(() {
      _monday = _monday.plus(7 * weeks, ChronoUnit.days);
    });
  }

  bool _isSameDay(LocalDate a, LocalDate b) {
    return a.year == b.year &&
        a.month == b.month &&
        a.dayOfMonth == b.dayOfMonth;
  }

  String _two(int value) => value.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final sunday = _monday.plus(6, ChronoUnit.days);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.0),
          topRight: Radius.circular(24.0),
        ),
        color: Theme.of(context).colorScheme.surfaceContainer,
      ),
      padding: EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 0.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => _shiftWeek(-1),
                tooltip: 'Предыдущая неделя',
                icon: const AltArrowLeftLinearIcon(size: 24.0),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '${_two(_monday.dayOfMonth)} – '
                      '${_two(sunday.dayOfMonth)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '${_monthNames[_monday.month - 1]} ${_monday.year}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _shiftWeek(1),
                tooltip: 'Следующая неделя',
                icon: const AltArrowRightLinearIcon(size: 24.0),
              ),
            ],
          ),
          Row(
            children: List.generate(6, (index) {
              final date = _monday.plus(index, ChronoUnit.days);

              return Expanded(
                child: DatePickerCard(
                  dayName: _dayNames[index],
                  dayNumber: date.dayOfMonth,
                  isSelected: _isSameDay(date, widget.selectedDate),
                  isToday: _isSameDay(date, widget.today),
                  hasSchedule: widget.availableDates.contains(date.toString()),
                  onTap: () => widget.onDateSelected(date),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
