import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../../../core/utils/network/api/network_api.dart';
import '../../../../../../core/utils/network/network_utils.dart' show DioUtils, Method;
import '../../../../../../core/utils/network/exception/error_status.dart';
import '../../models/my_messages_model/offers.dart';
import '../../models/my_messages_model/my_offers_model.dart';

typedef AllOffersResponse = Either<String, AllOffersList>;

abstract class AllOffersRemoteDataSource {
  Future<AllOffersResponse> fetchAllOffers(String userId);
}

class AllOffersRemoteDataSourceImpl extends AllOffersRemoteDataSource {
  @override
  Future<AllOffersResponse> fetchAllOffers(String userId) async {
    var body = {"page": "1", "per_page": "100", "mem_id": userId};
    
    debugPrint('🚀 Starting fetchAllOffers for userId: $userId');
    
    try {
      debugPrint('📡 Calling requestDataFuture for Offers...');
      
      final completer = Completer<AllOffersResponse>();
      
      // Set baseUrl before making request
      DioUtils.instance.getDio().options.baseUrl = NewApi.baseUrl;
      
      await DioUtils.instance.requestDataFuture<MyOffersModel>(
        Method.post,
        NewApi.doServerGetOfferList,
        NewApi.baseUrl,
        params: body,
        isFormData: false,
        options: Options(contentType: Headers.formUrlEncodedContentType),
        onSuccess: (data) {
          debugPrint('🔍 Offers API - onSuccess called!');
          debugPrint('🔍 Offers API - data.status: ${data.status}');
          debugPrint('🔍 Offers API - data.data is null: ${data.data == null}');
          debugPrint('🔍 Offers API - data.data length: ${data.data?.length ?? 0}');
          debugPrint('🔍 Offers API - data.message: ${data.message}');
          
          AllOffersResponse response;
          if (data.status == 200 && data.data != null) {
            debugPrint('✅ Offers API - Success! Returning ${data.data!.length} items');
            response = right(data.data!);
          } else if (data.status == 200 && data.data == null) {
            debugPrint('⚠️ Offers API - Status 200 but data is null');
            response = left(data.message ?? "لا توجد عروض متاحة");
          } else {
            debugPrint('❌ Offers API - Status is not 200: ${data.status}');
            response = left(data.message ?? "حدث خطأ في تحميل العروض");
          }
          
          if (!completer.isCompleted) {
            completer.complete(response);
          }
        },
        onError: (code, msg) {
          debugPrint('❌ Offers API - onError called! code=$code, msg=$msg');
          if (!completer.isCompleted) {
            completer.complete(left(msg.toString()));
          }
        },
      );
      
      // Wait for completer with timeout
      return await completer.future.timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          debugPrint('⏰ Offers API - Timeout after 30 seconds');
          return left("انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى");
        },
      );
    } catch (e) {
      debugPrint('❌ Exception in fetchAllOffers: $e');
      return left("حدث خطأ في الاتصال: $e");
    }
  }
}
