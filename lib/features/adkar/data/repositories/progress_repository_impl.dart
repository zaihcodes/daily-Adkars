import '../../domain/entities/dikr_log.dart';
import '../../domain/repositories/progress_repository.dart';
import '../datasources/hive_data_source.dart';
import '../models/dikr_log_model.dart';

/// Implementation of [ProgressRepository] that persists logs using Hive.
class ProgressRepositoryImpl implements ProgressRepository {
  final HiveDataSource hiveDataSource;

  ProgressRepositoryImpl(this.hiveDataSource);

  @override
  Future<void> addLog(DikrLog log) async {
    final model = DikrLogModel.fromEntity(log);
    await hiveDataSource.addLog(model);
  }

  @override
  Future<List<DikrLog>> getLogsForDikr(String dikrId) async {
    final models = await hiveDataSource.getLogsForDikr(dikrId);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<DikrLog>> getLogsInRange(DateTime start, DateTime end) =>
      hiveDataSource.getLogsInRange(start, end);
}
