import '../../domain/entities/dikr_log.dart';

/// Model representing a reading log for a specific Zekr.
class DikrLogModel extends DikrLog {
  const DikrLogModel({
    required super.id,
    required super.dikrId,
    required super.count,
    required super.durationInSeconds,
    required super.timestamp,
  });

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

  /// Creates a model from a Map (e.g., from a database or JSON).
  factory DikrLogModel.fromMap(Map<String, dynamic> map) {
    return DikrLogModel(
      id: map['id'] as String,
      dikrId: map['dikrId'] as String,
      count: map['count'] as int,
      durationInSeconds:
          map['durationInSeconds'] != null
              ? (map['durationInSeconds'] as int)
              : 0,
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }
}
