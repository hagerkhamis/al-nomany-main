import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:gyms/features/exercises/data/models/my_messages_model/exercise.dart';
import 'package:gyms/features/exercises/data/models/my_messages_model/exercise_cat_model.dart';
import 'package:gyms/core/utils/functions/setup_service_locator.dart';

import '../../../../../../core/utils/network/api/network_api.dart';
import '../../../../../../core/utils/network/network_request.dart';
import '../../../../../../core/utils/network/network_utils.dart';
import '../../models/my_messages_model/exercise_cat.dart';
import '../../models/my_messages_model/exercise_model.dart';

typedef AllExercisesResponse = Either<String, AllExercisesList>;
typedef AllExercisescatResponse = Either<String, AllExercisesCatList>;

abstract class AllExercisesRemoteDataSource {
  Future<AllExercisescatResponse> fetchAllExercisesCat(String userId);
  Future<AllExercisesResponse> fetchAllExercises(String catId);
}

class AllExercisesRemoteDataSourceImpl extends AllExercisesRemoteDataSource {
  @override
  Future<AllExercisesResponse> fetchAllExercises(String catId) async {
    AllExercisesResponse allExercisesResponse = left("");
    var body = {"page": "1", "per_page": "100", "cat_id": catId};
    
    debugPrint('🔍 Fetching All Exercises - cat_id: $catId');
    debugPrint('🔍 URL: ${NewApi.baseUrl}${NewApi.doServerGetExercisesList}');
    
    await getIt<NetworkRequest>().requestFutureData<ExerciseModel>(
      Method.post,
      params: body,
      options: Options(contentType: Headers.formUrlEncodedContentType),
      url: NewApi.doServerGetExercisesList,
      newBaseUrl: NewApi.baseUrl,
      onSuccess: (data) {
        debugPrint('✅ All Exercises Success - Status: ${data.status}, Has Data: ${data.data != null}');
        debugPrint('✅ All Exercises - data.data length: ${data.data?.length ?? 0}');
        debugPrint('✅ All Exercises - message: ${data.message}');
        
        if (data.status == 200 && data.data != null) {
          final dataList = data.data as List?;
          if (dataList != null && dataList.isNotEmpty) {
            debugPrint('✅ All Exercises - Success! Returning ${dataList.length} items');
            allExercisesResponse = right(dataList.cast());
          } else {
            debugPrint('⚠️ All Exercises - Status 200 but data list is empty');
            // Return empty list instead of error - this is a valid state (no exercises)
            allExercisesResponse = right([]);
          }
        } else if (data.status == 200 && data.data == null) {
          debugPrint('⚠️ All Exercises - Status 200 but data is null');
          // Return empty list instead of error - this is a valid state (no exercises)
          allExercisesResponse = right([]);
        } else {
          debugPrint('❌ All Exercises - Status is not 200: ${data.status}');
          String errorMsg = data.message ?? "حدث خطأ في تحميل التمارين";
          allExercisesResponse = left(errorMsg);
        }
      },
      onError: (code, msg) {
        debugPrint('❌ All Exercises Error - Code: $code, Message: $msg');
        String errorMessage = msg.toString();
        
        // Handle "no data" as a valid state, not an error (check first, before other checks)
        // Also handle validation errors that might indicate no data
        if (errorMessage.contains("لا يوجد بيانات") || 
            errorMessage.contains("لا توجد") ||
            errorMessage.contains("No data") ||
            errorMessage.contains("لا يوجد تمارين") ||
            errorMessage.contains("تأكد من البيانات المدخلة") ||
            errorMessage.contains("تأكد من") ||
            (code == 400 && errorMessage.trim().isEmpty)) {
          debugPrint('✅ All Exercises - "No data" or validation error is a valid state, returning empty list');
          allExercisesResponse = right([]);
          return;
        }
        
        if (errorMessage.isEmpty || errorMessage == "null" || errorMessage == code.toString()) {
          // For other errors, provide better error messages
          if (code == 1004) {
            errorMessage = "انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى";
          } else if (code == 404) {
            errorMessage = "لا توجد تمارين متاحة";
          } else {
            errorMessage = "حدث خطأ في تحميل التمارين. يرجى المحاولة مرة أخرى";
          }
          allExercisesResponse = left(errorMessage);
        } else {
          allExercisesResponse = left(errorMessage);
        }
      },
    );
    
    debugPrint('📤 Returning allExercisesResponse: ${allExercisesResponse.isRight() ? "Success" : "Error"}');
    if (allExercisesResponse.isRight()) {
      debugPrint('✅ All Exercises - Success! Data count: ${allExercisesResponse.fold((l) => 0, (r) => r?.length ?? 0)}');
    }
    
    return allExercisesResponse;
  }

  @override
  Future<AllExercisescatResponse> fetchAllExercisesCat(String userId) async {
    AllExercisescatResponse allExercisesCatResponse = left("");
    var body = {"page": "1", "per_page": "100"};
    await getIt<NetworkRequest>().requestFutureData<ExerciseCatModel>(
      Method.post,
      params: body,
      options: Options(contentType: Headers.formUrlEncodedContentType),
      url: NewApi.doServerExercisesCat,
      newBaseUrl: NewApi.baseUrl,
      onSuccess: (data) {
        if (data.status == 200 && data.data != null) {
          allExercisesCatResponse = right(data.data!);
        } else if (data.status == 200 && data.data == null) {
          allExercisesCatResponse = left(data.message!);
        } else {
          allExercisesCatResponse = left(data.message!);
        }
      },
      onError: (code, msg) {
        allExercisesCatResponse = left(code.toString());
      },
    );
    return allExercisesCatResponse;
  }
}
