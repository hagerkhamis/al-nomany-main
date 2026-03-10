import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:gyms/core/utils/functions/setup_service_locator.dart';
import 'package:gyms/core/utils/network/api/network_api.dart';
import 'package:gyms/core/utils/network/network_request.dart';
import 'package:gyms/core/utils/network/network_utils.dart';
import '../../models/coupon_model/coupon_validation_model.dart';
import '../../repositories/shop_repo.dart';

abstract class ShopCouponRemoteDataSource {
  Future<CouponValidationResponse> validateCouponCode(String couponCode);
}

class ShopCouponRemoteDataSourceImpl extends ShopCouponRemoteDataSource {
  @override
  Future<CouponValidationResponse> validateCouponCode(String couponCode) async {
    CouponValidationResponse couponResponse = left("");
    
    debugPrint('🔍 Validating Coupon Code - Code: $couponCode');
    debugPrint('🔍 URL: ${NewApi.baseUrl}${NewApi.validateCouponCode}');
    
    final formData = FormData.fromMap({"coupon_code": couponCode});
    
    await getIt<NetworkRequest>().requestFutureData<CouponValidationModel>(
      Method.post,
      formData: formData,
      isFormData: true,
      url: NewApi.validateCouponCode,
      newBaseUrl: NewApi.baseUrl,
      onSuccess: (data) {
        debugPrint('✅ Coupon Validation Success - Status: ${data.status}');
        debugPrint('✅ Coupon Validation - Message: ${data.message}');
        debugPrint('✅ Coupon Validation - Data: ${data.data}');
        debugPrint('✅ Coupon Validation - Data Type: ${data.data?.runtimeType}');
        
        // Try to get data from the model
        Map<String, dynamic>? couponData = data.data;
        
        // If data is null, try to extract from the raw response
        if (couponData == null) {
          debugPrint('⚠️ Data is null, checking if we can extract from response');
          // The data might be nested, try to access it differently
          // Check if data has any properties that might contain the coupon info
          debugPrint('⚠️ Full data object: $data');
        }
        
        if (data.status == 200 && couponData != null) {
          debugPrint('✅ Using coupon data: $couponData');
          couponResponse = right(couponData);
        } else if (data.status == 200) {
          // Even if data.data is null, check if the message indicates success
          // and try to parse the response differently
          debugPrint('⚠️ Status is 200 but data.data is null');
          debugPrint('⚠️ Message: ${data.message}');
          
          // If message contains success, try to create a basic coupon data structure
          if (data.message != null && data.message!.contains('نجاح')) {
            // This is a workaround - we'll need to get the actual data from somewhere
            // For now, return an error so user knows something is wrong
            couponResponse = left("تم تطبيق الكوبون لكن البيانات غير متاحة. يرجى المحاولة مرة أخرى");
          } else {
            String errorMsg = data.message ?? "كود الخصم غير صالح أو غير موجود";
            couponResponse = left(errorMsg);
          }
        } else {
          String errorMsg = data.message ?? "كود الخصم غير صالح أو غير موجود";
          couponResponse = left(errorMsg);
        }
      },
      onError: (code, msg) {
        debugPrint('❌ Coupon Validation Error - Code: $code, Message: $msg');
        String errorMessage = msg.toString();
        
        if (errorMessage.isEmpty || errorMessage == "null" || errorMessage == code.toString()) {
          if (code == 400) {
            errorMessage = "كود الخصم غير صالح أو غير موجود";
          } else {
            errorMessage = "حدث خطأ في التحقق من كود الخصم. يرجى المحاولة مرة أخرى";
          }
          couponResponse = left(errorMessage);
        } else {
          couponResponse = left(errorMessage);
        }
      },
    );
    
    debugPrint('📤 Returning couponResponse: ${couponResponse.isRight() ? "Success" : "Error"}');
    
    return couponResponse;
  }
}

