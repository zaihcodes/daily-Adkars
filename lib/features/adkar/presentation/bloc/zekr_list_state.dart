part of 'zekr_list_bloc.dart';

/// Base class for states emitted by [ZekrListBloc].
abstract class ZekrListState {}

/// State while loading data.
class ZekrListLoading extends ZekrListState {}

/// State when the list of Adkars is loaded.
class ZekrListLoaded extends ZekrListState {
  final List<Zekr> zekrs;
  ZekrListLoaded(this.zekrs);
}

/// State when an error has occurred.
class ZekrListError extends ZekrListState {
  final String message;
  ZekrListError(this.message);
}