import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gyms/features/personal_account/domain/repositories/member_points_repo.dart';
import 'package:gyms/features/personal_account/presentation/manager/member_points_cubit/member_points_state.dart';

class MemberPointsCubit extends Cubit<MemberPointsState> {
  final MemberPointsRepo repo;

  MemberPointsCubit(this.repo) : super(MemberPointsInitial());

  Future<void> getMemberPointsHistory(String memId) async {
    emit(MemberPointsLoading());
    final result = await repo.getMemberPointsHistory(memId);
    result.fold(
      (error) => emit(MemberPointsFailure(error)),
      (response) => emit(MemberPointsSuccess(data: response)),
    );
  }

  Future<void> activateMemberPoints(String memId) async {
    if (state is MemberPointsSuccess) {
      final currentState = state as MemberPointsSuccess;
      emit(currentState.copyWith(isActivating: true));
      
      final result = await repo.activateMemberPoints(memId);
      result.fold(
        (error) => emit(currentState.copyWith(isActivating: false, activationError: error)),
        (response) {
          emit(currentState.copyWith(isActivating: false, activationMessage: "تم تفعيل النقاط بنجاح"));
          // Refresh history after activation
          getMemberPointsHistory(memId);
        },
      );
    }
  }
}
