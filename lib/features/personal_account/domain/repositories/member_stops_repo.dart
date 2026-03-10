import 'package:dartz/dartz.dart';
import '../../data/models/member_stop_details_model.dart';

abstract class MemberStopsRepo {
  Future<Either<String, MemberStopData>> getMemberStopDetails(String memId);
  Future<Either<String, String>> deleteMemberStop(String stopId, String subsId, String subscriptionTitle, String stopFromDate);
}
