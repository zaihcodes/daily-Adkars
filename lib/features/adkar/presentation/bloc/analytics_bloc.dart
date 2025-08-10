import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:collection/collection.dart';
import 'package:my_adkar/features/adkar/domain/entities/dikr_log.dart';
import 'package:my_adkar/features/adkar/domain/repositories/progress_repository.dart';

part 'analytics_event.dart';
part 'analytics_state.dart';

enum AnalyticsRange { today, week, month, year }

DateTime _startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime _startOfWeek(DateTime d) {
  // Monday as start of week; adjust if you prefer Sunday
  final delta = (d.weekday - DateTime.monday) % 7;
  final day = d.subtract(Duration(days: delta));
  return DateTime(day.year, day.month, day.day);
}

DateTime _startOfMonth(DateTime d) => DateTime(d.year, d.month, 1);
DateTime _startOfYear(DateTime d) => DateTime(d.year, 1, 1);

class AnalyticsBloc extends Bloc<AnalyticsEvent, AnalyticsState> {
  final ProgressRepository repo;
  AnalyticsBloc(this.repo)
    : super(const AnalyticsState.loading(AnalyticsRange.today)) {
    on<LoadAnalytics>(_onLoad);
  }

  Future<void> _onLoad(LoadAnalytics e, Emitter<AnalyticsState> emit) async {
    emit(AnalyticsState.loading(e.range));
    final now = DateTime.now();
    final start = switch (e.range) {
      AnalyticsRange.today => _startOfDay(now),
      AnalyticsRange.week => _startOfWeek(now),
      AnalyticsRange.month => _startOfMonth(now),
      AnalyticsRange.year => _startOfYear(now),
    };
    // Pull all logs in range – we’ll add a new method on the repo below.
    final logs = await repo.getLogsInRange(start, now);
    final byId = <String, int>{};
    for (final l in logs) {
      byId[l.dikrId] = (byId[l.dikrId] ?? 0) + l.count;
    }
    emit(AnalyticsState.loaded(e.range, byId));
  }
}
