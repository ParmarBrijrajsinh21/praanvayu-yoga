import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/yoga_class.dart';
import '../../domain/repositories/yoga_repository.dart';

abstract class YogaState {}

class YogaInitial extends YogaState {}

class YogaLoading extends YogaState {}

class YogaLoaded extends YogaState {
  final List<YogaClass> classes;

  YogaLoaded(this.classes);
}

class YogaError extends YogaState {
  final String message;

  YogaError(this.message);
}

class YogaBloc extends Cubit<YogaState> {
  final YogaRepository repository;

  YogaBloc(this.repository) : super(YogaInitial());

  Future<void> loadClasses() async {
    emit(YogaLoading());

    try {
      final classes = await repository.getYogaClasses();
      emit(YogaLoaded(classes));
    } catch (e) {
      emit(YogaError(e.toString()));
    }
  }
}
