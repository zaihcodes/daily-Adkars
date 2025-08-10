part of 'zekr_detail_bloc.dart';

/// State for [ZekrDetailBloc] representing a reading session.
class ZekrDetailState {
  final int count;
  final bool timerVisible;
  final DateTime? startTime;
  final Zekr? activeZekr;

  const ZekrDetailState({
    required this.count,
    required this.timerVisible,
    this.startTime,
    this.activeZekr,
  });

  /// Initial state before a session begins.
  const ZekrDetailState.initial()
      : count = 0,
        timerVisible = true,
        startTime = null,
        activeZekr = null;

  ZekrDetailState copyWith({
    int? count,
    bool? timerVisible,
    DateTime? startTime,
    Zekr? activeZekr,
  }) {
    return ZekrDetailState(
      count: count ?? this.count,
      timerVisible: timerVisible ?? this.timerVisible,
      startTime: startTime ?? this.startTime,
      activeZekr: activeZekr ?? this.activeZekr,
    );
  }
}