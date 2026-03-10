import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gyms/features/personal_account/domain/repositories/member_stops_repo.dart';
import 'package:gyms/features/personal_account/data/models/member_stop_details_model.dart';
import 'package:gyms/features/personal_account/presentation/manager/member_stops_cubit/member_stops_state.dart';

class MemberStopsCubit extends Cubit<MemberStopsState> {
  final MemberStopsRepo repo;
  MemberStopData? lastResponse;

  MemberStopsCubit(this.repo) : super(MemberStopsInitial());

  Future<void> getMemberStopDetails(String memId) async {
    emit(MemberStopsLoading());
    final result = await repo.getMemberStopDetails(memId);
    result.fold(
      (error) => emit(MemberStopsFailure(error)),
      (response) {
        lastResponse = response;
        emit(MemberStopsSuccess(response));
      },
    );
  }

  Future<void> deleteMemberStop(String stopId, String subsId, String subscriptionTitle, String stopFromDate) async {
    emit(MemberStopsDeleteLoading());
    final result = await repo.deleteMemberStop(stopId, subsId, subscriptionTitle, stopFromDate);
    result.fold(
      (error) => emit(MemberStopsDeleteFailure(error)),
      (message) => emit(MemberStopsDeleteSuccess(message)),
    );
  }
}
