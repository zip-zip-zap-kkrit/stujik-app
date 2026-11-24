import 'package:flutter_schedule/data/models/filter_model.dart';

enum FiltersStatus { initial, loading, success, error }

class FiltersState {
  final FiltersStatus status;

  /// Тип справочника, который сейчас загружен в [items].
  final String type;

  final List<Filter> items;
  final Filter? selected;

  /// Избранные фильтры (группы, преподаватели, кабинеты).
  final List<Filter> savedFilters;

  final String? errorMessage;

  const FiltersState({
    this.status = FiltersStatus.initial,
    this.type = FilterTypes.group,
    this.items = const [],
    this.selected,
    this.savedFilters = const [],
    this.errorMessage,
  });

  bool isSaved(Filter? filter) {
    return filter != null && savedFilters.contains(filter);
  }

  static const Object _unset = Object();

  FiltersState copyWith({
    FiltersStatus? status,
    String? type,
    List<Filter>? items,
    Object? selected = _unset,
    List<Filter>? savedFilters,
    Object? errorMessage = _unset,
  }) {
    return FiltersState(
      status: status ?? this.status,
      type: type ?? this.type,
      items: items ?? this.items,
      selected: identical(selected, _unset)
          ? this.selected
          : selected as Filter?,
      savedFilters: savedFilters ?? this.savedFilters,
      errorMessage: identical(errorMessage, _unset)
          ? this.errorMessage
          : errorMessage as String?,
    );
  }
}
