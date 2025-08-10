import '../entities/dikr_log.dart';

/// Contract for storing and retrieving reading logs.
abstract class ProgressRepository {
  /// Stores a reading log.
  Future<void> addLog(DikrLog log);

  /// Retrieves all reading logs for a specific Zekr ID.
  Future<List<DikrLog>> getLogsForDikr(String dikrId);

  Future<List<DikrLog>> getLogsInRange(DateTime start, DateTime end);
}
