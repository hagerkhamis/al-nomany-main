import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:gyms/features/auth/login/data/models/login_model/login_model/employee_model.dart';

import '../../../../../../core/utils/network/network_request.dart';
import '../../../../../core/utils/functions/setup_service_locator.dart';
import '../../../../../core/utils/network/api/network_api.dart';
import '../../../../../core/utils/network/network_utils.dart';

typedef GetProfileResponse = Either<String, EmployeeModel>;

abstract class GetProfileRemoteDataSource {
  Future<GetProfileResponse> getProfile(
    String userId,
  );
}

class GetProfileRemoteDataSourceImpl extends GetProfileRemoteDataSource {
  @override
  Future<GetProfileResponse> getProfile(
    String userId,
  ) async {
    final completer = Completer<GetProfileResponse>();
    
    debugPrint('🚀 Starting getProfile for userId: $userId');
    debugPrint('🚀 URL: ${NewApi.baseUrl}${NewApi.doServerGetProfileApiCall}');

    var body = {
      "mem_id": userId,
    };

    // Add timeout handling
    Timer(const Duration(seconds: 30), () {
      if (!completer.isCompleted) {
        debugPrint('⏰ GetProfile API - Timeout after 30 seconds');
        completer.complete(left("انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى"));
      }
    });

    await getIt<NetworkRequest>().requestFutureData<EmployeeModel>(
      Method.post,
      params: body,
      options: Options(contentType: Headers.formUrlEncodedContentType),
      url: NewApi.doServerGetProfileApiCall,
      newBaseUrl: NewApi.baseUrl,
      onSuccess: (data) {
        debugPrint('🔍 GetProfile API - onSuccess called!');
        debugPrint('🔍 GetProfile API - Status: ${data.status}');
        debugPrint('🔍 GetProfile API - Data: ${data.data != null}');
        debugPrint('🔍 GetProfile API - LogoutOption: ${data.logoutOption}');
        
        GetProfileResponse response;
        if (data.status == 200) {
          debugPrint('✅ GetProfile API - Success!');
          response = right(data);
        } else {
          debugPrint('❌ GetProfile API - Status is not 200: ${data.status}');
          response = left(data.message?.toString() ?? "حدث خطأ في جلب الملف الشخصي");
        }
        
        if (!completer.isCompleted) {
          debugPrint('✅ Completing completer with response');
          completer.complete(response);
        } else {
          debugPrint('⚠️ Completer already completed!');
        }
      },
      onError: (code, msg) {
        debugPrint('❌ GetProfile API - onError called! Code: $code, Message: $msg');
        String errorMessage = msg.toString();
        if (errorMessage.isEmpty || errorMessage == "null" || errorMessage == code.toString()) {
          if (code == 1004) {
            errorMessage = "انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى";
          } else if (code == 404) {
            errorMessage = "المستخدم غير موجود";
          } else {
            errorMessage = "حدث خطأ في جلب الملف الشخصي. يرجى المحاولة مرة أخرى";
          }
        }
        
        if (!completer.isCompleted) {
          debugPrint('✅ Completing completer with error');
          completer.complete(left(errorMessage));
        } else {
          debugPrint('⚠️ Completer already completed!');
        }
      },
    );
    
    debugPrint('⏳ Waiting for completer.future...');
    return await completer.future.timeout(
      const Duration(seconds: 35), // Overall timeout for the future
      onTimeout: () {
        debugPrint('⏰ GetProfile API - Completer future timed out after 35 seconds');
        return left("انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى");
      },
    );
  }
}
