import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:gyms/core/utils/constants.dart';
import 'package:gyms/core/utils/functions/setup_service_locator.dart';
import 'package:gyms/features/auth/login/domain/entities/employee_entity.dart';
import 'package:hive/hive.dart';
import '../../../../../../core/utils/network/api/network_api.dart';
import '../../../../../../core/utils/network/network_request.dart';
import '../../../../../../core/utils/network/network_utils.dart';
import '../../models/my_messages_model/datum.dart';
import '../../models/my_messages_model/my_messages_model.dart';

typedef AllMessagesResponse = Either<String, AllMessagesList>;

abstract class AllMessagesRemoteDataSource {
  Future<AllMessagesResponse> fetchAllMessages(String userId, String seen);
}

class AllMessagesRemoteDataSourceImpl extends AllMessagesRemoteDataSource {
  @override
  Future<AllMessagesResponse> fetchAllMessages(
      String userId, String seen) async {
    var box = Hive.box<EmployeeEntity>(kEmployeeDataBox);

    AllMessagesResponse allMessagesResponse = left("");
    
    // Get user_id from box or use provided userId
    String? user_id;
    if (box.get(kEmployeeDataBox) != null) {
      user_id = box.get(kEmployeeDataBox)!.memId.toString();
    } else {
      user_id = userId;
    }
    
    debugPrint('🚀 Starting fetchAllMessages');
    debugPrint('🔍 userId parameter: $userId');
    debugPrint('🔍 seen parameter: $seen');
    debugPrint('🔍 user_id from box: $user_id');
    
    var body = {
      "page": "1",
      "per_page": "100",
      "user_id": user_id,
    };
    
    debugPrint('📤 Request body: $body');
    
    await getIt<NetworkRequest>().requestFutureData<MyMessagesModel>(
      Method.post,
      params: body,
      options: Options(contentType: Headers.formUrlEncodedContentType),
      url: NewApi.doServerAllMessageApiCall,
      newBaseUrl: NewApi.baseUrl,
      onSuccess: (data) {
        debugPrint('🔍 Messages API - data.status: ${data.status}');
        debugPrint('🔍 Messages API - data.data is null: ${data.data == null}');
        debugPrint('🔍 Messages API - data.data length: ${data.data?.length ?? 0}');
        debugPrint('🔍 Messages API - data.message: ${data.message}');
        
        if (data.status == 200 && data.data != null) {
          final dataList = data.data as List?;
          if (dataList != null && dataList.isNotEmpty) {
            debugPrint('✅ Messages API - Success! Returning ${dataList.length} items');
            allMessagesResponse = right(dataList.cast());
          } else {
            debugPrint('⚠️ Messages API - Status 200 but data list is empty');
            // Return empty list instead of error - this is a valid state (no messages)
            allMessagesResponse = right([]);
          }
        } else if (data.status == 200 && data.data == null) {
          debugPrint('⚠️ Messages API - Status 200 but data is null');
          // Return empty list instead of error - this is a valid state (no messages)
          allMessagesResponse = right([]);
        } else {
          debugPrint('❌ Messages API - Status is not 200: ${data.status}');
          String errorMsg = data.message ?? "حدث خطأ في تحميل الرسائل";
          allMessagesResponse = left(errorMsg);
        }
      },
      onError: (code, msg) {
        debugPrint('❌ Messages API - Error: code=$code, msg=$msg');
        String errorMessage = msg.toString();
        
        // Handle "no data" as a valid state, not an error
        if (errorMessage.contains("لا يوجد بيانات") || 
            errorMessage.contains("لا توجد") ||
            errorMessage.contains("No data") ||
            errorMessage.contains("no data")) {
          debugPrint('✅ Messages API - "No data" is a valid state, returning empty list');
          allMessagesResponse = right([]);
        } else {
          // For other errors, return the error message
          if (errorMessage.isEmpty || errorMessage == "null" || errorMessage == code.toString()) {
            if (code == 1004) {
              errorMessage = "انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى";
            } else if (code == 404) {
              errorMessage = "لا توجد إشعارات متاحة";
            } else {
              errorMessage = "حدث خطأ في تحميل الإشعارات. يرجى المحاولة مرة أخرى";
            }
          }
          allMessagesResponse = left(errorMessage);
        }
      },
    );
    
    debugPrint('📤 Returning allMessagesResponse: ${allMessagesResponse.isRight() ? "Success" : "Error"}');
    if (allMessagesResponse.isRight()) {
      debugPrint('✅ Messages API - Success! Data count: ${allMessagesResponse.fold((l) => 0, (r) => r?.length ?? 0)}');
    }
    
    return allMessagesResponse;
  }
}
