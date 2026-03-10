import 'package:dartz/dartz.dart';
import '../../data/models/class_model.dart';

abstract class ClassesRepo {
  Future<Either<String, List<GymClass>>> fetchClasses(String branchId, String classType);
}
