import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../../../core/utils/functions/setup_service_locator.dart';
import '../../../../../../core/utils/network/api/network_api.dart';
import '../../../../../../core/utils/network/network_request.dart';
import '../../../../../../core/utils/network/network_utils.dart';
import 'package:hive/hive.dart';
import 'package:gyms/core/utils/constants.dart';
import 'package:gyms/features/auth/login/domain/entities/employee_entity.dart';
import 'package:gyms/features/personal_account/data/models/member_stop_details_model.dart';

abstract class MemberStopsRemoteDataSource {
  Future<Either<String, MemberStopData>> getMemberStopDetails(String memId);
  Future<Either<String, String>> deleteMemberStop(String stopId, String subsId, String subscriptionTitle, String stopFromDate);
}

class MemberStopsRemoteDataSourceImpl implements MemberStopsRemoteDataSource {
  @override
  Future<Either<String, MemberStopData>> getMemberStopDetails(String memId) async {
    try {
      debugPrint("🔍 API Call: ${NewApi.baseUrl}${NewApi.getMemberStopDetails} with mem_id: $memId");
      final response = await DioUtils.instance.getDio().post(
            "${NewApi.baseUrl}${NewApi.getMemberStopDetails}",
            data: FormData.fromMap({'mem_id': memId}),
          );

      debugPrint("📥 Response received: ${response.statusCode}");
      debugPrint("📥 Response data type: ${response.data.runtimeType}");
      debugPrint("📥 Response data: ${response.data}");

      String responseDataString = response.data.toString().trim();
      if (responseDataString.isEmpty || responseDataString == "null") {
        debugPrint("⚠️ Response data is empty or null");
        return left("الخادم لم يعد بأي بيانات. يرجى المحاولة مرة أخرى");
      }

      Map<String, dynamic> jsonResponse;
      try {
        if (response.data is String) {
          jsonResponse = json.decode(response.data);
        } else {
          jsonResponse = response.data as Map<String, dynamic>;
        }
      } catch (e) {
        debugPrint("❌ Failed to parse response: $e");
        return left("خطأ في تحليل البيانات من الخادم: $e");
      }

      debugPrint("📋 Parsed JSON keys: ${jsonResponse.keys}");
      debugPrint("📋 JSON status: ${jsonResponse['status']}, code: ${jsonResponse['code']}");

      // Handle AdapterInterceptor format: {"code": 0, "data": {...}, "message": "..."}
      Map<String, dynamic> effectiveResponse;
      if (jsonResponse.containsKey('data') && jsonResponse['data'] is Map) {
        final innerData = jsonResponse['data'] as Map<String, dynamic>;
        // Check if inner data has status/message (actual API response)
        if (innerData.containsKey('status') || innerData.containsKey('message')) {
          effectiveResponse = innerData;
        } else {
          // If inner data doesn't have status, use the outer response
          effectiveResponse = jsonResponse;
        }
      } else {
        effectiveResponse = jsonResponse;
      }

      debugPrint("📋 Effective response keys: ${effectiveResponse.keys}");
      debugPrint("📋 Effective response status: ${effectiveResponse['status']}");

      final result = MemberStopDetailsResponse.fromJson(effectiveResponse);

      debugPrint("📋 Parsed result - status: ${result.status}, message: ${result.message}, has data: ${result.data != null}");

      if (result.status == 1 || result.status == 200) {
        if (result.data != null) {
          debugPrint("✅ Success - returning data");
          return right(result.data!);
        } else {
          debugPrint("⚠️ Status is success but data is null");
          return left("لا توجد بيانات متاحة");
        }
      } else {
        debugPrint("❌ Status is not success: ${result.status}");
        String errorMessage = result.message ?? "حدث خطأ غير معروف";
        if (errorMessage.isEmpty) {
          errorMessage = "حدث خطأ غير معروف (Status: ${result.status})";
        }
        return left(errorMessage);
      }
    } catch (e, stackTrace) {
      debugPrint("❌❌❌ Exception in getMemberStopDetails: $e");
      debugPrint("❌❌❌ Stack trace: $stackTrace");
      String errorMessage = "حدث خطأ غير متوقع";
      if (e is DioException) {
        if (e.type == DioExceptionType.connectionTimeout) {
          errorMessage = "انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى";
        } else if (e.type == DioExceptionType.receiveTimeout) {
          errorMessage = "انتهت مهلة استقبال البيانات. يرجى المحاولة مرة أخرى";
        } else if (e.response != null) {
          errorMessage = "خطأ من الخادم: ${e.response?.statusCode}";
        } else {
          errorMessage = "خطأ في الاتصال بالخادم";
        }
      } else if (e is FormatException) {
        errorMessage = "خطأ في تحليل البيانات من الخادم";
      }
      return left(errorMessage);
    }
  }

  @override
  Future<Either<String, String>> deleteMemberStop(String stopId, String subsId, String subscriptionTitle, String stopFromDate) async {
    try {
      List<String> potentialSubsIds = [];
      
      // If we already have a valid subsId from the model, use it as the first choice
      if (subsId.isNotEmpty && subsId != "null" && subsId != "0") {
        potentialSubsIds.add(subsId);
      }

      // Collect ALL matching subscriptions by title as potential candidates
      final box = Hive.box<EmployeeEntity>(kEmployeeDataBox);
      final memId = box.get(kEmployeeDataBox)?.memId ?? "";
      
      final subsResponse = await DioUtils.instance.getDio().post(
            "${NewApi.baseUrl}${NewApi.doServerGetMySubscribtions}",
            data: FormData.fromMap({'mem_id': memId}),
          );
      
      final Map<String, dynamic> wrappedData = json.decode(subsResponse.data);
      final dynamic originalData = wrappedData['data'];
      
      if (originalData != null && originalData is Map<String, dynamic>) {
         if (originalData['status'] == 200 || originalData['status'] == 1) {
           final dynamic listData = originalData['data'];
            if (listData is List) {
              for (var sub in listData) {
                String subName = sub['subs_name']?.toString() ?? "";
                String subId = sub['subs_id']?.toString() ?? "";
                String subStopFrom = sub['stop_from_ar']?.toString() ?? "";
                
                if (subName.trim() == subscriptionTitle.trim()) {
                  // If date matches, put it at the start of the list to try first
                  if (subStopFrom.isNotEmpty && subStopFrom == stopFromDate) {
                    potentialSubsIds.insert(0, subId);
                  } else {
                    potentialSubsIds.add(subId);
                  }
                }
              }
            }
         }
      }

      // Remove duplicates and empty strings
      potentialSubsIds = potentialSubsIds.where((id) => id.isNotEmpty && id != "null").toSet().toList();

      if (potentialSubsIds.isEmpty) {
        return left("لم يتم العثور على اشتراك مطابق لهذا الوقف ($subscriptionTitle)");
      }

      // THE ULTIMATE BRUTE FORCE: Try each ID until one works
      String lastErrorMessage = "فشل الحذف";
      
      for (String currentId in potentialSubsIds) {
        debugPrint("Trying to delete with StopId: $stopId and SubsId: $currentId");
        
        try {
          final response = await DioUtils.instance.getDio().post(
                "${NewApi.baseUrl}${NewApi.deleteStoppedSubscription}",
                data: FormData.fromMap({
                  'stop_id': stopId,
                  'subs_id': currentId,
                }),
              );

          final dynamic data = response.data;
          Map<String, dynamic> jsonResponse;
          if (data is String) {
            jsonResponse = json.decode(data);
          } else {
            jsonResponse = data as Map<String, dynamic>;
          }

          // Unwrap AdapterInterceptor data if present
          if (jsonResponse.containsKey('data') && jsonResponse['data'] is Map) {
            final innerData = jsonResponse['data'] as Map<String, dynamic>;
            if (innerData.containsKey('status') || innerData.containsKey('message')) {
              jsonResponse = innerData;
            }
          }
          
          final int? status = int.tryParse(jsonResponse['status']?.toString() ?? "");
          final int? code = int.tryParse(jsonResponse['code']?.toString() ?? "");
          
          if (status == 200 || status == 1 || code == 200 || code == 1) {
            return right(jsonResponse['message'] ?? "تم الحذف بنجاح");
          } else {
            lastErrorMessage = jsonResponse['message']?.toString() ?? "خطأ غير معروف";
            // If the error is specific to "Record not found", continue to next ID
            if (lastErrorMessage.contains("غير موجود") || lastErrorMessage.contains("not found")) {
              debugPrint("ID $currentId failed with 'Not Found', trying next...");
              continue; 
            } else {
              // If it's another error (like connection), stop and return it
              return left(lastErrorMessage);
            }
          }
        } catch (e) {
          debugPrint("Attempt with ID $currentId failed: $e");
          lastErrorMessage = "خطأ في الاتصال: $e";
        }
      }

      return left(lastErrorMessage);
    } catch (e) {
      debugPrint("Global Delete Error: $e");
      return left("حدث خطأ غير متوقع: $e");
    }
  }
}
