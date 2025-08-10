import 'package:hive/hive.dart';

import '../models/zekr_model.dart';
import '../models/dikr_log_model.dart';

/// Data source that manages storing and retrieving data using Hive.
class HiveDataSource {
  final Box userAdkarsBox;
  final Box dikrLogsBox;

  HiveDataSource({required this.userAdkarsBox, required this.dikrLogsBox});

  /// Stores a user-created Zekr in Hive. Uses the Zekr ID as the key.
  Future<void> addUserZekr(ZekrModel zekr) async {
    await userAdkarsBox.put(zekr.id, {
      'id': zekr.id,
      'description': zekr.description,
      'reference': zekr.reference,
      'zekrText': zekr.zekrText,
      'isCustom': zekr.isCustom,
    });
  }

  /// Returns all user-created Adkars from Hive.
  Future<List<ZekrModel>> getUserZekrs() async {
    return userAdkarsBox.values.map((dynamic value) {
      final map = Map<String, dynamic>.from(value as Map);
      return ZekrModel(
        id: map['id'] as String,
        description: map['description'] as String,
        reference: map['reference'] as String,
        zekrText: map['zekrText'] as String,
        isCustom: map['isCustom'] as bool? ?? true,
      );
    }).toList();
  }

  /// Deletes a user-created Zekr by ID. Does nothing if the ID is not found.
  Future<void> deleteUserZekr(String id) async {
    await userAdkarsBox.delete(id);
  }

  /// Stores a reading log in Hive. Uses the log ID as the key.
  Future<void> addLog(DikrLogModel log) async {
    await dikrLogsBox.put(log.id, {
      'id': log.id,
      'dikrId': log.dikrId,
      'count': log.count,
      'duration': log.durationInSeconds,
      'timestamp': log.timestamp.toIso8601String(),
    });
  }

  /// Returns all logs for a specific Zekr ID.
  Future<List<DikrLogModel>> getLogsForDikr(String dikrId) async {
    final logs = <DikrLogModel>[];
    for (final dynamic value in dikrLogsBox.values) {
      final map = Map<String, dynamic>.from(value as Map);
      if (map['dikrId'] == dikrId) {
        logs.add(
          DikrLogModel(
            id: map['id'] as String,
            dikrId: map['dikrId'] as String,
            count: map['count'] as int,
            durationInSeconds: map['duration'] as int,
            timestamp: DateTime.parse(map['timestamp'] as String),
          ),
        );
      }
    }
    return logs;
  }

  Future<List<DikrLogModel>> getLogsInRange(
    DateTime start,
    DateTime end,
  ) async {
    final items = dikrLogsBox.values.cast<Map>().toList();
    return items
        .map((m) => DikrLogModel.fromMap(Map<String, dynamic>.from(m)))
        .where((e) => !e.timestamp.isBefore(start) && !e.timestamp.isAfter(end))
        .toList();
  }
}
