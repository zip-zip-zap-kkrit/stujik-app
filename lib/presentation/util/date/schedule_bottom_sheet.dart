import 'dart:math' as math;

import 'package:date_n_time/date_n_time.dart';
import 'package:flutter/material.dart';
import 'package:flutter_schedule/data/models/filter_model.dart';
import 'package:flutter_schedule/domain/filters_state.dart';
import 'package:flutter_schedule/presentation/util/date/date_picker.dart';
import 'package:flutter_solar_icons/bold/star.dart';
import 'package:flutter_solar_icons/linear/buildings_2.dart';
import 'package:flutter_solar_icons/linear/filter.dart';
import 'package:flutter_solar_icons/linear/refresh.dart';
import 'package:flutter_solar_icons/linear/star.dart';
import 'package:flutter_solar_icons/linear/user.dart';
import 'package:flutter_solar_icons/linear/users_group_rounded.dart';
import 'package:flutter_solar_icons/linear/alt_arrow_up.dart';
import 'package:flutter_solar_icons/linear/alt_arrow_down.dart';

/// Нижняя панель экрана расписания.
///
/// В свёрнутом виде показывает только недельный datepicker. Потяните панель
/// вверх (или нажмите на ручку), чтобы открыть избранные фильтры и вкладки
/// групп, преподавателей и кабинетов.
class ScheduleBottomSheet extends StatefulWidget {
  final LocalDate selectedDate;
  final LocalDate today;
  final Set<String> availableDates;
  final ValueChanged<LocalDate> onDateSelected;

  final Filter? selectedFilter;
  final FiltersState filtersState;

  /// Активная вкладка типов фильтров: группа, преподаватель или кабинет.
  final String filterType;
  final ValueChanged<String> onFilterTypeChanged;
  final ValueChanged<Filter> onFilterSelected;
  final ValueChanged<Filter> onRemoveFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onReloadFilters;

  final bool expanded;
  final ValueChanged<bool> onExpandedChanged;

  /// Сообщает фактическую высоту панели, чтобы список пар мог
  /// доскроллиться из-под неё.
  final ValueChanged<double> onHeightChanged;

  const ScheduleBottomSheet({
    super.key,
    required this.selectedDate,
    required this.today,
    required this.availableDates,
    required this.onDateSelected,
    required this.selectedFilter,
    required this.filtersState,
    required this.filterType,
    required this.onFilterTypeChanged,
    required this.onFilterSelected,
    required this.onRemoveFavorite,
    required this.onToggleFavorite,
    required this.onReloadFilters,
    required this.expanded,
    required this.onExpandedChanged,
    required this.onHeightChanged,
  });

  @override
  State<ScheduleBottomSheet> createState() => _ScheduleBottomSheetState();
}

class _ScheduleBottomSheetState extends State<ScheduleBottomSheet> {
  static const double _fallbackCollapsedHeight = 190.0;
  static const double _expandedFraction = 0.80;

  final GlobalKey _headerKey = GlobalKey();

  double _collapsedHeight = 0.0;
  double _reportedHeight = 0.0;
  double _targetHeight = 0.0;
  double _dragDelta = 0.0;

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _afterFrame());

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxHeight = constraints.maxHeight;
        final collapsedHeight = _collapsedHeight > 0
            ? _collapsedHeight
            : math.min(_fallbackCollapsedHeight, maxHeight);

        final expandedHeight = math.max(
          collapsedHeight,
          maxHeight * _expandedFraction,
        );

        _targetHeight = widget.expanded ? expandedHeight : collapsedHeight;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          height: _targetHeight,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainer,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(24.0),
            ),
          ),
          child: Column(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.translucent,
                onVerticalDragStart: (_) => _dragDelta = 0,
                onVerticalDragUpdate: _handleDrag,
                child: Column(
                  key: _headerKey,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildHandle(context),
                    DatePicker(
                      selectedDate: widget.selectedDate,
                      today: widget.today,
                      availableDates: widget.availableDates,
                      onDateSelected: widget.onDateSelected,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: widget.expanded
                    ? _buildExpandedContent(context)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        );
      },
    );
  }

  void _afterFrame() {
    if (!mounted) return;

    final renderObject = _headerKey.currentContext?.findRenderObject();
    if (renderObject is RenderBox && renderObject.hasSize) {
      final height = renderObject.size.height;
      if ((height - _collapsedHeight).abs() > 0.5) {
        setState(() => _collapsedHeight = height);
      }
    }

    if ((_targetHeight - _reportedHeight).abs() > 0.5) {
      _reportedHeight = _targetHeight;
      widget.onHeightChanged(_targetHeight);
    }
  }

  void _handleDrag(DragUpdateDetails details) {
    _dragDelta += details.primaryDelta ?? 0;

    if (!widget.expanded && _dragDelta < -24.0) {
      _dragDelta = 0;
      widget.onExpandedChanged(true);
    } else if (widget.expanded && _dragDelta > 24.0) {
      _dragDelta = 0;
      widget.onExpandedChanged(false);
    }
  }

  Widget _buildHandle(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Tooltip(
      message: widget.expanded ? 'Свернуть' : 'Избранное и фильтры',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => widget.onExpandedChanged(!widget.expanded),
        child: Semantics(
          button: true,
          label: widget.expanded
              ? 'Свернуть избранное и фильтры'
              : 'Показать избранное и фильтры',
          child: SizedBox(
            height: 30.0,
            child: Center(
              child: AnimatedRotation(
                turns: widget.expanded ? 0 : 0.5,
                duration: Duration(milliseconds: 1000),
                curve: Curves.elasticOut,
                child: AltArrowDownLinearIcon(color: Theme.of(context).colorScheme.onSurfaceVariant, size: 30.0)
                )
              // child: Container(
              //   width: 36.0,
              //   height: 4.0,
              //   decoration: BoxDecoration(
              //     color: colors.onSurfaceVariant.withValues(alpha: 0.35),
              //     borderRadius: BorderRadius.circular(2.0),
              //   ),
              // ),

            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExpandedContent(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final state = widget.filtersState;
    final selected = widget.selectedFilter;
    final favorites = state.savedFilters;
    final isCurrentSaved = state.isSaved(selected);

    final activeType = widget.filterType;
    final items = state.type == activeType ? state.items : const <Filter>[];
    final loading =
        state.type != activeType || state.status == FiltersStatus.loading;
    final hasError =
        state.type == activeType && state.status == FiltersStatus.error;

    return DecoratedBox(
      decoration: BoxDecoration(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 0.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Избранное',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: isCurrentSaved
                      ? 'Убрать из избранного'
                      : 'Добавить в избранное',
                  onPressed: selected == null ? null : widget.onToggleFavorite,
                  icon: isCurrentSaved
                      ? StarBoldIcon(size: 24.0, color: colors.primary)
                      : const StarLinearIcon(size: 24.0),
                ),
              ],
            ),
            if (favorites.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 4.0),
                child: Text(
                  'Пока пусто. Добавьте текущий фильтр звёздочкой выше.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              )
            else
              SizedBox(
                height: 32.0,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: favorites.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8.0),
                  itemBuilder: (context, index) {
                    final filter = favorites[index];
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: InputChip(
                        selectedColor: colors.primaryContainer,
                        disabledColor: colors.primaryContainer,
                        avatar: _iconForType(filter.type, size: 24.0),
                        avatarBorder: CircleBorder(side: BorderSide.none),
                        showCheckmark: false,
                        label: Text(
                          filter.value,
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(height: 1.0),
                        ),
                        selected: filter == selected,
                        onPressed: () => widget.onFilterSelected(filter),
                        onDeleted: () => widget.onRemoveFavorite(filter),
                        deleteIconColor: colors.onSurfaceVariant,
                        side: BorderSide.none,
                        labelStyle: Theme.of(context).textTheme.bodySmall,
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 8.0),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Фильтры',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Обновить список',
                  onPressed: widget.onReloadFilters,
                  icon: const RefreshLinearIcon(size: 20.0),
                ),
              ],
            ),
            const SizedBox(height: 4.0),
            _FilterTypeTabs(
              activeType: activeType,
              onChanged: widget.onFilterTypeChanged,
            ),
            const SizedBox(height: 8.0),
            Expanded(
              child: _buildFilterItems(
                context,
                state,
                activeType,
                items,
                loading,
                hasError,
                selected,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterItems(
    BuildContext context,
    FiltersState state,
    String activeType,
    List<Filter> items,
    bool loading,
    bool hasError,
    Filter? selected,
  ) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (hasError) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              state.errorMessage ??
                  'Не удалось загрузить '
                      '${FilterTypes.pluralLabel(activeType).toLowerCase()}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8.0),
            TextButton.icon(
              onPressed: widget.onReloadFilters,
              icon: const RefreshLinearIcon(size: 16.0),
              label: const Text('Повторить'),
            ),
          ],
        ),
      );
    }

    if (items.isEmpty) {
      return Center(
        child: Text(
          'Список пуст',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 16.0),
      children: [
        Wrap(
          spacing: 8.0,
          runSpacing: 4.0,
          children: [
            for (final item in items)
              ChoiceChip(
                label: Text(item.value),
                selected: item == selected,
                onSelected: (_) => widget.onFilterSelected(item),
                backgroundColor: Theme.of(context).colorScheme.surface,
                side: BorderSide.none,
                labelStyle: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
      ],
    );
  }

  Widget _iconForType(String type, {double size = 20.0}) {
    return switch (type) {
      FilterTypes.group => UsersGroupRoundedLinearIcon(size: size),
      FilterTypes.teacher => UserLinearIcon(size: size),
      FilterTypes.room => Buildings2LinearIcon(size: size),
      _ => FilterLinearIcon(size: size),
    };
  }
}

class _FilterTypeTabs extends StatelessWidget {
  final String activeType;
  final ValueChanged<String> onChanged;

  const _FilterTypeTabs({required this.activeType, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(0.0),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Row(
        children: [
          for (final type in FilterTypes.all)
            Expanded(
              child: _FilterTypeTab(
                type: type,
                selected: type == activeType,
                onTap: () => onChanged(type),
              ),
            ),
        ],
      ),
    );
  }
}

class _FilterTypeTab extends StatelessWidget {
  final String type;
  final bool selected;
  final VoidCallback onTap;

  const _FilterTypeTab({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = selected
        ? colors.onPrimaryContainer
        : colors.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: FilterTypes.pluralLabel(type),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            radius: 150,
            onTap: onTap,
            borderRadius: BorderRadius.circular(12.0),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
              decoration: BoxDecoration(
                color: selected ? colors.primaryContainer : Colors.transparent,
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _iconForType(type, color: foreground),
                  const SizedBox(height: 4.0),
                  Text(
                    FilterTypes.pluralLabel(type),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: foreground,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _iconForType(String type, {Color? color}) {
    return switch (type) {
      FilterTypes.group => UsersGroupRoundedLinearIcon(
        size: 19.0,
        color: color,
      ),
      FilterTypes.teacher => UserLinearIcon(size: 19.0, color: color),
      FilterTypes.room => Buildings2LinearIcon(size: 19.0, color: color),
      _ => FilterLinearIcon(size: 19.0, color: color),
    };
  }
}
