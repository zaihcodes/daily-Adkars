import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:my_adkar/features/adkar/presentation/bloc/analytics_bloc.dart';

import 'features/adkar/data/datasources/asset_data_source.dart';
import 'features/adkar/data/datasources/hive_data_source.dart';
import 'features/adkar/data/repositories/zekr_repository_impl.dart';
import 'features/adkar/data/repositories/progress_repository_impl.dart';
import 'features/adkar/domain/repositories/zekr_repository.dart';
import 'features/adkar/domain/repositories/progress_repository.dart';
import 'features/adkar/presentation/bloc/zekr_list_bloc.dart';
import 'features/adkar/presentation/bloc/zekr_detail_bloc.dart';
import 'features/adkar/presentation/bloc/progress_bloc.dart';

/// Global service locator instance.
final GetIt getIt = GetIt.instance;

/// Configures and registers all dependencies used in the app.
void setupLocator() {
  // Register data sources.
  getIt.registerLazySingleton<AssetDataSource>(
    () => AssetDataSource(
      () async => await rootBundle.loadString('assets/adkars.json'),
    ),
  );
  getIt.registerLazySingleton<HiveDataSource>(() {
    final userBox = Hive.box('userAdkarsBox');
    final logsBox = Hive.box('dikrLogsBox');
    return HiveDataSource(userAdkarsBox: userBox, dikrLogsBox: logsBox);
  });
  // Register repositories.
  getIt.registerLazySingleton<ZekrRepository>(
    () => ZekrRepositoryImpl(getIt<AssetDataSource>(), getIt<HiveDataSource>()),
  );
  getIt.registerLazySingleton<ProgressRepository>(
    () => ProgressRepositoryImpl(getIt<HiveDataSource>()),
  );
  // Register blocs.
  getIt.registerFactory(() => ZekrListBloc(getIt<ZekrRepository>()));
  getIt.registerFactory(
    () => ZekrDetailBloc(progressRepository: getIt<ProgressRepository>()),
  );
  getIt.registerFactory(() => ProgressBloc(getIt<ProgressRepository>()));

  getIt.registerFactory(() => AnalyticsBloc(getIt<ProgressRepository>()));
}
