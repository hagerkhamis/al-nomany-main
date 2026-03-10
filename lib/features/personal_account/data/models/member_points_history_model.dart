import 'package:flutter/foundation.dart';

class MemberPointsHistoryResponse {
  final int? status;
  final String? message;
  final MemberPointsData? data;

  MemberPointsHistoryResponse({this.status, this.message, this.data});

  factory MemberPointsHistoryResponse.fromJson(Map<String, dynamic> json) {
    return MemberPointsHistoryResponse(
      status: json['status'],
      message: json['message'],
      data: json['data'] != null ? MemberPointsData.fromJson(json['data']) : null,
    );
  }
}

class MemberPointsData {
  final String? currentPoints;
  final String? pointsValue;
  final List<MemberPointsHistoryItem>? history;
  final String? totalRecords;

  MemberPointsData({this.currentPoints, this.pointsValue, this.history, this.totalRecords});

  factory MemberPointsData.fromJson(Map<String, dynamic> json) {
    debugPrint("🔍 MemberPointsData.fromJson - json keys: ${json.keys.toList()}");
    debugPrint("🔍 MemberPointsData.fromJson - current_points: ${json['current_points']}");
    debugPrint("🔍 MemberPointsData.fromJson - points_value: ${json['points_value']}");
    debugPrint("🔍 MemberPointsData.fromJson - history type: ${json['history'].runtimeType}");
    debugPrint("🔍 MemberPointsData.fromJson - history: ${json['history']}");
    debugPrint("🔍 MemberPointsData.fromJson - total_records: ${json['total_records']}");
    
    List<MemberPointsHistoryItem>? historyList;
    if (json['history'] != null) {
      if (json['history'] is List) {
        try {
          historyList = (json['history'] as List).map((i) {
            try {
              return MemberPointsHistoryItem.fromJson(i as Map<String, dynamic>);
            } catch (e) {
              debugPrint("❌ Error parsing history item: $e, item: $i");
              return null;
            }
          }).whereType<MemberPointsHistoryItem>().toList();
          debugPrint("✅ Parsed ${historyList.length} history items");
        } catch (e) {
          debugPrint("❌ Error parsing history list: $e");
          historyList = [];
        }
      } else {
        debugPrint("⚠️ history is not a List, it's: ${json['history'].runtimeType}");
        historyList = [];
      }
    } else {
      debugPrint("⚠️ history is null");
      historyList = [];
    }
    
    return MemberPointsData(
      currentPoints: json['current_points']?.toString(),
      pointsValue: json['points_value']?.toString(),
      history: historyList,
      totalRecords: json['total_records']?.toString(),
    );
  }
}

class MemberPointsHistoryItem {
  final String? date;
  final String? dateFormatted;
  final String? points;
  final String? actionType;
  final String? actionName;
  final String? deadlineDate;
  final String? subscriptionType;
  final String? isExpired;

  MemberPointsHistoryItem({
    this.date,
    this.dateFormatted,
    this.points,
    this.actionType,
    this.actionName,
    this.deadlineDate,
    this.subscriptionType,
    this.isExpired,
  });

  factory MemberPointsHistoryItem.fromJson(Map<String, dynamic> json) {
    return MemberPointsHistoryItem(
      date: json['date'],
      dateFormatted: json['date_formatted'],
      points: json['points']?.toString(),
      actionType: json['action_type'],
      actionName: json['action_name'],
      deadlineDate: json['deadline_date'],
      subscriptionType: json['subscription_type'],
      isExpired: json['is_expired']?.toString(),
    );
  }
}

class ActivatePointsResponse {
  final int? status;
  final String? message;
  final ActivatePointsData? data;

  ActivatePointsResponse({this.status, this.message, this.data});

  factory ActivatePointsResponse.fromJson(Map<String, dynamic> json) {
    return ActivatePointsResponse(
      status: json['status'],
      message: json['message'],
      data: json['data'] != null ? ActivatePointsData.fromJson(json['data']) : null,
    );
  }
}

class ActivatePointsData {
  final String? pointsActivated;
  final String? currentPoints;

  ActivatePointsData({this.pointsActivated, this.currentPoints});

  factory ActivatePointsData.fromJson(Map<String, dynamic> json) {
    return ActivatePointsData(
      pointsActivated: json['points_activated']?.toString(),
      currentPoints: json['current_points']?.toString(),
    );
  }
}
