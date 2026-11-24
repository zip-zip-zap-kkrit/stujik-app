import 'package:flutter/material.dart';

class DatePickerCard extends StatelessWidget {
  final String dayName;
  final int dayNumber;
  final bool isSelected;
  final bool isToday;

  /// Есть ли на сервере расписание за этот день.
  final bool hasSchedule;

  final VoidCallback onTap;

  const DatePickerCard({
    super.key,
    required this.dayName,
    required this.dayNumber,
    required this.isSelected,
    required this.isToday,
    required this.hasSchedule,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = isSelected ? colors.surface : colors.onSurfaceVariant;

    return Container(
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        border: isToday && !isSelected
            ? Border.all(
                color: colors.onSurfaceVariant,
                width: 2.0,
                strokeAlign: BorderSide.strokeAlignOutside,
              )
            : null,
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Material(
        animateColor: true,
        color: isSelected
            ? colors.onSurfaceVariant
            : colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16.0),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16.0),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  dayName,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: foreground),
                ),
                const SizedBox(height: 4.0),
                Text(
                  '$dayNumber',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: foreground,
                    height: 1.0,
                  ),
                ),
                const SizedBox(height: 4.0),
                Container(
                  width: 4.0,
                  height: 4.0,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: hasSchedule
                        ? (isSelected ? colors.surface : colors.primary)
                        : Colors.transparent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
