import 'package:bloc/bloc.dart';

import 'package:my_adkar/features/adkar/domain/entities/dikr_log.dart';
import 'package:my_adkar/features/adkar/domain/repositories/progress_repository.dart';

part 'progress_event.dart';
part 'progress_state.dart';

/// Bloc that aggregates reading logs into time-based summaries.
class ProgressBloc extends Bloc<ProgressEvent, ProgressState> {
  final ProgressRepository repository;

  ProgressBloc(this.repository) : super(const ProgressState.initial()) {
    on<LoadProgress>(_onLoad);
    on<ChangeTimeRange>(_onChangeRange);
  }

  Future<void> _onLoad(LoadProgress event, Emitter<ProgressState> emit) async {
    emit(ProgressState.loading(range: event.range, dikrId: event.dikrId));
    final logs = await repository.getLogsForDikr(event.dikrId);
    final data = _aggregate(logs, event.range);
    emit(
      ProgressState.loaded(
        data: data,
        range: event.range,
        dikrId: event.dikrId,
      ),
    );
  }

  Future<void> _onChangeRange(
    ChangeTimeRange event,
    Emitter<ProgressState> emit,
  ) async {
    if (state.dikrId == null) return;
    add(LoadProgress(state.dikrId!, event.range));
  }

  /// Groups logs by the specified [range] and sums their counts.
  Map<DateTime, int> _aggregate(List<DikrLog> logs, TimeRange range) {
    final Map<DateTime, int> result = {};
    for (final log in logs) {
      final DateTime date = log.timestamp;
      late DateTime key;
      switch (range) {
        case TimeRange.day:
          key = DateTime(date.year, date.month, date.day);
          break;
        case TimeRange.week:
          final weekStart = date.subtract(Duration(days: date.weekday - 1));
          key = DateTime(weekStart.year, weekStart.month, weekStart.day);
          break;
        case TimeRange.month:
          key = DateTime(date.year, date.month);
          break;
        case TimeRange.year:
          key = DateTime(date.year);
          break;
      }
      result.update(
        key,
        (value) => value + log.count,
        ifAbsent: () => log.count,
      );
    }
    return result;
  }
}
