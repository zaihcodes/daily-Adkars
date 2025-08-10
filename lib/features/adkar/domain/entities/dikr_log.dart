import 'package:equatable/equatable.dart';

/// Domain entity representing a reading log for a Zekr.
class DikrLog extends Equatable {
  final String id;
  final String dikrId;
  final int count;
  final int durationInSeconds;
  final DateTime timestamp;

  const DikrLog({
    required this.id,
    required this.dikrId,
    required this.count,
    required this.durationInSeconds,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [id, dikrId, count, durationInSeconds, timestamp];
}