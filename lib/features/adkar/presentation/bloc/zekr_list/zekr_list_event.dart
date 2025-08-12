part of 'zekr_list_bloc.dart';

/// Base class for all events that [ZekrListBloc] can handle.
abstract class ZekrListEvent {}

/// Event to trigger loading of all Adkars.
class LoadZekrs extends ZekrListEvent {}

/// Event to search Adkars by query.
class SearchZekrs extends ZekrListEvent {
  final String query;
  SearchZekrs(this.query);
}

/// Event to add a new user-created Zekr.
class AddZekrEvent extends ZekrListEvent {
  final Zekr zekr;
  AddZekrEvent(this.zekr);
}

/// Event to delete a user-created Zekr by ID.
class DeleteZekrEvent extends ZekrListEvent {
  final String id;
  DeleteZekrEvent(this.id);
}