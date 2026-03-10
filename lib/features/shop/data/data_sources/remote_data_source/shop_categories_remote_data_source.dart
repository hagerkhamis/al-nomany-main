import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:gyms/core/utils/functions/setup_service_locator.dart';
import 'package:gyms/core/utils/network/api/network_api.dart';
import 'package:gyms/core/utils/network/network_request.dart';
import 'package:gyms/core/utils/network/network_utils.dart';
import '../../../domain/entities/product_category_entity.dart';
import '../../models/product_category_model/product_category.dart';
import '../../models/product_category_model/product_category_model.dart';
import '../../repositories/shop_repo.dart';

abstract class ShopCategoriesRemoteDataSource {
  Future<ShopCategoriesResponse> fetchShopCategories();
}

class ShopCategoriesRemoteDataSourceImpl extends ShopCategoriesRemoteDataSource {
  @override
  Future<ShopCategoriesResponse> fetchShopCategories() async {
    ShopCategoriesResponse categoriesResponse = left("");
    
    // Convert ProductCategory to ProductCategoryEntity
    List<ProductCategoryEntity> convertToEntities(List<ProductCategory> categories) {
      return categories.map((cat) => ProductCategoryEntity(
        id: cat.id,
        name: cat.name,
        nameAr: cat.nameAr,
        imageUrl: cat.imageUrl,
        iconName: cat.iconName,
        description: cat.description,
      )).toList();
    }

    debugPrint('🔍 Fetching Shop Categories');
    debugPrint('🔍 URL: ${NewApi.baseUrl}${NewApi.doServerShopCategories}');

    await getIt<NetworkRequest>().requestFutureData<ProductCategoryModel>(
      Method.post,
      options: Options(contentType: Headers.formUrlEncodedContentType),
      url: NewApi.doServerShopCategories,
      newBaseUrl: NewApi.baseUrl,
      onSuccess: (data) {
        debugPrint('✅ Shop Categories Success - Status: ${data.status}, Has Data: ${data.data != null}');
        debugPrint('✅ Shop Categories - data.data length: ${data.data?.length ?? 0}');
        debugPrint('✅ Shop Categories - message: ${data.message}');

        if (data.status == 200 && data.data != null) {
          final dataList = data.data as List<ProductCategory>?;
          if (dataList != null && dataList.isNotEmpty) {
            debugPrint('✅ Shop Categories - Success! Returning ${dataList.length} items');
            final entities = convertToEntities(dataList);
            categoriesResponse = right(entities);
          } else {
            debugPrint('⚠️ Shop Categories - Status 200 but data list is empty');
            categoriesResponse = right([]);
          }
        } else if (data.status == 200 && data.data == null) {
          debugPrint('⚠️ Shop Categories - Status 200 but data is null');
          categoriesResponse = right([]);
        } else {
          debugPrint('❌ Shop Categories - Status is not 200: ${data.status}');
          String errorMsg = data.message ?? "حدث خطأ في تحميل الأقسام";
          categoriesResponse = left(errorMsg);
        }
      },
      onError: (code, msg) {
        debugPrint('❌ Shop Categories Error - Code: $code, Message: $msg');
        String errorMessage = msg.toString();

        if (errorMessage.contains("لا يوجد بيانات") ||
            errorMessage.contains("لا توجد") ||
            errorMessage.contains("No data") ||
            errorMessage.contains("تأكد من البيانات المدخلة") ||
            errorMessage.contains("تأكد من") ||
            (code == 400 && errorMessage.trim().isEmpty)) {
          debugPrint('✅ Shop Categories - "No data" is a valid state, returning empty list');
          categoriesResponse = right([]);
          return;
        }

        if (errorMessage.isEmpty || errorMessage == "null" || errorMessage == code.toString()) {
          if (code == 1004) {
            errorMessage = "انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى";
          } else if (code == 404) {
            errorMessage = "لا توجد أقسام متاحة";
          } else {
            errorMessage = "حدث خطأ في تحميل الأقسام. يرجى المحاولة مرة أخرى";
          }
          categoriesResponse = left(errorMessage);
        } else {
          categoriesResponse = left(errorMessage);
        }
      },
    );

    debugPrint('📤 Returning categoriesResponse: ${categoriesResponse.isRight() ? "Success" : "Error"}');
    if (categoriesResponse.isRight()) {
      debugPrint('✅ Shop Categories - Success! Data count: ${categoriesResponse.fold((l) => 0, (r) => r.length)}');
    }

    return categoriesResponse;
  }
}

