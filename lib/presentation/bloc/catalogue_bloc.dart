import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/yoga_class.dart';
import '../../domain/repositories/yoga_repository.dart';

abstract class CatalogueState {}

class CatalogueInitial extends CatalogueState {}

class CatalogueLoading extends CatalogueState {}

class CatalogueLoaded extends CatalogueState {
  final List<YogaClass> classes;

  CatalogueLoaded(this.classes);
}

class CatalogueError extends CatalogueState {
  final String message;
  final List<YogaClass> cachedClasses;

  CatalogueError(this.message, this.cachedClasses);
}

class CatalogueBloc extends Cubit<CatalogueState> {
  final YogaRepository repository;

  CatalogueBloc(this.repository) : super(CatalogueInitial());

  Future<void> loadClasses() async {
    emit(CatalogueLoading());

    try {
      final classes = await repository.getYogaClasses();
      emit(CatalogueLoaded(classes));
    } catch (e) {
      final cached = repository.getCachedClasses();

      emit(
        CatalogueError(
          'Unable to load classes. Please retry.',
          cached,
        ),
      );
    }
  }

  Future<void> retry() async {
    await loadClasses();
  }

  Future<void> clearCache() async {
    await repository.clearCache();
    await loadClasses();
  }
}