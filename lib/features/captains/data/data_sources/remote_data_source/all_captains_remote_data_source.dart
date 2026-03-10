import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:gyms/core/utils/functions/setup_service_locator.dart';
import 'package:gyms/features/captains/data/models/captains.dart';
import 'package:gyms/features/captains/data/models/captains_model.dart';

import '../../../../../../core/utils/network/api/network_api.dart';
import '../../../../../../core/utils/network/network_request.dart';
import '../../../../../../core/utils/network/network_utils.dart';

typedef AllCaptainsResponse = Either<String, AllCaptainsList>;

abstract class AllCaptainsRemoteDataSource {
  Future<AllCaptainsResponse> fetchAllCaptains(String userId);
}

class AllCaptainsRemoteDataSourceImpl extends AllCaptainsRemoteDataSource {
  @override
  Future<AllCaptainsResponse> fetchAllCaptains(String userId) async {
    AllCaptainsResponse allNewsResponse = left("");
    var body = {"page": "1", "per_page": "100"};
    
    debugPrint('🔍 Fetching All Captains - userId: $userId');
    debugPrint('🔍 URL: ${NewApi.baseUrl}${NewApi.doServerGetCaptainsList}');
    
    await getIt<NetworkRequest>().requestFutureData<CaptainsModel>(
      Method.post,
      params: body,
      options: Options(contentType: Headers.formUrlEncodedContentType),
      url: NewApi.doServerGetCaptainsList,
      newBaseUrl: NewApi.baseUrl,
      onSuccess: (data) {
        debugPrint('✅ All Captains Success - Status: ${data.status}, Has Data: ${data.data != null}');
        debugPrint('✅ All Captains - data.data length: ${data.data?.length ?? 0}');
        debugPrint('✅ All Captains - message: ${data.message}');
        
        if (data.status == 200 && data.data != null) {
          final dataList = data.data as List?;
          if (dataList != null && dataList.isNotEmpty) {
            debugPrint('✅ All Captains - Success! Returning ${dataList.length} items');
            allNewsResponse = right(dataList.cast());
          } else {
            debugPrint('⚠️ All Captains - Status 200 but data list is empty');
            // Return empty list instead of error - this is a valid state (no captains)
            allNewsResponse = right([]);
          }
        } else if (data.status == 200 && data.data == null) {
          debugPrint('⚠️ All Captains - Status 200 but data is null');
          // Return empty list instead of error - this is a valid state (no captains)
          allNewsResponse = right([]);
        } else {
          debugPrint('❌ All Captains - Status is not 200: ${data.status}');
          String errorMsg = data.message ?? "حدث خطأ في تحميل المدربين";
          allNewsResponse = left(errorMsg);
        }
      },
      onError: (code, msg) {
        debugPrint('❌ All Captains Error - Code: $code, Message: $msg');
        String errorMessage = msg.toString();
        
        // Handle "no data" as a valid state, not an error (check first, before other checks)
        if (errorMessage.contains("لا يوجد بيانات") || 
            errorMessage.contains("لا توجد") ||
            errorMessage.contains("No data") ||
            errorMessage.contains("لا يوجد مدربين") ||
            errorMessage.contains("تأكد من البيانات المدخلة") ||
            errorMessage.contains("تأكد من") ||
            (code == 400 && errorMessage.trim().isEmpty)) {
          debugPrint('✅ All Captains - "No data" is a valid state, returning empty list');
          allNewsResponse = right([]);
          return;
        }
        
        if (errorMessage.isEmpty || errorMessage == "null" || errorMessage == code.toString()) {
          // For other errors, provide better error messages
          if (code == 1004) {
            errorMessage = "انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى";
          } else if (code == 404) {
            errorMessage = "لا توجد مدربين متاحة";
          } else {
            errorMessage = "حدث خطأ في تحميل المدربين. يرجى المحاولة مرة أخرى";
          }
          allNewsResponse = left(errorMessage);
        } else {
          allNewsResponse = left(errorMessage);
        }
      },
    );
    
    debugPrint('📤 Returning allNewsResponse: ${allNewsResponse.isRight() ? "Success" : "Error"}');
    if (allNewsResponse.isRight()) {
      debugPrint('✅ All Captains - Success! Data count: ${allNewsResponse.fold((l) => 0, (r) => r?.length ?? 0)}');
    }
    
    return allNewsResponse;
  }
}
