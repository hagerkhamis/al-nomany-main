import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../../../core/utils/network/api/network_api.dart';
import '../../../../../../core/utils/network/network_utils.dart' show DioUtils, Method;
import '../../../../../../core/utils/network/exception/error_status.dart';
import '../../models/news.dart';
import '../../models/my_news_model.dart';

typedef AllNewsResponse = Either<String, AllNewsList>;

abstract class AllNewsRemoteDataSource {
  Future<AllNewsResponse> fetchAllNews(String userId);
}

class AllNewsRemoteDataSourceImpl extends AllNewsRemoteDataSource {
  @override
  Future<AllNewsResponse> fetchAllNews(String userId) async {
    var body = {"page": "1", "per_page": "100", "mem_id": userId};
    debugPrint('🚀 Starting fetchAllNews for userId: $userId');
    
    try {
      debugPrint('📡 Calling requestDataFuture for News...');
      
      final completer = Completer<AllNewsResponse>();
      
      // Set baseUrl before making request
      DioUtils.instance.getDio().options.baseUrl = NewApi.baseUrl;
      
      await DioUtils.instance.requestDataFuture<MyNewsModel>(
        Method.post,
        NewApi.doServerGetNewsList,
        NewApi.baseUrl,
        params: body,
        isFormData: false,
        options: Options(contentType: Headers.formUrlEncodedContentType),
        onSuccess: (data) {
          debugPrint('🔍 News API - onSuccess called!');
          debugPrint('🔍 News API - data.status: ${data.status}');
          debugPrint('🔍 News API - data.data is null: ${data.data == null}');
          debugPrint('🔍 News API - data.data length: ${data.data?.length ?? 0}');
          debugPrint('🔍 News API - data.message: ${data.message}');
          
          AllNewsResponse response;
          if (data.status == 200 && data.data != null) {
            debugPrint('✅ News API - Success! Returning ${data.data!.length} items');
            response = right(data.data!);
          } else if (data.status == 200 && data.data == null) {
            debugPrint('⚠️ News API - Status 200 but data is null');
            response = left(data.message ?? "لا توجد أخبار متاحة");
          } else {
            debugPrint('❌ News API - Status is not 200: ${data.status}');
            response = left(data.message ?? "حدث خطأ في تحميل الأخبار");
          }
          
          if (!completer.isCompleted) {
            completer.complete(response);
          }
        },
        onError: (code, msg) {
          debugPrint('❌ News API - onError called! code=$code, msg=$msg');
          if (!completer.isCompleted) {
            completer.complete(left(msg.toString()));
          }
        },
      );
      
      // Wait for completer with timeout
      return await completer.future.timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          debugPrint('⏰ News API - Timeout after 30 seconds');
          return left("انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى");
        },
      );
    } catch (e) {
      debugPrint('❌ Exception in fetchAllNews: $e');
      return left("حدث خطأ في الاتصال: $e");
    }
  }
}
