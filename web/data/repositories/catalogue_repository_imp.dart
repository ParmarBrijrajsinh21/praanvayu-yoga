import '../../domain/repositories/catalogue_repository.dart';
import '../datasources/catalogue_remote_datasource.dart';
import '../models/yoga_class_model.dart';

class CatalogueRepositoryImpl implements CatalogueRepository {
  final CatalogueRemoteDataSource remoteDataSource;

  CatalogueRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<YogaClassModel>> getCatalogue(String url) {
    return remoteDataSource.fetchCatalogue(url);
  }
}