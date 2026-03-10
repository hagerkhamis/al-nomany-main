import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:gyms/core/utils/functions/setup_service_locator.dart';
import 'package:gyms/core/utils/network/api/network_api.dart';
import 'package:gyms/core/utils/network/network_request.dart';
import 'package:gyms/core/utils/network/network_utils.dart';
import '../../../domain/entities/product_entity.dart';
import '../../models/product_model/product_detail_model.dart';
import '../../models/product_model/product_detail_response.dart';
import '../../repositories/shop_repo.dart';

abstract class ShopProductDetailRemoteDataSource {
  Future<ProductDetailResponseType> fetchProductDetail(String productId);
}

class ShopProductDetailRemoteDataSourceImpl extends ShopProductDetailRemoteDataSource {
  @override
  Future<ProductDetailResponseType> fetchProductDetail(String productId) async {
    ProductDetailResponseType productDetailResponse = left("");
    
    debugPrint('🔍 Fetching Product Detail - Product ID: $productId');
    debugPrint('🔍 URL: ${NewApi.baseUrl}${NewApi.doServerProductDetail}');
    
    await getIt<NetworkRequest>().requestFutureData<ProductDetailModel>(
      Method.post,
      params: {"product_id": productId},
      options: Options(contentType: Headers.formUrlEncodedContentType),
      url: NewApi.doServerProductDetail,
      newBaseUrl: NewApi.baseUrl,
      onSuccess: (data) {
        debugPrint('✅ Product Detail Success - Status: ${data.status}, Has Data: ${data.data != null}');
        debugPrint('✅ Product Detail - data.data type: ${data.data.runtimeType}');
        
        if (data.status == 200 && data.data != null) {
          debugPrint('✅ Product Detail - data.data is not null, checking type...');
          
          // Check if data.data is ProductDetailResponse
          if (data.data is ProductDetailResponse) {
            final productDetailData = data.data as ProductDetailResponse;
            debugPrint('✅ Product Detail - data.data is ProductDetailResponse');
            debugPrint('✅ Product Detail - Main product: id=${productDetailData.product.id}, name=${productDetailData.product.nameAr}');
            debugPrint('✅ Product Detail - Related products count: ${productDetailData.relatedProducts.length}');
            debugPrint('✅ Product Detail - Product images count: ${productDetailData.productImages.length}');
            
            productDetailResponse = right(productDetailData);
          } else {
            debugPrint('❌ Product Detail - data.data is not ProductDetailResponse, type: ${data.data.runtimeType}');
            debugPrint('❌ Product Detail - data.data value: $data.data');
            productDetailResponse = left("خطأ في تحليل البيانات");
          }
        } else if (data.status == 200 && data.data == null) {
          debugPrint('⚠️ Product Detail - Status 200 but data is null');
          productDetailResponse = left("لا توجد بيانات متاحة");
        } else {
          debugPrint('❌ Product Detail - Status is not 200: ${data.status}');
          String errorMsg = data.message ?? "حدث خطأ في تحميل تفاصيل المنتج";
          productDetailResponse = left(errorMsg);
        }
      },
      onError: (code, msg) {
        debugPrint('❌ Product Detail Error - Code: $code, Message: $msg');
        String errorMessage = msg.toString();
        
        if (errorMessage.contains("لا يوجد بيانات") ||
            errorMessage.contains("لا توجد") ||
            errorMessage.contains("No data") ||
            errorMessage.contains("تأكد من البيانات المدخلة") ||
            errorMessage.contains("تأكد من") ||
            (code == 400 && errorMessage.trim().isEmpty)) {
          debugPrint('✅ Product Detail - "No data" is a valid state');
          productDetailResponse = left("لا توجد بيانات متاحة");
          return;
        }
        
        if (errorMessage.isEmpty || errorMessage == "null" || errorMessage == code.toString()) {
          if (code == 1004) {
            errorMessage = "انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى";
          } else if (code == 404) {
            errorMessage = "المنتج غير موجود";
          } else {
            errorMessage = "حدث خطأ في تحميل تفاصيل المنتج. يرجى المحاولة مرة أخرى";
          }
          productDetailResponse = left(errorMessage);
        } else {
          productDetailResponse = left(errorMessage);
        }
      },
    );
    
    debugPrint('📤 Returning productDetailResponse: ${productDetailResponse.isRight() ? "Success" : "Error"}');
    if (productDetailResponse.isRight()) {
      debugPrint('✅ Product Detail - Success!');
    }
    
    return productDetailResponse;
  }
}

