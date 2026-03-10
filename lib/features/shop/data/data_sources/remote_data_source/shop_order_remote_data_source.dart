import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:gyms/core/utils/constants.dart';
import 'package:gyms/core/utils/functions/setup_service_locator.dart';
import 'package:gyms/core/utils/network/api/network_api.dart';
import 'package:gyms/core/utils/network/network_request.dart';
import 'package:gyms/core/utils/network/network_utils.dart';
import 'package:gyms/features/auth/login/domain/entities/employee_entity.dart';
import '../../models/order_model/process_order_model.dart';
import '../../repositories/shop_repo.dart';

abstract class ShopOrderRemoteDataSource {
  Future<ProcessOrderResponse> processOrder({
    required String memId,
    required List<Map<String, dynamic>> cartItems,
    required String paymentMethod,
    String? couponCode,
  });
}

class ShopOrderRemoteDataSourceImpl extends ShopOrderRemoteDataSource {
  @override
  Future<ProcessOrderResponse> processOrder({
    required String memId,
    required List<Map<String, dynamic>> cartItems,
    required String paymentMethod,
    String? couponCode,
  }) async {
    ProcessOrderResponse orderResponse = left("");
    
    debugPrint('🔍 Processing Order');
    debugPrint('🔍 mem_id: $memId');
    debugPrint('🔍 cart_items: $cartItems');
    debugPrint('🔍 payment_method: $paymentMethod');
    debugPrint('🔍 coupon_code: $couponCode');
    debugPrint('🔍 URL: ${NewApi.baseUrl}${NewApi.processOrder}');
    
    // Convert cart items to JSON string format: [{"product_id":1,"qty":2},{"product_id":2,"qty":1}]
    final cartItemsJson = cartItems.map((item) => {
      'product_id': int.tryParse(item['product_id'].toString()) ?? item['product_id'],
      'qty': int.tryParse(item['qty'].toString()) ?? item['qty'],
    }).toList();
    
    // Convert to JSON string using jsonEncode
    final cartItemsJsonString = jsonEncode(cartItemsJson);
    
    final body = {
      'mem_id': memId,
      'cart_items': cartItemsJsonString,
      'payment_method': paymentMethod,
    };
    
    // Add coupon code if provided
    if (couponCode != null && couponCode.isNotEmpty) {
      body['coupon_code'] = couponCode;
    }
    
    final formData = FormData.fromMap(body);
    
    await getIt<NetworkRequest>().requestFutureData<ProcessOrderModel>(
      Method.post,
      formData: formData,
      isFormData: true,
      url: NewApi.processOrder,
      newBaseUrl: NewApi.baseUrl,
      onSuccess: (data) {
        debugPrint('✅ Order Process Success - Status: ${data.status}');
        debugPrint('✅ Order Process - Message: ${data.message}');
        debugPrint('✅ Order Process - Order ID: ${data.orderId}');
        
        if (data.status == 200) {
          orderResponse = right(data);
        } else {
          String errorMsg = data.message ?? "حدث خطأ في معالجة الطلب";
          orderResponse = left(errorMsg);
        }
      },
      onError: (code, msg) {
        debugPrint('❌ Order Process Error - Code: $code, Message: $msg');
        String errorMessage = msg.toString();
        
        if (errorMessage.isEmpty || errorMessage == "null" || errorMessage == code.toString()) {
          errorMessage = "حدث خطأ في معالجة الطلب. يرجى المحاولة مرة أخرى";
          orderResponse = left(errorMessage);
        } else {
          orderResponse = left(errorMessage);
        }
      },
    );
    
    debugPrint('📤 Returning orderResponse: ${orderResponse.isRight() ? "Success" : "Error"}');
    
    return orderResponse;
  }
}

