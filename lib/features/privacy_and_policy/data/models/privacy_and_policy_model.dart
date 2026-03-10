import 'dart:convert';
import 'package:gyms/features/privacy_and_policy/domain/entities/privacy_and_policy_entity.dart';

class PrivacyAndPolicyModel extends PrivacyAndPolicyEntity {
  int? status;
  String? message;
  String? data;

  PrivacyAndPolicyModel({this.status, this.message, this.data})
      : super(
          responseMessage: message ?? "",
          statusCode: status ?? 0,
          responseData: data ?? "",
        );

  factory PrivacyAndPolicyModel.fromJson(Map<String, dynamic> json) {
    // Handle data field - it might be String, List, or Map
    String? dataValue;
    if (json['data'] != null) {
      if (json['data'] is String) {
        dataValue = json['data'] as String;
      } else if (json['data'] is List && (json['data'] as List).isNotEmpty) {
        // If data is a list, try to get the first item's content
        final firstItem = (json['data'] as List)[0];
        if (firstItem is Map && firstItem.containsKey('policy_content')) {
          dataValue = firstItem['policy_content']?.toString();
        } else if (firstItem is Map && firstItem.containsKey('data')) {
          dataValue = firstItem['data']?.toString();
        } else {
          dataValue = firstItem.toString();
        }
      } else if (json['data'] is Map) {
        // If data is a map, try to extract the content
        final dataMap = json['data'] as Map;
        if (dataMap.containsKey('policy_content')) {
          dataValue = dataMap['policy_content']?.toString();
        } else if (dataMap.containsKey('data')) {
          dataValue = dataMap['data']?.toString();
        } else {
          dataValue = jsonEncode(dataMap);
        }
      } else {
        dataValue = json['data'].toString();
      }
    }
    
    return PrivacyAndPolicyModel(
      status: json['status'] as int?,
      message: json['message'] as String?,
      data: dataValue,
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
        'message': message,
        'data': data,
      };
}
