import 'package:gyms/features/personal_account/data/models/member_points_history_model.dart';

abstract class MemberPointsState {}

class MemberPointsInitial extends MemberPointsState {}

class MemberPointsLoading extends MemberPointsState {}

class MemberPointsSuccess extends MemberPointsState {
  final MemberPointsData data;
  final bool isActivating;
  final String? activationMessage;
  final String? activationError;

  MemberPointsSuccess({
    required this.data,
    this.isActivating = false,
    this.activationMessage,
    this.activationError,
  });

  MemberPointsSuccess copyWith({
    MemberPointsData? data,
    bool? isActivating,
    String? activationMessage,
    String? activationError,
  }) {
    return MemberPointsSuccess(
      data: data ?? this.data,
      isActivating: isActivating ?? this.isActivating,
      activationMessage: activationMessage,
      activationError: activationError,
    );
  }
}

class MemberPointsFailure extends MemberPointsState {
  final String error;
  MemberPointsFailure(this.error);
}
