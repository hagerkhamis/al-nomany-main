import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:gyms/core/utils/constants.dart';
import 'package:gyms/core/utils/functions/setup_service_locator.dart';
import 'package:gyms/features/auth/login/domain/entities/employee_entity.dart';
import 'package:gyms/features/my_subscribtions/data/models/my_messages_model/my_subscribtions.dart';
import 'package:gyms/features/my_subscribtions/data/models/my_messages_model/my_subscribtions_model.dart';
import 'package:hive/hive.dart';

import '../../../../../core/utils/network/api/network_api.dart';
import '../../../../../core/utils/network/network_request.dart';
import '../../../../../core/utils/network/network_utils.dart';

typedef MySubscribtionsResponse = Either<String, AllSubscribtionsList>;

abstract class MySubscribtionsRemoteDataSource {
  Future<MySubscribtionsResponse> fetchAllMosalat();
}

class MySubscribtionsRemoteDataSourceImpl
    extends MySubscribtionsRemoteDataSource {
  @override
  Future<MySubscribtionsResponse> fetchAllMosalat() async {
    final completer = Completer<MySubscribtionsResponse>();
    var box = Hive.box<EmployeeEntity>(kEmployeeDataBox);

    final employee = box.get(kEmployeeDataBox);
    if (employee == null) {
      return left("لم يتم العثور على بيانات المستخدم. يرجى تسجيل الدخول مرة أخرى");
    }
    
    // Use memId if available, otherwise use mCode as fallback, or phone, or default "1"
    final userId = employee.memId ?? employee.mCode ?? employee.phone ?? "1";
    
    var body = {
      "page": "1",
      "per_page": "100",
      "mem_id": userId
    };
    
    debugPrint('🔍 Fetching My Subscriptions - memId: ${employee.memId}, mCode: ${employee.mCode}, phone: ${employee.phone}');
    debugPrint('🔍 Using userId: $userId');
    debugPrint('🔍 URL: ${NewApi.baseUrl}${NewApi.doServerGetMySubscribtions}');
    
    // Add timeout handling
    Timer(const Duration(seconds: 30), () {
      if (!completer.isCompleted) {
        debugPrint('⏰ My Subscriptions API - Timeout after 30 seconds');
        completer.complete(left("انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى"));
      }
    });
    
    await getIt<NetworkRequest>().requestFutureData<MySubscribtionsModel>(
      Method.post,
      params: body,
      options: Options(contentType: Headers.formUrlEncodedContentType),
      url: NewApi.doServerGetMySubscribtions,
      newBaseUrl: NewApi.baseUrl,
      onSuccess: (data) {
        debugPrint('✅ My Subscriptions Success - Status: ${data.status}, Has Data: ${data.data != null}');
        debugPrint('✅ Data type: ${data.data.runtimeType}');
        if (data.data != null) {
          debugPrint('✅ Data length: ${(data.data as List?)?.length ?? "N/A"}');
        }
        debugPrint('✅ Message: ${data.message}');
        
        MySubscribtionsResponse response;
        if (data.status == 200 && data.data != null) {
          final dataList = data.data as List?;
          if (dataList != null && dataList.isNotEmpty) {
            debugPrint('✅ Returning data with ${dataList.length} items');
            response = right(dataList.cast());
          } else {
            debugPrint('⚠️ Status 200 but data list is empty');
            String errorMsg = data.message ?? "لا توجد اشتراكات متاحة";
            response = left(errorMsg);
          }
        } else if (data.status == 200 && data.data == null) {
          debugPrint('⚠️ Status 200 but data is null, message: ${data.message}');
          String errorMsg = data.message ?? "لا توجد اشتراكات متاحة";
          response = left(errorMsg);
        } else {
          debugPrint('❌ Status is not 200: ${data.status}, message: ${data.message}');
          String errorMsg = data.message ?? "حدث خطأ في جلب الاشتراكات";
          response = left(errorMsg);
        }
        
        if (!completer.isCompleted) {
          debugPrint('✅ Completing completer with response');
          completer.complete(response);
        } else {
          debugPrint('⚠️ Completer already completed!');
        }
      },
      onError: (code, msg) {
        debugPrint('❌ My Subscriptions Error - Code: $code, Message: $msg');
        String errorMessage = msg.toString();
        if (errorMessage.isEmpty || errorMessage == "null" || errorMessage == code.toString()) {
          // If message is just the code or empty, provide a better message
          if (code == 1004) {
            errorMessage = "انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى";
          } else if (code == 404) {
            errorMessage = "لا توجد اشتراكات متاحة";
          } else {
            errorMessage = "حدث خطأ في جلب الاشتراكات. يرجى المحاولة مرة أخرى";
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
        debugPrint('⏰ My Subscriptions API - Completer future timed out after 35 seconds');
        return left("انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى");
      },
    );
  }
}
