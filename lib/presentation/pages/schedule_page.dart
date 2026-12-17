import 'dart:math' as math;

import 'package:date_n_time/date_n_time.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_schedule/data/models/filter_model.dart';
import 'package:flutter_schedule/domain/filters_cubit.dart';
import 'package:flutter_schedule/domain/lessons_cubit.dart';
import 'package:flutter_schedule/domain/lessons_state.dart';
import 'package:flutter_schedule/domain/notes_cubit.dart';
import 'package:flutter_schedule/presentation/util/date/schedule_bottom_sheet.dart';
import 'package:flutter_schedule/presentation/util/filters/filter_picker.dart';
import 'package:flutter_schedule/presentation/util/schedule/schedule_list.dart';
import 'package:flutter_schedule/presentation/util/settings/server_settings_dialog.dart';
import 'package:flutter_solar_icons/linear/settings.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  LocalDate _selectedDate = LocalDate.now();
  Filter? _filter;
  bool _bootstrapping = true;

  /// Панель с датой/избранным развёрнута вверх.
  bool _sheetExpanded = false;

  /// Активная вкладка фильтров в раскрытой панели.
  String _sheetFilterType = FilterTypes.group;

  /// Текущая высота нижней панели. Нужна, чтобы список пар мог
  /// доскроллиться из-под неё.
  double _sheetHeight = 0.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  /// Загружает справочник фильтров и определяет стартовую дату.
  ///
  /// Стартовая дата не захардкожена: берётся сегодняшний день, если сервер
  /// отдаёт за него расписание, иначе ближайшая доступная дата из `/getDates`.
  Future<void> _bootstrap() async {
    if (!mounted) return;
    setState(() => _bootstrapping = true);

    final filtersCubit = context.read<FiltersCubit>();
    final lessonsCubit = context.read<LessonsCubit>();

    Filter? filter;
    try {
      filter = await filtersCubit.initialize();
    } catch (_) {
      filter = null;
    }

    String? initialDate;
    try {
      initialDate = await lessonsCubit.resolveInitialDate();
    } catch (_) {
      initialDate = null;
    }

    if (!mounted) return;

    LocalDate date;
    try {
      date = initialDate == null
          ? LocalDate.now()
          : LocalDate.parse(initialDate);
    } catch (_) {
      date = LocalDate.now();
    }

    setState(() {
      _filter = filter;
      _selectedDate = date;
      _bootstrapping = false;
      _sheetExpanded = false;
      _sheetFilterType = filter?.type ?? FilterTypes.group;
    });

    if (filter != null) {
      await _load(date, filter);
    }
  }

  Future<void> _load(
    LocalDate date,
    Filter filter, {
    bool refresh = false,
  }) async {
    final lessonsCubit = context.read<LessonsCubit>();
    final notesCubit = context.read<NotesCubit>();

    if (refresh) {
      await lessonsCubit.refreshSchedule(date, filter);
    } else {
      await lessonsCubit.loadSchedule(date, filter);
    }

    if (!mounted) return;
    if (lessonsCubit.state.requestedDate != date.toString()) return;

    final groups = lessonsCubit.state.lessons.map((lesson) => lesson.group);
    await notesCubit.loadNotes(date, groups);
  }

  void _onDateSelected(LocalDate date) {
    setState(() {
      _selectedDate = date;
      _sheetExpanded = false;
    });

    final filter = _filter;
    if (filter != null) {
      _load(date, filter);
    }
  }

  // Оставлено для возврата кнопки выбора фильтра в AppBar.
  // ignore: unused_element
  Future<void> _openFilterPicker() async {
    final selected = await showFilterPicker(context);
    if (selected == null || !mounted) return;

    await _applyFilter(selected);
  }

  /// Применяет выбранный фильтр и сворачивает нижнюю панель.
  Future<void> _applyFilter(Filter filter) async {
    if (_filter == filter) {
      if (_sheetExpanded) {
        setState(() => _sheetExpanded = false);
      }
      return;
    }

    setState(() => _sheetExpanded = false);

    await context.read<FiltersCubit>().select(filter);
    if (!mounted) return;

    setState(() {
      _filter = filter;
      _sheetFilterType = filter.type;
    });
    await _load(_selectedDate, filter);
  }

  void _setSheetExpanded(bool expanded) {
    if (_sheetExpanded == expanded) return;

    setState(() => _sheetExpanded = expanded);

    if (expanded) {
      _ensureSheetData();
    }
  }

  /// Подгружает избранное и активную вкладку фильтров.
  void _ensureSheetData() {
    final filtersCubit = context.read<FiltersCubit>();

    filtersCubit.loadSavedFilters();

    if (filtersCubit.state.type != _sheetFilterType ||
        filtersCubit.state.items.isEmpty) {
      filtersCubit.load(_sheetFilterType);
    }
  }

  void _setSheetFilterType(String type) {
    if (_sheetFilterType == type) return;

    setState(() => _sheetFilterType = type);
    context.read<FiltersCubit>().load(type);
  }

  Future<void> _toggleCurrentFavorite() async {
    final filter = _filter;
    if (filter == null) return;

    await context.read<FiltersCubit>().toggleSavedFilter(filter);
  }

  Future<void> _removeFavorite(Filter filter) async {
    await context.read<FiltersCubit>().removeSavedFilter(filter);
  }

  Future<void> _reloadSheetFilters() async {
    await context.read<FiltersCubit>().load(
      _sheetFilterType,
      forceRefresh: true,
    );
  }

  void _retry() {
    final filter = _filter;
    if (filter == null) {
      _bootstrap();
      return;
    }
    _load(_selectedDate, filter, refresh: true);
  }

  // Оставлено для возврата кнопки настроек сервера в AppBar.
  // ignore: unused_element
  Future<void> _openServerSettings() async {
    final changed = await showServerSettingsDialog(context);
    if (!changed || !mounted) return;

    final filtersCubit = context.read<FiltersCubit>();
    final selected = filtersCubit.state.selected;
    if (selected != null) {
      await filtersCubit.load(selected.type, forceRefresh: true);
    }

    if (!mounted) return;
    await _bootstrap();
  }

  @override
  Widget build(BuildContext context) {
    final lessonsState = context.watch<LessonsCubit>().state;
    final notes = context.watch<NotesCubit>().state;
    final filtersState = context.watch<FiltersCubit>().state;
    final filter = _filter;
    final showDatePicker = !_bootstrapping && filter != null;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: filter == null
            ? Text(
                'Расписание',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Расписание',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    filter.value,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      height: 0.6,
                    ),
                  ),
                ],
              ),
        actions: [
        //   IconButton(
        //     tooltip: 'Выбрать группу, преподавателя или кабинет',
        //     onPressed: _bootstrapping ? null : _openFilterPicker,
        //     icon: const TuningLinearIcon(size: 24.0),
        //   ),
        // IconButton(
        //   tooltip: 'Адрес сервера',
        //   onPressed: _bootstrapping ? null : _openServerSettings,
        //   icon: const SettingsLinearIcon(size: 24.0),
        // ),
        ],
      ),
      body: _bootstrapping
          ? const Center(child: CircularProgressIndicator())
          : filter == null
          ? _buildBootstrapError(filtersState.errorMessage)
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
              child: _buildScheduleArea(lessonsState, notes, filter),
            ),
      bottomSheet: showDatePicker
          ? ScheduleBottomSheet(
              selectedDate: _selectedDate,
              today: LocalDate.now(),
              availableDates: lessonsState.availableDates.toSet(),
              onDateSelected: _onDateSelected,
              selectedFilter: filter,
              filtersState: filtersState,
              filterType: _sheetFilterType,
              onFilterTypeChanged: _setSheetFilterType,
              onFilterSelected: _applyFilter,
              onRemoveFavorite: _removeFavorite,
              onToggleFavorite: _toggleCurrentFavorite,
              onReloadFilters: _reloadSheetFilters,
              expanded: _sheetExpanded,
              onExpandedChanged: _setSheetExpanded,
              onHeightChanged: (height) {
                if (!mounted) return;
                if ((height - _sheetHeight).abs() > 0.5) {
                  setState(() => _sheetHeight = height);
                }
              },
            )
          : null,
    );
  }

  Widget _buildBootstrapError([String? errorMessage]) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 48),
            const SizedBox(height: 12),
            Text(
              errorMessage ?? 'Не удалось загрузить список групп',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Проверьте, что сервер расписания запущен и доступен',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _bootstrap,
              icon: const Icon(Icons.refresh),
              label: const Text('Повторить'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleArea(
    LessonsState state,
    Map<String, String> notes,
    Filter filter,
  ) {
    final banner = state.hasLessons ? _buildBanner(state) : null;

    final children = <Widget>[
      if (state.status == LessonsStatus.loading)
        const LinearProgressIndicator(minHeight: 2.0),
      Expanded(
        child: RefreshIndicator(
          onRefresh: () => _load(_selectedDate, filter, refresh: true),
          child: _buildContent(state, notes),
        ),
      ),
    ];

    if (banner != null) {
      children.insert(1, banner);
    }

    return Column(children: children);
  }

  Widget? _buildBanner(LessonsState state) {
    final isError = state.status == LessonsStatus.error;
    final isNotFound = state.status == LessonsStatus.notFound;
    if (!isError && !isNotFound) return null;

    final colors = Theme.of(context).colorScheme;
    final suggestion = state.suggestedDate;

    final background = isError
        ? colors.errorContainer
        : colors.secondaryContainer;
    final foreground = isError
        ? colors.onErrorContainer
        : colors.onSecondaryContainer;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 4.0),
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.cloud_off_rounded : Icons.event_busy_rounded,
            size: 20,
            color: foreground,
          ),
          const SizedBox(width: 8.0),
          Expanded(
            child: Text(
              state.errorMessage ??
                  (isError
                      ? 'Не удалось обновить расписание'
                      : 'На эту дату расписания пока нет'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: foreground),
            ),
          ),
          if (isNotFound && suggestion != null)
            TextButton(
              onPressed: () => _openSuggestedDate(suggestion),
              child: Text('Открыть ${_shortDate(suggestion)}', style: Theme.of(context).textTheme.displayLarge)
            )
          else if (isError)
            IconButton(
              tooltip: 'Повторить',
              onPressed: _retry,
              color: foreground,
              icon: const Icon(Icons.refresh),
            ),
        ],
      ),
    );
  }

  Widget _buildContent(LessonsState state, Map<String, String> notes) {
    if (state.hasLessons) {
      return ScheduleList(
        lessons: state.lessons,
        notes: notes,
        bottomPadding: _sheetHeight + 16.0,
      );
    }

    switch (state.status) {
      case LessonsStatus.initial:
      case LessonsStatus.loading:
        return _messageView(
          icon: Icons.hourglass_empty_rounded,
          title: 'Загружаем расписание…',
          showProgress: true,
        );

      case LessonsStatus.notFound:
        final suggestion = state.suggestedDate;
        final noDates =
            state.availableDates.isEmpty && state.latestDate == null;

        return _messageView(
          icon: Icons.event_busy_rounded,
          title: noDates
              ? 'Расписание пока не опубликовано'
              : 'На эту дату расписания пока нет',
          message: noDates
              ? 'Сервер ещё не добавил ни одного дня. Проверьте позже.'
              : state.errorMessage,
          action: suggestion == null
              ? FilledButton.icon(
                  onPressed: _retry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Повторить'),
                )
              : FilledButton.tonalIcon(
                  onPressed: () => _openSuggestedDate(suggestion),
                  icon: const Icon(Icons.calendar_month),
                  label: Text('Открыть ${_shortDate(suggestion)}', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight(700))),
                ),
        );

      case LessonsStatus.error:
        return _messageView(
          icon: Icons.cloud_off_rounded,
          title: state.errorMessage ?? 'Не удалось загрузить расписание',
          message: 'Проверьте подключение к серверу и попробуйте снова.',
          action: FilledButton.icon(
            onPressed: _retry,
            icon: const Icon(Icons.refresh),
            label: const Text('Повторить'),
          ),
        );

      case LessonsStatus.success:
        return _messageView(
          icon: Icons.event_available_rounded,
          title: 'Пар нет',
          message: 'На этот день занятий нет.',
        );
    }
  }

  Widget _messageView({
    required IconData icon,
    required String title,
    String? message,
    Widget? action,
    bool showProgress = false,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final visibleHeight = math.max(
          0.0,
          constraints.maxHeight - _sheetHeight,
        );

        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(bottom: _sheetHeight),
          children: [
            SizedBox(
              height: visibleHeight,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (showProgress)
                        const CircularProgressIndicator()
                      else
                        Icon(icon, size: 48),
                      const SizedBox(height: 16.0),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (message != null) ...[
                        const SizedBox(height: 8.0),
                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                      if (action != null) ...[
                        const SizedBox(height: 16.0),
                        action,
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _openSuggestedDate(String isoDate) {
    try {
      _onDateSelected(LocalDate.parse(isoDate));
    } catch (_) {
      // Некорректную дату из ответа просто игнорируем.
    }
  }

  String _shortDate(String isoDate) {
    try {
      final date = LocalDate.parse(isoDate);
      final day = date.dayOfMonth.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      return '$day.$month';
    } catch (_) {
      return isoDate;
    }
  }
}
