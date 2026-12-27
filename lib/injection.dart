import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'config/app_config.dart';
import 'data/datasources/catalogue_remote_data_source.dart';
import 'data/datasources/catalogue_local_data_source.dart';
import 'data/repositories/yoga_repository_impl.dart';
import 'domain/repositories/yoga_repository.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async {
  final preferences = await SharedPreferences.getInstance();

  getIt.registerLazySingleton<http.Client>(
    () => http.Client(),
  );

  getIt.registerLazySingleton<CatalogueRemoteDataSource>(
    () => CatalogueRemoteDataSource(
      client: getIt<http.Client>(),
      catalogueUrl: AppConfig.catalogueUrl,
    ),
  );

  getIt.registerLazySingleton<CatalogueLocalDataSource>(
    () => CatalogueLocalDataSource(
      preferences: preferences,
    ),
  );

  getIt.registerLazySingleton<YogaRepository>(
    () => YogaRepositoryImpl(
      remoteDataSource: getIt<CatalogueRemoteDataSource>(),
      localDataSource: getIt<CatalogueLocalDataSource>(),
    ),
  );
}