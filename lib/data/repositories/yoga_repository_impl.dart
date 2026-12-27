import '../../domain/entities/yoga_class.dart';
import '../../domain/repositories/yoga_repository.dart';

import '../datasources/catalogue_remote_data_source.dart';
import '../datasources/catalogue_local_data_source.dart';

class YogaRepositoryImpl implements YogaRepository {
  final CatalogueRemoteDataSource remoteDataSource;
  final CatalogueLocalDataSource localDataSource;

  YogaRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<List<YogaClass>> getYogaClasses() async {
    final classes = await remoteDataSource.getYogaClasses();
    await localDataSource.saveClasses(classes);
    return classes;
  }

  @override
  List<YogaClass> getCachedClasses() {
    return localDataSource.getCachedClasses();
  }

  @override
  Future<void> clearCache() async {
    await localDataSource.clearCache();
  }
}
