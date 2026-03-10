class MemberStopDetailsResponse {
  int? status;
  String? message;
  MemberStopData? data;

  MemberStopDetailsResponse({this.status, this.message, this.data});

  factory MemberStopDetailsResponse.fromJson(Map<String, dynamic> json) {
    return MemberStopDetailsResponse(
      status: json['status'],
      message: json['message'],
      data: json['data'] != null ? MemberStopData.fromJson(json['data']) : null,
    );
  }
}

class MemberStopData {
  String? totalRecords;
  StopSummary? stopSummary;
  List<MemberStopItem>? stops;
  
  MemberStopData({this.totalRecords, this.stopSummary, this.stops});

  factory MemberStopData.fromJson(Map<String, dynamic> json) {
    return MemberStopData(
      totalRecords: json['total_records'],
      stopSummary: json['stop_summary'] != null ? StopSummary.fromJson(json['stop_summary']) : null,
      stops: json['stops'] != null 
          ? (json['stops'] as List).map((i) => MemberStopItem.fromJson(i)).toList() 
          : null,
    );
  }
}

class StopSummary {
  String? maxStopDays;
  String? usedStopDays;
  String? remainingStopDays;

  StopSummary({this.maxStopDays, this.usedStopDays, this.remainingStopDays});

  factory StopSummary.fromJson(Map<String, dynamic> json) {
    return StopSummary(
      maxStopDays: json['max_stop_days'],
      usedStopDays: json['used_stop_days'],
      remainingStopDays: json['remaining_stop_days'],
    );
  }
}


class MemberStopItem {
  String? stopId;
  String? subsId;
  String? stopFromAr;
  String? stopToAr;
  String? stopedDaysWriten;
  String? stoppedReason;
  String? dateAddedAr;
  String? timeAdded;
  String? subscriptionTitle;
  String? branchTitle;
  String? publisherName;
  String? memberName;
  String? memberCode;
  String? memberPhone;

  MemberStopItem({
    this.stopId,
    this.subsId,
    this.stopFromAr,
    this.stopToAr,
    this.stopedDaysWriten,
    this.stoppedReason,
    this.dateAddedAr,
    this.timeAdded,
    this.subscriptionTitle,
    this.branchTitle,
    this.publisherName,
    this.memberName,
    this.memberCode,
    this.memberPhone,
  });

  factory MemberStopItem.fromJson(Map<String, dynamic> json) {
    print("STOP ITEM DATA: $json");
    return MemberStopItem(
      stopId: json['stop_id']?.toString(),
      subsId: (json['subs_id'] ?? 
               json['resub_id_fk'] ?? 
               json['subscription_id_fk'] ?? 
               json['subs_id_fk'] ?? 
               json['id_id_fk'] ?? 
               json['sub_id_fk'] ?? 
               json['id_fk'] ?? 
               json['sub_id'] ?? 
               json['resub_id'] ?? 
               json['id'])?.toString(),
      stopFromAr: json['stop_from_ar'],
      stopToAr: json['stop_to_ar'],
      stopedDaysWriten: json['stoped_days_writen'],
      stoppedReason: json['stopped_reason'],
      dateAddedAr: json['date_added_ar'],
      timeAdded: json['time_added'],
      subscriptionTitle: json['subscription_title'],
      branchTitle: json['branch_title'],
      publisherName: json['publisher_name'],
      memberName: json['member_name'],
      memberCode: json['member_code'],
      memberPhone: json['member_phone'],
    );
  }
}
