// lib/features/adkar/presentation/bloc/analytics_state.dart
part of 'analytics_bloc.dart';

class AnalyticsState extends Equatable {
  final AnalyticsRange range;
  final Map<String, int> countsByZikrId; // id -> total
  final bool loading;

  const AnalyticsState({
    required this.range,
    required this.countsByZikrId,
    required this.loading,
  });
  const AnalyticsState.loading(AnalyticsRange r)
    : this(range: r, countsByZikrId: const {}, loading: true);
  const AnalyticsState.loaded(AnalyticsRange r, Map<String, int> data)
    : this(range: r, countsByZikrId: data, loading: false);

  @override
  List<Object?> get props => [range, countsByZikrId, loading];
}
