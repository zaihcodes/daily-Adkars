import '../../domain/entities/dikr_log.dart';

/// Model representing a reading log for a specific Zekr.
class DikrLogModel extends DikrLog {
  DikrLogModel({
    required String id,
    required String dikrId,
    required int count,
    required int durationInSeconds,
    required DateTime timestamp,
  }) : super(
          id: id,
          dikrId: dikrId,
          count: count,
          durationInSeconds: durationInSeconds,
          timestamp: timestamp,
        );

  /// Creates a model from a domain entity.
  factory DikrLogModel.fromEntity(DikrLog entity) {
    return DikrLogModel(
      id: entity.id,
      dikrId: entity.dikrId,
      count: entity.count,
      durationInSeconds: entity.durationInSeconds,
      timestamp: entity.timestamp,
    );
  }

  /// Converts this model back to a domain entity.
  DikrLog toEntity() {
    return DikrLog(
      id: id,
      dikrId: dikrId,
      count: count,
      durationInSeconds: durationInSeconds,
      timestamp: timestamp,
    );
  }
}