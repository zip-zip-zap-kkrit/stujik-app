import 'package:flutter_schedule/data/models/filter_model.dart';

enum FiltersStatus { initial, loading, success, error }

class FiltersState {
  final FiltersStatus status;

  /// Тип справочника, который сейчас загружен в [items].
  final String type;

  final List<Filter> items;
  final Filter? selected;
  final String? errorMessage;

  const FiltersState({
    this.status = FiltersStatus.initial,
    this.type = FilterTypes.group,
    this.items = const [],
    this.selected,
    this.errorMessage,
  });

  static const Object _unset = Object();

  FiltersState copyWith({
    FiltersStatus? status,
    String? type,
    List<Filter>? items,
    Object? selected = _unset,
    Object? errorMessage = _unset,
  }) {
    return FiltersState(
      status: status ?? this.status,
      type: type ?? this.type,
      items: items ?? this.items,
      selected: identical(selected, _unset)
          ? this.selected
          : selected as Filter?,
      errorMessage: identical(errorMessage, _unset)
          ? this.errorMessage
          : errorMessage as String?,
    );
  }
}
