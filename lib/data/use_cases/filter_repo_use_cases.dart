import 'package:flutter_schedule/data/models/filter_model.dart';

abstract class FilterRepoUseCases {
  /// Справочник выбранного типа.
  ///
  /// Для групп используется `/getGroups`, для преподавателей `/getAllTeachers`,
  /// для кабинетов `/getAllRooms`.
  Future<List<Filter>> getFilters(String type, {bool forceRefresh = false});

  /// Сохранить фильтр в избранное.
  Future<void> saveFilter(Filter filter);

  /// Избранные фильтры.
  Future<List<Filter>> getSavedFilters();

  /// Удалить фильтр из избранного.
  Future<void> deleteFilter(Filter filter);

  /// Последний выбранный пользователем фильтр.
  Future<Filter?> getSelectedFilter();

  Future<void> saveSelectedFilter(Filter filter);
}
