import 'package:dartz/dartz.dart';
import '../../domain/repositories/member_stops_repo.dart';
import '../../data/models/member_stop_details_model.dart';
import '../../data/data_sources/member_stops_remote_data_source.dart';

class MemberStopsRepoImpl implements MemberStopsRepo {
  final MemberStopsRemoteDataSource remoteDataSource;

  MemberStopsRepoImpl(this.remoteDataSource);

  @override
  Future<Either<String, MemberStopData>> getMemberStopDetails(String memId) {
    return remoteDataSource.getMemberStopDetails(memId);
  }

  @override
  Future<Either<String, String>> deleteMemberStop(String stopId, String subsId, String subscriptionTitle, String stopFromDate) async {
    return remoteDataSource.deleteMemberStop(stopId, subsId, subscriptionTitle, stopFromDate);
  }
}
