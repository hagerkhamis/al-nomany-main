import 'package:dartz/dartz.dart';
import 'package:gyms/features/personal_account/domain/repositories/member_points_repo.dart';
import 'package:gyms/features/personal_account/data/data_sources/member_points_remote_data_source.dart';
import 'package:gyms/features/personal_account/data/models/member_points_history_model.dart';

class MemberPointsRepoImpl implements MemberPointsRepo {
  final MemberPointsRemoteDataSource remoteDataSource;

  MemberPointsRepoImpl(this.remoteDataSource);

  @override
  Future<Either<String, MemberPointsData>> getMemberPointsHistory(String memId) {
    return remoteDataSource.getMemberPointsHistory(memId);
  }

  @override
  Future<Either<String, ActivatePointsData>> activateMemberPoints(String memId) {
    return remoteDataSource.activateMemberPoints(memId);
  }
}
