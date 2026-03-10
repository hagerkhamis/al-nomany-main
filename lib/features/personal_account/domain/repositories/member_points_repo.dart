import 'package:dartz/dartz.dart';
import 'package:gyms/features/personal_account/data/models/member_points_history_model.dart';

abstract class MemberPointsRepo {
  Future<Either<String, MemberPointsData>> getMemberPointsHistory(String memId);
  Future<Either<String, ActivatePointsData>> activateMemberPoints(String memId);
}
