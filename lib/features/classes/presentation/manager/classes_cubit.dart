import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/repositories/classes_repo.dart';
import '../../data/models/class_model.dart';
import 'package:dartz/dartz.dart';

part 'classes_state.dart';

class ClassesCubit extends Cubit<ClassesState> {
  final ClassesRepo classesRepo;

  ClassesCubit(this.classesRepo) : super(ClassesInitial());

  Future<void> fetchClasses({required String branchId, required String classType}) async {
    emit(ClassesLoading());
    var result = await classesRepo.fetchClasses(branchId, classType);
    result.fold(
      (failure) => emit(ClassesFailure(failure)),
      (classes) => emit(ClassesSuccess(classes)),
    );
  }
}
