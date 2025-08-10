part of 'progress_bloc.dart';

/// State emitted by [ProgressBloc].
class ProgressState {
  final Map<DateTime, int> data;
  final TimeRange range;
  final bool loading;
  final String? dikrId;

  const ProgressState({
    required this.data,
    required this.range,
    required this.loading,
    this.dikrId,
  });

  /// Initial state with empty data and daily range.
  const ProgressState.initial()
      : data = const {},
        range = TimeRange.day,
        loading = false,
        dikrId = null;

  /// State used while loading.
  factory ProgressState.loading({required TimeRange range, String? dikrId}) {
    return ProgressState(
      data: const {},
      range: range,
      loading: true,
      dikrId: dikrId,
    );
  }

  /// State used when data is loaded.
  factory ProgressState.loaded({required Map<DateTime, int> data, required TimeRange range, String? dikrId}) {
    return ProgressState(
      data: data,
      range: range,
      loading: false,
      dikrId: dikrId,
    );
  }
}