part of 'classes_cubit.dart';

abstract class ClassesState extends Equatable {
  const ClassesState();

  @override
  List<Object> get props => [];
}

class ClassesInitial extends ClassesState {}

class ClassesLoading extends ClassesState {}

class ClassesSuccess extends ClassesState {
  final List<GymClass> classes;

  const ClassesSuccess(this.classes);

  @override
  List<Object> get props => [classes];
}

class ClassesFailure extends ClassesState {
  final String errMessage;

  const ClassesFailure(this.errMessage);

  @override
  List<Object> get props => [errMessage];
}
