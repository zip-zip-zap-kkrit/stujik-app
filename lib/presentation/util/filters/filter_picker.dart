import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_schedule/data/models/filter_model.dart';
import 'package:flutter_schedule/domain/filters_cubit.dart';
import 'package:flutter_schedule/domain/filters_state.dart';

/// Открывает выбор группы, преподавателя или кабинета.
Future<Filter?> showFilterPicker(BuildContext context) {
  final filtersCubit = context.read<FiltersCubit>();

  return showModalBottomSheet<Filter>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) {
      return BlocProvider.value(
        value: filtersCubit,
        child: const FilterPickerSheet(),
      );
    },
  );
}

class FilterPickerSheet extends StatefulWidget {
  const FilterPickerSheet({super.key});

  @override
  State<FilterPickerSheet> createState() => _FilterPickerSheetState();
}

class _FilterPickerSheetState extends State<FilterPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  late String _type;

  @override
  void initState() {
    super.initState();
    _type =
        context.read<FiltersCubit>().state.selected?.type ?? FilterTypes.group;
    _ensureLoaded();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _ensureLoaded({bool forceRefresh = false}) {
    final cubit = context.read<FiltersCubit>();
    final state = cubit.state;

    if (forceRefresh || state.type != _type || state.items.isEmpty) {
      cubit.load(_type, forceRefresh: forceRefresh);
    }
  }

  void _changeType(String type) {
    if (type == _type) return;
    setState(() {
      _type = type;
      _searchController.clear();
    });
    _ensureLoaded();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<FiltersCubit>().state;

    final items = state.type == _type ? state.items : const <Filter>[];
    final query = _searchController.text.trim().toLowerCase();
    final visible = query.isEmpty
        ? items
        : items
              .where((item) => item.value.toLowerCase().contains(query))
              .toList();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 0.0, 8.0, 8.0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Выбор · ${FilterTypes.label(_type)}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Обновить список',
                    onPressed: () => _ensureLoaded(forceRefresh: true),
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: SegmentedButton<String>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: FilterTypes.group,
                    label: Text('Группы'),
                  ),
                  ButtonSegment(
                    value: FilterTypes.teacher,
                    label: Text('Преподаватели'),
                  ),
                  ButtonSegment(
                    value: FilterTypes.room,
                    label: Text('Кабинеты'),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (selection) {
                  _changeType(selection.first);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Поиск',
                  border: const OutlineInputBorder(),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Очистить',
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.clear),
                        ),
                ),
              ),
            ),
            Expanded(child: _buildList(context, state, visible)),
          ],
        ),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    FiltersState state,
    List<Filter> items,
  ) {
    if (state.status == FiltersStatus.loading && items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == FiltersStatus.error && items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_rounded, size: 40),
              const SizedBox(height: 12),
              Text(
                state.errorMessage ?? 'Не удалось загрузить список',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => _ensureLoaded(forceRefresh: true),
                icon: const Icon(Icons.refresh),
                label: const Text('Повторить'),
              ),
            ],
          ),
        ),
      );
    }

    if (items.isEmpty) {
      return Center(
        child: Text(
          _searchController.text.isEmpty ? 'Список пуст' : 'Ничего не найдено',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      );
    }

    final selected = state.selected;

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16.0),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final filter = items[index];
        final isSelected = filter == selected;

        return ListTile(
          title: Text(filter.value),
          selected: isSelected,
          trailing: isSelected
              ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
              : null,
          onTap: () => Navigator.of(context).pop(filter),
        );
      },
    );
  }
}
