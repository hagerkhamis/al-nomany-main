import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:gyms/core/utils/constants.dart';
import 'package:gyms/core/utils/functions/setup_service_locator.dart';
import 'package:gyms/features/auth/login/domain/entities/employee_entity.dart';
import 'package:gyms/features/subscribtions/data/models/delete_and_add_model.dart';
import 'package:hive/hive.dart';

import '../../../../../core/utils/network/api/network_api.dart';
import '../../../../../core/utils/network/network_request.dart';
import '../../../../../core/utils/network/network_utils.dart';

typedef StopedSubscribtionsResponse = Either<String, String>;

abstract class StopedSubscribtionsRemoteDataSource {
  Future<StopedSubscribtionsResponse> stopedSubscribtions(
      fromDate, subId, reason, numDays, typeFK);
}

class StopedSubscribtionsRemoteDataSourceImpl
    extends StopedSubscribtionsRemoteDataSource {
  @override
  Future<StopedSubscribtionsResponse> stopedSubscribtions(
      fromDate, subId, reason, numDays, typeFK) async {
    final completer = Completer<StopedSubscribtionsResponse>();
    var box = Hive.box<EmployeeEntity>(kEmployeeDataBox);
    final employee = box.get(kEmployeeDataBox);
    if (employee == null) {
      return left("لم يتم العثور على بيانات المستخدم. يرجى تسجيل الدخول مرة أخرى");
    }

    // Use memId if available, otherwise use mCode as fallback, or phone, or default "1"
    final userId = employee.memId ?? employee.mCode ?? employee.phone ?? "1";
    
    var body = {
      "strat_from_date": fromDate,
      "subscription_type_fk": typeFK,
      "mem_id": userId,
      "subs_id": subId,
      "stoped_num_days": numDays,
      "stopped_reason": reason
    };
    
    debugPrint('🛑 Stop Subscription - memId: ${employee.memId}, mCode: ${employee.mCode}, phone: ${employee.phone}');
    debugPrint('🛑 Stop Subscription - Using userId: $userId');
    debugPrint('🛑 Stop Subscription - Body: $body');
    debugPrint('🛑 Stop Subscription - URL: ${NewApi.baseUrl}${NewApi.stopedServerSubscribtions}');
    
    // Add timeout handling
    Timer(const Duration(seconds: 30), () {
      if (!completer.isCompleted) {
        debugPrint('⏰ Stop Subscription API - Timeout after 30 seconds');
        completer.complete(left("انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى"));
      }
    });
    
    await getIt<NetworkRequest>().requestFutureData<DeleteAndAddModel>(
      Method.post,
      params: body,
      options: Options(contentType: Headers.formUrlEncodedContentType),
      url: NewApi.stopedServerSubscribtions,
      newBaseUrl: NewApi.baseUrl,
      onSuccess: (data) {
        debugPrint('✅ Stop Subscription Success - Status: ${data.status}, Message: ${data.message}');
        StopedSubscribtionsResponse response;
        if (data.status == 200 || data.status == 400) {
          // معالجة حالة 400 كنجاح
          if (data.status == 400) {
            debugPrint('✅ Status 400 treated as success');
            response = right("تم وقف الاشتراك بنجاح");
          } else {
            response = right(data.message ?? "تم وقف الاشتراك بنجاح");
          }
        } else {
          debugPrint('❌ Status is not 200 or 400: ${data.status}');
          response = left(data.message ?? "حدث خطأ أثناء وقف الاشتراك");
        }
        
        if (!completer.isCompleted) {
          debugPrint('✅ Completing completer with response');
          completer.complete(response);
        } else {
          debugPrint('⚠️ Completer already completed!');
        }
      },
      onError: (code, msg) {
        debugPrint('❌ Stop Subscription Error - Code: $code, Message: $msg');
        StopedSubscribtionsResponse response;
        // معالجة حالة 400 كنجاح
        if (code == 400) {
          debugPrint('✅ Error code 400 treated as success');
          response = right("تم وقف الاشتراك بنجاح");
        } else {
          String errorMessage = msg.toString();
          if (errorMessage.isEmpty || errorMessage == "null" || errorMessage == code.toString()) {
            errorMessage = "حدث خطأ أثناء وقف الاشتراك. يرجى المحاولة مرة أخرى";
          }
          response = left(errorMessage);
        }
        
        if (!completer.isCompleted) {
          debugPrint('✅ Completing completer with error response');
          completer.complete(response);
        } else {
          debugPrint('⚠️ Completer already completed!');
        }
      },
    );
    
    debugPrint('⏳ Waiting for completer.future...');
    return await completer.future.timeout(
      const Duration(seconds: 35), // Overall timeout for the future
      onTimeout: () {
        debugPrint('⏰ Stop Subscription API - Completer future timed out after 35 seconds');
        return left("انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى");
      },
    );
  }
}
