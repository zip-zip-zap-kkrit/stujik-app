import 'package:bloc/bloc.dart';
import 'package:flutter_schedule/data/exceptions/exceptions.dart';
import 'package:flutter_schedule/data/models/filter_model.dart';
import 'package:flutter_schedule/data/use_cases/filter_repo_use_cases.dart';
import 'package:flutter_schedule/domain/filters_state.dart';

class FiltersCubit extends Cubit<FiltersState> {
  FiltersCubit(this._filtersRepo) : super(const FiltersState());

  final FilterRepoUseCases _filtersRepo;

  /// Восстанавливает последний выбранный фильтр.
  ///
  /// Если сохранённого фильтра нет (первый запуск), загружает группы и
  /// выбирает первую. Возвращает `null`, если справочник получить не удалось.
  Future<Filter?> initialize() async {
    Filter? selected;
    try {
      selected = await _filtersRepo.getSelectedFilter();
    } catch (_) {
      // Повреждённые настройки не должны блокировать запуск.
    }

    if (selected != null) {
      if (!isClosed) emit(state.copyWith(selected: selected));
      return selected;
    }

    await load(FilterTypes.group);
    if (isClosed) return null;

    if (state.items.isEmpty) return null;

    final fallback = state.items.first;
    await select(fallback);
    return fallback;
  }

  Future<void> load(String type, {bool forceRefresh = false}) async {
    if (!isClosed) {
      emit(
        state.copyWith(
          status: FiltersStatus.loading,
          type: type,
          items: state.type == type ? state.items : const [],
          errorMessage: null,
        ),
      );
    }

    try {
      final items = await _filtersRepo.getFilters(
        type,
        forceRefresh: forceRefresh,
      );
      if (isClosed) return;

      emit(
        state.copyWith(
          status: FiltersStatus.success,
          type: type,
          items: items,
          errorMessage: null,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed) return;

      emit(
        state.copyWith(
          status: FiltersStatus.error,
          type: type,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;

      emit(
        state.copyWith(
          status: FiltersStatus.error,
          type: type,
          errorMessage: 'Не удалось загрузить справочник',
        ),
      );
    }
  }

  Future<void> select(Filter filter) async {
    if (!isClosed) emit(state.copyWith(selected: filter));

    try {
      await _filtersRepo.saveSelectedFilter(filter);
    } catch (_) {
      // Выбор продолжает работать до перезапуска приложения.
    }
  }

  /// Загружает избранные фильтры из Hive.
  Future<void> loadSavedFilters() async {
    try {
      final saved = await _filtersRepo.getSavedFilters();
      if (!isClosed) emit(state.copyWith(savedFilters: saved));
    } catch (_) {
      // Избранное необязательно: работаем без него.
    }
  }

  /// Добавляет фильтр в избранное или убирает его оттуда.
  Future<void> toggleSavedFilter(Filter filter) async {
    final isSaved = state.savedFilters.contains(filter);

    try {
      if (isSaved) {
        await _filtersRepo.deleteFilter(filter);
      } else {
        await _filtersRepo.saveFilter(filter);
      }
    } catch (_) {
      return;
    }

    await loadSavedFilters();
  }

  /// Убирает фильтр из избранного.
  Future<void> removeSavedFilter(Filter filter) async {
    try {
      await _filtersRepo.deleteFilter(filter);
    } catch (_) {
      return;
    }

    await loadSavedFilters();
  }
}
