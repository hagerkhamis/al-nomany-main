import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:gyms/core/utils/constants.dart';
import 'package:gyms/core/utils/functions/setup_service_locator.dart';
import 'package:gyms/features/inbody/data/models/all_inbody.dart';
import 'package:hive/hive.dart';
import '../../../../../../core/utils/network/api/network_api.dart';
import '../../../../../../core/utils/network/network_request.dart';
import '../../../../../../core/utils/network/network_utils.dart';
import '../../../../auth/login/domain/entities/employee_entity.dart';
import '../../models/my_inbody_model.dart';

typedef AllInbodyResponse = Either<String, AllInbodyList>;

abstract class AllInbodyRemoteDataSource {
  Future<AllInbodyResponse> fetchAllInbody(String userId);
}

class AllInbodyRemoteDataSourceImpl extends AllInbodyRemoteDataSource {
  @override
  Future<AllInbodyResponse> fetchAllInbody(String userId) async {
    final completer = Completer<AllInbodyResponse>();
    var box = Hive.box<EmployeeEntity>(kEmployeeDataBox);
    final employee = box.get(kEmployeeDataBox);
    
    // Use userId parameter, or fallback to employee data, or default "1"
    final memId = userId.isNotEmpty ? userId : (employee?.memId ?? employee?.mCode ?? employee?.phone ?? "1");
    
    var body = {
      "page": "1",
      "per_page": "100",
      "mem_id": memId
    };
    
    debugPrint('🔍 Fetching Inbody - userId parameter: $userId');
    debugPrint('🔍 Fetching Inbody - employee memId: ${employee?.memId}, mCode: ${employee?.mCode}, phone: ${employee?.phone}');
    debugPrint('🔍 Fetching Inbody - Using mem_id: $memId');
    debugPrint('🔍 URL: ${NewApi.baseUrl}${NewApi.doServerGetInbodyList}');

    // Add timeout handling
    Timer(const Duration(seconds: 30), () {
      if (!completer.isCompleted) {
        debugPrint('⏰ Inbody API - Timeout after 30 seconds');
        completer.complete(left("انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى"));
      }
    });
    
    await getIt<NetworkRequest>().requestFutureData<MyInbodyModel>(
      Method.post,
      params: body,
      options: Options(contentType: Headers.formUrlEncodedContentType),
      url: NewApi.doServerGetInbodyList,
      newBaseUrl: NewApi.baseUrl,
      onSuccess: (data) {
        debugPrint('✅ Inbody Success - Status: ${data.status}, Has Data: ${data.data != null}');
        debugPrint('✅ Data type: ${data.data.runtimeType}');
        if (data.data != null) {
          debugPrint('✅ Data length: ${(data.data as List?)?.length ?? "N/A"}');
        }
        debugPrint('✅ Message: ${data.message}');
        
        AllInbodyResponse response;
        if (data.status == 200 && data.data != null) {
          final dataList = data.data as List?;
          if (dataList != null && dataList.isNotEmpty) {
            debugPrint('✅ Returning data with ${dataList.length} items');
            response = right(dataList.cast());
          } else {
            debugPrint('⚠️ Status 200 but data list is empty');
            String errorMsg = data.message ?? "لا توجد نتائج InBody متاحة";
            response = left(errorMsg);
          }
        } else if (data.status == 200 && data.data == null) {
          debugPrint('⚠️ Status 200 but data is null, message: ${data.message}');
          String errorMsg = data.message ?? "لا توجد نتائج InBody متاحة";
          response = left(errorMsg);
        } else {
          debugPrint('❌ Status is not 200: ${data.status}, message: ${data.message}');
          String errorMsg = data.message ?? "حدث خطأ في جلب نتائج InBody";
          response = left(errorMsg);
        }
        
        if (!completer.isCompleted) {
          completer.complete(response);
        }
      },
      onError: (code, msg) {
        debugPrint('❌ Inbody Error - Code: $code, Message: $msg');
        String errorMessage = msg.toString();
        if (errorMessage.isEmpty || errorMessage == "null" || errorMessage == code.toString()) {
          // If message is just the code or empty, provide a better message
          if (code == 1004) {
            errorMessage = "انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى";
          } else if (code == 404) {
            errorMessage = "لا توجد نتائج InBody متاحة";
          } else {
            errorMessage = "حدث خطأ في جلب نتائج InBody. يرجى المحاولة مرة أخرى";
          }
        }
        
        if (!completer.isCompleted) {
          completer.complete(left(errorMessage));
        }
      },
    );
    
    return await completer.future.timeout(
      const Duration(seconds: 35),
      onTimeout: () {
        debugPrint('⏰ Inbody API - Completer future timed out after 35 seconds');
        return left("انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى");
      },
    );
  }
}
