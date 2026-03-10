import 'package:meta/meta.dart';
import 'package:gyms/features/personal_account/data/models/member_stop_details_model.dart';

abstract class MemberStopsState {}

class MemberStopsInitial extends MemberStopsState {}

class MemberStopsLoading extends MemberStopsState {}

class MemberStopsSuccess extends MemberStopsState {
  final MemberStopData response;
  MemberStopsSuccess(this.response);
}

class MemberStopsFailure extends MemberStopsState {
  final String error;
  MemberStopsFailure(this.error);
}

class MemberStopsDeleteLoading extends MemberStopsState {}

class MemberStopsDeleteSuccess extends MemberStopsState {
  final String message;
  MemberStopsDeleteSuccess(this.message);
}

class MemberStopsDeleteFailure extends MemberStopsState {
  final String error;
  MemberStopsDeleteFailure(this.error);
}
