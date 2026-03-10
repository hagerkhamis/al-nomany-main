import 'package:dartz/dartz.dart';
import '../../domain/repositories/classes_repo.dart';
import '../data_sources/classes_remote_data_source.dart';
import '../models/class_model.dart';

class ClassesRepoImpl implements ClassesRepo {
  final ClassesRemoteDataSource remoteDataSource;

  ClassesRepoImpl(this.remoteDataSource);

  @override
  Future<Either<String, List<GymClass>>> fetchClasses(String branchId, String classType) {
    return remoteDataSource.fetchClasses(branchId, classType);
  }
}
