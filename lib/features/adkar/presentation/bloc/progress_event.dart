part of 'progress_bloc.dart';

/// Ranges of time used for aggregating logs.
enum TimeRange { day, week, month, year }

/// Base class for events handled by [ProgressBloc].
abstract class ProgressEvent {}

/// Loads progress for a given Zekr ID and time range.
class LoadProgress extends ProgressEvent {
  final String dikrId;
  final TimeRange range;

  LoadProgress(this.dikrId, this.range);
}

/// Changes the time range of the currently loaded progress.
class ChangeTimeRange extends ProgressEvent {
  final TimeRange range;
  ChangeTimeRange(this.range);
}