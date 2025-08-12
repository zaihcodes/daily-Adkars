part of 'zekr_detail_bloc.dart';

/// Base class for events handled by [ZekrDetailBloc].
abstract class ZekrDetailEvent {}

/// Starts a new reading session for the given Zekr.
class StartSession extends ZekrDetailEvent {
  final Zekr zekr;
  StartSession(this.zekr);
}

/// Increments the reading count by one.
class IncrementCount extends ZekrDetailEvent {}

/// Toggles whether the timer should be visible.
class ToggleTimerVisibility extends ZekrDetailEvent {}

/// Ends the reading session and persists the log.
class SubmitSession extends ZekrDetailEvent {
  final Zekr zekr;
  SubmitSession(this.zekr);
}