import 'dart:async';
import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:gyms/core/utils/constants.dart';
import 'package:gyms/core/utils/functions/setup_service_locator.dart';
import 'package:gyms/features/auth/login/domain/entities/employee_entity.dart';
import 'package:gyms/features/subscribtions/data/models/my_messages_model/subscribtions.dart';
import 'package:gyms/features/subscribtions/data/models/my_messages_model/subscribtions_model.dart';
import 'package:hive/hive.dart';

import '../../../../../core/utils/network/api/network_api.dart';
import '../../../../../core/utils/network/network_request.dart';
import '../../../../../core/utils/network/network_utils.dart' show Method, DioUtils;

typedef AllSubscribtionsResponse = Either<String, AllSubscribtionsList>;

abstract class SubscribtionsRemoteDataSource {
  Future<AllSubscribtionsResponse> fetchAllSubscribtions({String type = 'basic'});
}

class SubscribtionsRemoteDataSourceImpl extends SubscribtionsRemoteDataSource {
  @override
  Future<AllSubscribtionsResponse> fetchAllSubscribtions({String type = 'basic'}) async {
    final box = Hive.box<EmployeeEntity>(kEmployeeDataBox);
    final branchId = box.get(kEmployeeDataBox)?.branchIdFk;
    final memId = box.get(kEmployeeDataBox)?.memId;

    if (branchId == null || memId == null) {
      return left('User session data not found');
    }

    // For basic subscriptions, use the original endpoint and parameters
    if (type == 'basic') {
      final body = {
        'page': '1',
        'per_page': '100',
        'branch_id': branchId,
        'mem_id': memId,
        'subscription_type': 'basic',
      };
      
      return _fetchSubscriptions(NewApi.doServerGetSubscribtions, body, type);
    } 
    // For private and locker subscriptions, use the tabs endpoint with direct Dio
    // to bypass BaseResponse parsing issues with 'status' vs 'code'
    else {
      try {
        final body = {
          'page': '1',
          'per_page': '100',
          'branch_id_fk': branchId,
          'mem_id': memId,
          'data': '{"subscription_type":"$type"}',
        };
        
        debugPrint("Calling Tabs API for $type");
        final response = await DioUtils.instance.getDio().post(
              "${NewApi.baseUrl}${NewApi.getSubscriptionsTabs}",
              data: FormData.fromMap(body),
            );
        
        debugPrint("Tabs API Response for $type: ${response.data}");

        final Map<String, dynamic> jsonResponse = response.data is String 
            ? json.decode(response.data) 
            : response.data;
        
        // Handle standard project wrapper {"code": 0, "data": {...}}
        final Map<String, dynamic> effectiveData = (jsonResponse.containsKey('code') && jsonResponse.containsKey('data'))
            ? jsonResponse['data']
            : jsonResponse;

        debugPrint("Effective Data for model: $effectiveData");

        final model = SubscribtionsModel.fromJson(effectiveData, type: type);
        
        debugPrint("Parsed Model Data Count: ${model.data?.length ?? 0}");

        if (model.status == 200 || model.status == 1) {
          if (model.data == null || model.data!.isEmpty) {
             debugPrint("Warning: No subscriptions found for $type in response");
          }
          return right(model.data ?? []);
        } else {
          return left(model.message ?? "Error fetching $type subscriptions");
        }
      } catch (e) {
        debugPrint("Error fetching $type subscriptions: $e");
        return left("Error: $e");
      }
    }
  }

  Future<AllSubscribtionsResponse> _fetchSubscriptions(
    String endpoint,
    dynamic body,
    String type, {
    bool isFormData = false,
  }) async {
    try {
      final completer = Completer<AllSubscribtionsResponse>();
      
      debugPrint("🔵 [Subscribtions] Fetching $type subscriptions from: $endpoint");
      debugPrint("🔵 [Subscribtions] Request body: $body");
      
      if (isFormData) {
        await getIt<NetworkRequest>().requestFutureData<SubscribtionsModel>(
          Method.post,
          url: endpoint,
          newBaseUrl: NewApi.baseUrl,
          formData: body as FormData,
          isFormData: true,
          options: Options(contentType: Headers.formUrlEncodedContentType),
          onSuccess: (data) {
            debugPrint("✅ [Subscribtions] Success response for $type: status=${data.status}, dataCount=${data.data?.length ?? 0}");
            AllSubscribtionsResponse response;
            // Treat status 200 with empty/null data as a valid empty state
            if (data.status == 200) {
               response = right(data.data ?? []);
            } else if (data.data != null && data.data!.isNotEmpty) {
              response = right(data.data!);
            } else {
              debugPrint("⚠️ [Subscribtions] Status ${data.status} with no data for $type");
              response = left(data.message ?? 'لا توجد اشتراكات متاحة');
            }
            
            if (!completer.isCompleted) {
              completer.complete(response);
            }
          },
          onError: (code, msg) {
            debugPrint("❌ [Subscribtions] Error for $type: code=$code, msg=$msg");
            AllSubscribtionsResponse response;
            // Check if it's a "no data" message
            if (msg.contains("لا يوجد") || msg.contains("لا توجد") || msg.contains("تأكد من")) {
              response = right([]);
            } else {
              response = left('حدث خطأ في جلب الاشتراكات: $msg');
            }
            
            if (!completer.isCompleted) {
              completer.complete(response);
            }
          },
        );
      } else {
        await getIt<NetworkRequest>().requestFutureData<SubscribtionsModel>(
          Method.post,
          url: endpoint,
          newBaseUrl: NewApi.baseUrl,
          params: body,
          isFormData: false,
          options: Options(contentType: Headers.formUrlEncodedContentType),
          onSuccess: (data) {
            debugPrint("✅ [Subscribtions] Success response for $type: status=${data.status}, dataCount=${data.data?.length ?? 0}");
            AllSubscribtionsResponse response;
            // Treat status 200 with empty/null data as a valid empty state
            if (data.status == 200) {
               response = right(data.data ?? []);
            } else if (data.data != null && data.data!.isNotEmpty) {
              response = right(data.data!);
            } else {
              debugPrint("⚠️ [Subscribtions] Status ${data.status} with no data for $type");
              response = left(data.message ?? 'لا توجد اشتراكات متاحة');
            }
            
            if (!completer.isCompleted) {
              completer.complete(response);
            }
          },
          onError: (code, msg) {
            debugPrint("❌ [Subscribtions] Error for $type: code=$code, msg=$msg");
            AllSubscribtionsResponse response;
            // Check if it's a "no data" message
            if (msg.contains("لا يوجد") || msg.contains("لا توجد") || msg.contains("تأكد من")) {
              response = right([]);
            } else {
              response = left('حدث خطأ في جلب الاشتراكات: $msg');
            }
            
            if (!completer.isCompleted) {
              completer.complete(response);
            }
          },
        );
      }
      
      return await completer.future;
    } catch (e) {
      debugPrint("❌ [Subscribtions] Exception for $type: $e");
      return left('حدث خطأ في جلب الاشتراكات: $e');
    }
  }
}
