import 'package:flutter_schedule/data/datasources/api_client.dart';
import 'package:flutter_schedule/data/exceptions/exceptions.dart';
import 'package:flutter_schedule/data/models/filter_model.dart';
import 'package:flutter_schedule/data/use_cases/filter_repo_use_cases.dart';
import 'package:hive_flutter/hive_flutter.dart';

class _CachedFilters {
  final List<Filter> items;
  final DateTime savedAt;

  const _CachedFilters(this.items, this.savedAt);

  bool isFresh(Duration ttl) {
    return DateTime.now().difference(savedAt) < ttl;
  }
}

class FiltersRepository implements FilterRepoUseCases {
  FiltersRepository(this._api);

  static const String _filtersBoxName = 'filtersBox';
  static const String _settingsBoxName = 'settingsBox';
  static const String _selectedKey = 'selectedFilter';
  static const Duration _cacheTtl = Duration(minutes: 10);

  final ApiClient _api;
  final Map<String, _CachedFilters> _cache = {};

  @override
  Future<List<Filter>> getFilters(
    String type, {
    bool forceRefresh = false,
  }) async {
    final cached = _cache[type];
    if (!forceRefresh && cached != null && cached.isFresh(_cacheTtl)) {
      return cached.items;
    }

    final (path, field, valueKey) = switch (type) {
      FilterTypes.group => (['getGroups'], 'groups', 'group'),
      FilterTypes.teacher => (['getAllTeachers'], 'teachers', 'teacher'),
      FilterTypes.room => (['getAllRooms'], 'rooms', 'room'),
      _ => throw BadRequestException('Неизвестный тип фильтра: $type'),
    };

    final json = await _api.getJson(path);
    final rawItems = json[field];
    if (rawItems is! List) {
      throw ApiFormatException('В ответе нет списка $field');
    }

    final items = <Filter>[];
    for (final raw in rawItems) {
      if (raw is! Map) continue;
      final value = raw[valueKey]?.toString().trim() ?? '';
      if (value.isEmpty) continue;
      items.add(Filter(type: type, value: value));
    }

    _cache[type] = _CachedFilters(items, DateTime.now());
    return items;
  }

  @override
  Future<void> saveFilter(Filter filter) async {
    try {
      final box = await Hive.openBox<Filter>(_filtersBoxName);
      await box.put(_key(filter), filter);
    } catch (_) {
      // Избранное не критично для работы приложения.
    }
  }

  @override
  Future<List<Filter>> getSavedFilters() async {
    try {
      final box = await Hive.openBox<Filter>(_filtersBoxName);
      return box.values.toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> deleteFilter(Filter filter) async {
    try {
      final box = await Hive.openBox<Filter>(_filtersBoxName);
      await box.delete(_key(filter));
    } catch (_) {
      // Избранное не критично для работы приложения.
    }
  }

  @override
  Future<Filter?> getSelectedFilter() async {
    try {
      final box = await Hive.openBox<String>(_settingsBoxName);
      final raw = box.get(_selectedKey);
      if (raw == null || raw.isEmpty) return null;

      return Filter.fromJson(raw);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveSelectedFilter(Filter filter) async {
    try {
      final box = await Hive.openBox<String>(_settingsBoxName);
      await box.put(_selectedKey, filter.toJson());
    } catch (_) {
      // Выбор продолжает работать до перезапуска приложения.
    }
  }

  String _key(Filter filter) => '${filter.type}:${filter.value}';
}
