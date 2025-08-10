import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import 'package:my_adkar/features/adkar/domain/entities/zekr.dart';
import 'package:my_adkar/features/adkar/domain/repositories/zekr_repository.dart';

part 'zekr_list_event.dart';
part 'zekr_list_state.dart';

/// Bloc responsible for loading, searching, adding and deleting Adkars.
class ZekrListBloc extends Bloc<ZekrListEvent, ZekrListState> {
  final ZekrRepository repository;

  ZekrListBloc(this.repository) : super(ZekrListLoading()) {
    on<LoadZekrs>(_onLoad);
    on<SearchZekrs>(_onSearch);
    on<AddZekrEvent>(_onAdd);
    on<DeleteZekrEvent>(_onDelete);
  }

  Future<void> _onLoad(LoadZekrs event, Emitter<ZekrListState> emit) async {
    emit(ZekrListLoading());
    try {
      final list = await repository.getAllZekrs();
      emit(ZekrListLoaded(list));
    } catch (e) {
      emit(ZekrListError(e.toString()));
    }
  }

  Future<void> _onSearch(SearchZekrs event, Emitter<ZekrListState> emit) async {
    emit(ZekrListLoading());
    try {
      final results = await repository.searchZekrs(event.query);
      emit(ZekrListLoaded(results));
    } catch (e) {
      emit(ZekrListError(e.toString()));
    }
  }

  Future<void> _onAdd(AddZekrEvent event, Emitter<ZekrListState> emit) async {
    await repository.addZekr(event.zekr);
    // Reload list after adding.
    add(LoadZekrs());
  }

  Future<void> _onDelete(
    DeleteZekrEvent event,
    Emitter<ZekrListState> emit,
  ) async {
    await repository.deleteZekr(event.id);
    // Reload list after deleting.
    add(LoadZekrs());
  }
}
