import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:gyms/core/utils/network/api/network_api.dart';
import 'package:gyms/core/utils/network/network_utils.dart';
import 'package:gyms/features/personal_account/data/models/member_points_history_model.dart';

abstract class MemberPointsRemoteDataSource {
  Future<Either<String, MemberPointsData>> getMemberPointsHistory(String memId);
  Future<Either<String, ActivatePointsData>> activateMemberPoints(String memId);
}

class MemberPointsRemoteDataSourceImpl implements MemberPointsRemoteDataSource {
  @override
  Future<Either<String, MemberPointsData>> getMemberPointsHistory(String memId) async {
    try {
      debugPrint("🔍 Points History API - Requesting with mem_id: $memId");
      debugPrint("🔍 Points History API - mem_id type: ${memId.runtimeType}");
      debugPrint("🔍 Points History API - mem_id isEmpty: ${memId.isEmpty}");
      debugPrint("🔍 Points History API - URL: ${NewApi.baseUrl}${NewApi.getMemberPointsHistory}");
      debugPrint("🔍 Points History API - Request body: {'mem_id': '$memId'}");
      
      final response = await DioUtils.instance.getDio().post(
            "${NewApi.baseUrl}${NewApi.getMemberPointsHistory}",
            data: FormData.fromMap({'mem_id': memId}),
          );
      
      debugPrint("📥 Points History API Response type: ${response.data.runtimeType}");
      debugPrint("📥 Points History API Response: ${response.data}");

      // Handle different response types
      dynamic responseData = response.data;
      Map<String, dynamic> jsonResponse;
      
      if (responseData is String) {
        // If response is a String, try to decode it
        try {
          jsonResponse = json.decode(responseData);
        } catch (e) {
          debugPrint("❌ Failed to decode response string: $e");
          // If decoding fails, check if it's an error message
          if (responseData.toString().trim().isEmpty || responseData.toString().toLowerCase() == "null") {
            return left("لا توجد بيانات متاحة");
          }
          return left("خطأ في تحليل البيانات: ${responseData.toString()}");
        }
      } else if (responseData is Map<String, dynamic>) {
        // If response is already a Map, use it directly
        jsonResponse = responseData;
      } else {
        debugPrint("❌ Unexpected response type: ${responseData.runtimeType}");
        return left("نوع بيانات غير متوقع من الخادم");
      }
      
      Map<String, dynamic> effectiveResponse = jsonResponse;
      if (jsonResponse.containsKey('data') && jsonResponse['data'] is Map && (jsonResponse.containsKey('code') || jsonResponse.containsKey('status'))) {
         Map<String, dynamic> innerData = jsonResponse['data'];
         if (innerData.containsKey('status')) {
           effectiveResponse = innerData;
         }
      }

      debugPrint("🔍 Parsing effectiveResponse: $effectiveResponse");
      final result = MemberPointsHistoryResponse.fromJson(effectiveResponse);
      debugPrint("🔍 Parsed result - status: ${result.status}, message: ${result.message}, data: ${result.data != null}");

      if (result.status == 200 || result.status == 1) {
        if (result.data != null) {
          debugPrint("✅ Points History API - Success! Data exists");
          debugPrint("✅ Current Points: ${result.data!.currentPoints}");
          debugPrint("✅ Points Value: ${result.data!.pointsValue}");
          debugPrint("✅ History length: ${result.data!.history?.length ?? 0}");
          debugPrint("✅ Total Records: ${result.data!.totalRecords}");
          
          // Even if history is empty, return the data (it might have currentPoints)
          return right(result.data!);
        } else {
          debugPrint("⚠️ Points History API - Status success but data is null");
          debugPrint("⚠️ effectiveResponse keys: ${effectiveResponse.keys.toList()}");
          debugPrint("⚠️ effectiveResponse['data']: ${effectiveResponse['data']}");
          return left("لا توجد بيانات متاحة");
        }
      } else {
        debugPrint("❌ Points History API - Status is not success: ${result.status}, message: ${result.message}");
        return left(result.message ?? "حدث خطأ غير معروف");
      }
    } catch (e, stackTrace) {
      debugPrint("❌❌❌ Points History API Error: $e");
      debugPrint("❌❌❌ Stack trace: $stackTrace");
      String errorMessage = "حدث خطأ غير متوقع";
      if (e is FormatException) {
        errorMessage = "خطأ في تحليل البيانات من الخادم";
      } else if (e is DioException) {
        if (e.type == DioExceptionType.connectionTimeout) {
          errorMessage = "انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى";
        } else if (e.response != null) {
          errorMessage = "خطأ من الخادم: ${e.response?.statusCode}";
        } else {
          errorMessage = "خطأ في الاتصال بالخادم";
        }
      }
      return left(errorMessage);
    }
  }

  @override
  Future<Either<String, ActivatePointsData>> activateMemberPoints(String memId) async {
    try {
      debugPrint("🔍 Activate Points API - Requesting with mem_id: $memId");
      debugPrint("🔍 Activate Points API - URL: ${NewApi.baseUrl}${NewApi.activateMemberPoints}");
      
      final response = await DioUtils.instance.getDio().post(
            "${NewApi.baseUrl}${NewApi.activateMemberPoints}",
            data: FormData.fromMap({'mem_id': memId}),
          );
      
      debugPrint("📥 Activate Points API Response type: ${response.data.runtimeType}");
      debugPrint("📥 Activate Points API Response: ${response.data}");

      // Handle different response types
      dynamic responseData = response.data;
      Map<String, dynamic> jsonResponse;
      
      if (responseData is String) {
        // If response is a String, try to decode it
        try {
          jsonResponse = json.decode(responseData);
        } catch (e) {
          debugPrint("❌ Failed to decode response string: $e");
          // If decoding fails, check if it's an error message
          if (responseData.toString().trim().isEmpty || responseData.toString().toLowerCase() == "null") {
            return left("لا توجد بيانات متاحة");
          }
          return left("خطأ في تحليل البيانات: ${responseData.toString()}");
        }
      } else if (responseData is Map<String, dynamic>) {
        // If response is already a Map, use it directly
        jsonResponse = responseData;
      } else {
        debugPrint("❌ Unexpected response type: ${responseData.runtimeType}");
        return left("نوع بيانات غير متوقع من الخادم");
      }
      
      Map<String, dynamic> effectiveResponse = jsonResponse;
      if (jsonResponse.containsKey('data') && jsonResponse['data'] is Map && (jsonResponse.containsKey('code') || jsonResponse.containsKey('status'))) {
         Map<String, dynamic> innerData = jsonResponse['data'];
         if (innerData.containsKey('status')) {
           effectiveResponse = innerData;
         }
      }

      final result = ActivatePointsResponse.fromJson(effectiveResponse);

      if (result.status == 200 || result.status == 1) {
        if (result.data != null) {
          debugPrint("✅ Activate Points API - Success! Returning data");
          return right(result.data!);
        } else {
          debugPrint("⚠️ Activate Points API - Status success but data is null");
          return left("لا توجد بيانات متاحة");
        }
      } else {
        debugPrint("❌ Activate Points API - Status is not success: ${result.status}, message: ${result.message}");
        return left(result.message ?? "حدث خطأ غير معروف");
      }
    } catch (e, stackTrace) {
      debugPrint("❌❌❌ Activate Points API Error: $e");
      debugPrint("❌❌❌ Stack trace: $stackTrace");
      String errorMessage = "حدث خطأ غير متوقع";
      if (e is FormatException) {
        errorMessage = "خطأ في تحليل البيانات من الخادم";
      } else if (e is DioException) {
        if (e.type == DioExceptionType.connectionTimeout) {
          errorMessage = "انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى";
        } else if (e.response != null) {
          errorMessage = "خطأ من الخادم: ${e.response?.statusCode}";
        } else {
          errorMessage = "خطأ في الاتصال بالخادم";
        }
      }
      return left(errorMessage);
    }
  }
}


