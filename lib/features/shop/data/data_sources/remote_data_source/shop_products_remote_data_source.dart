import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:gyms/core/utils/functions/setup_service_locator.dart';
import 'package:gyms/core/utils/network/api/network_api.dart';
import 'package:gyms/core/utils/network/network_request.dart';
import 'package:gyms/core/utils/network/network_utils.dart';
import '../../../domain/entities/product_entity.dart';
import '../../models/product_model/products_model.dart';
import '../../models/product_model/products_response.dart';
import '../../repositories/shop_repo.dart';

abstract class ShopProductsRemoteDataSource {
  Future<ShopProductsResponse> fetchProductsByCategory(String categoryId);
}

class ShopProductsRemoteDataSourceImpl extends ShopProductsRemoteDataSource {
  @override
  Future<ShopProductsResponse> fetchProductsByCategory(String categoryId) async {
    ShopProductsResponse productsResponse = left("");

    debugPrint('🔍 Fetching Shop Products - Category ID: $categoryId');
    debugPrint('🔍 URL: ${NewApi.baseUrl}${NewApi.doServerShopProducts}');

    await getIt<NetworkRequest>().requestFutureData<ProductsModel>(
      Method.post,
      params: {"category_id": categoryId},
      options: Options(contentType: Headers.formUrlEncodedContentType),
      url: NewApi.doServerShopProducts,
      newBaseUrl: NewApi.baseUrl,
      onSuccess: (data) {
        debugPrint('✅ Shop Products Success - Status: ${data.status}, Has Data: ${data.data != null}');
        debugPrint('✅ Shop Products - data.data type: ${data.data.runtimeType}');
        
        if (data.status == 200 && data.data != null) {
          debugPrint('✅ Shop Products - data.data is not null, checking type...');
          
          // Check if data.data is ProductsResponse
          if (data.data is ProductsResponse) {
            final productsResponseData = data.data as ProductsResponse;
            debugPrint('✅ Shop Products - data.data is ProductsResponse');
            debugPrint('✅ Shop Products - products count: ${productsResponseData.products.length}');
            
            // Debug: Print each product's image URL
            for (var i = 0; i < productsResponseData.products.length; i++) {
              final product = productsResponseData.products[i];
              debugPrint('📦 Product $i: id=${product.id}, name=${product.nameAr}, imageUrl=${product.imageUrl}');
            }
            
            if (productsResponseData.products.isNotEmpty) {
              debugPrint('✅ Shop Products - Success! Returning ${productsResponseData.products.length} items');
              productsResponse = right(productsResponseData.products);
            } else {
              debugPrint('⚠️ Shop Products - Status 200 but products list is empty');
              productsResponse = right([]);
            }
          } else {
            debugPrint('❌ Shop Products - data.data is not ProductsResponse, type: ${data.data.runtimeType}');
            debugPrint('❌ Shop Products - data.data value: $data.data');
            productsResponse = left("خطأ في تحليل البيانات");
          }
        } else if (data.status == 200 && data.data == null) {
          debugPrint('⚠️ Shop Products - Status 200 but data is null');
          productsResponse = right([]);
        } else {
          debugPrint('❌ Shop Products - Status is not 200: ${data.status}');
          String errorMsg = data.message ?? "حدث خطأ في تحميل المنتجات";
          productsResponse = left(errorMsg);
        }
      },
      onError: (code, msg) {
        debugPrint('❌ Shop Products Error - Code: $code, Message: $msg');
        String errorMessage = msg.toString();

        if (errorMessage.contains("لا يوجد بيانات") ||
            errorMessage.contains("لا توجد") ||
            errorMessage.contains("لم يتم العثور") ||
            errorMessage.contains("No data") ||
            errorMessage.contains("تأكد من البيانات المدخلة") ||
            errorMessage.contains("تأكد من") ||
            (code == 400 && errorMessage.trim().isEmpty)) {
          debugPrint('✅ Shop Products - "No data" is a valid state, returning empty list');
          productsResponse = right([]);
          return;
        }

        if (errorMessage.isEmpty || errorMessage == "null" || errorMessage == code.toString()) {
          if (code == 1004) {
            errorMessage = "انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى";
          } else if (code == 404) {
            errorMessage = "لا توجد منتجات متاحة";
          } else {
            errorMessage = "حدث خطأ في تحميل المنتجات. يرجى المحاولة مرة أخرى";
          }
          productsResponse = left(errorMessage);
        } else {
          productsResponse = left(errorMessage);
        }
      },
    );

    debugPrint('📤 Returning productsResponse: ${productsResponse.isRight() ? "Success" : "Error"}');
    if (productsResponse.isRight()) {
      debugPrint('✅ Shop Products - Success! Data count: ${productsResponse.fold((l) => 0, (r) => r.length)}');
    }

    return productsResponse;
  }
}

