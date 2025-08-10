import '../../domain/entities/zekr.dart';
import '../../domain/repositories/zekr_repository.dart';
import '../datasources/asset_data_source.dart';
import '../datasources/hive_data_source.dart';
import '../models/zekr_model.dart';

/// Implementation of [ZekrRepository] that combines a read-only asset data source
/// with a Hive-based data source for user-created Adkars.
class ZekrRepositoryImpl implements ZekrRepository {
  final AssetDataSource assetDataSource;
  final HiveDataSource hiveDataSource;
  List<ZekrModel>? _cachedDefaults;

  ZekrRepositoryImpl(this.assetDataSource, this.hiveDataSource);

  @override
  Future<List<Zekr>> getAllZekrs() async {
    // Lazy-load default Adkars only once.
    if (_cachedDefaults == null) {
      _cachedDefaults = await assetDataSource.loadDefaultZekrs();
    }
    final user = await hiveDataSource.getUserZekrs();
    return [...?_cachedDefaults ?? [], ...user];
  }

  @override
  Future<List<Zekr>> searchZekrs(String query) async {
    final all = await getAllZekrs();
    final lower = query.toLowerCase();
    return all.where((z) {
      return z.zekrText.toLowerCase().contains(lower) ||
          z.description.toLowerCase().contains(lower) ||
          z.reference.toLowerCase().contains(lower);
    }).toList();
  }

  @override
  Future<void> addZekr(Zekr newZekr) async {
    // Only user-created Adkars should be added. Setting isCustom ensures this.
    final model = ZekrModel(
      id: newZekr.id,
      description: newZekr.description,
      reference: newZekr.reference,
      zekrText: newZekr.zekrText,
      isCustom: true,
    );
    await hiveDataSource.addUserZekr(model);
  }

  @override
  Future<void> deleteZekr(String id) async {
    // Deleting from Hive will only remove user-created Adkars.
    await hiveDataSource.deleteUserZekr(id);
  }
}