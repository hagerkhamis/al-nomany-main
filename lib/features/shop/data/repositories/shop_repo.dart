import 'package:dartz/dartz.dart';
import '../../data/data_sources/remote_data_source/shop_categories_remote_data_source.dart';
import '../../domain/entities/product_category_entity.dart';
import '../../domain/entities/product_entity.dart';
import '../../data/models/product_model/product_detail_response.dart';
import '../../data/models/order_model/process_order_model.dart';

typedef ShopCategoriesResponse = Either<String, List<ProductCategoryEntity>>;
typedef ShopProductsResponse = Either<String, List<ProductEntity>>;
typedef ProductDetailResponseType = Either<String, ProductDetailResponse>;
typedef CouponValidationResponse = Either<String, Map<String, dynamic>>;
typedef ProcessOrderResponse = Either<String, ProcessOrderModel>;

abstract class ShopRepo {
  Future<ShopCategoriesResponse> fetchShopCategories();
  Future<ShopProductsResponse> fetchProductsByCategory(String categoryId);
  Future<ProductDetailResponseType> fetchProductDetail(String productId);
  Future<CouponValidationResponse> validateCouponCode(String couponCode);
  Future<ProcessOrderResponse> processOrder({
    required String memId,
    required List<Map<String, dynamic>> cartItems,
    required String paymentMethod,
    String? couponCode,
  });
}

