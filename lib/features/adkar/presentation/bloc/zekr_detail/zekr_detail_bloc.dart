import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:uuid/uuid.dart';

import 'package:my_adkar/features/adkar/domain/entities/dikr_log.dart';
import 'package:my_adkar/features/adkar/domain/entities/zekr.dart';
import 'package:my_adkar/features/adkar/domain/repositories/progress_repository.dart';

part 'zekr_detail_event.dart';
part 'zekr_detail_state.dart';

/// Bloc responsible for handling a reading session for a single Zekr.
class ZekrDetailBloc extends Bloc<ZekrDetailEvent, ZekrDetailState> {
  final ProgressRepository progressRepository;

  ZekrDetailBloc({required this.progressRepository})
    : super(const ZekrDetailState.initial()) {
    on<StartSession>(_onStart);
    on<IncrementCount>(_onIncrement);
    on<ToggleTimerVisibility>(_onToggleVisibility);
    on<SubmitSession>(_onSubmit);
  }

  void _onStart(StartSession event, Emitter<ZekrDetailState> emit) {
    final startTime = DateTime.now();
    emit(
      state.copyWith(
        count: 0,
        startTime: startTime,
        timerVisible: true,
        activeZekr: event.zekr,
      ),
    );
  }

  void _onIncrement(IncrementCount event, Emitter<ZekrDetailState> emit) {
    emit(state.copyWith(count: state.count + 1));
  }

  void _onToggleVisibility(
    ToggleTimerVisibility event,
    Emitter<ZekrDetailState> emit,
  ) {
    emit(state.copyWith(timerVisible: !state.timerVisible));
  }

  Future<void> _onSubmit(
    SubmitSession event,
    Emitter<ZekrDetailState> emit,
  ) async {
    // Calculate duration since start.
    final startTime = state.startTime ?? DateTime.now();
    final duration = DateTime.now().difference(startTime).inSeconds;
    final log = DikrLog(
      id: const Uuid().v4(),
      dikrId: event.zekr.id,
      count: state.count,
      durationInSeconds: duration,
      timestamp: DateTime.now(),
    );
    await progressRepository.addLog(log);
    // Reset state.
    emit(state.copyWith(count: 0, startTime: null, activeZekr: null));
  }
}
