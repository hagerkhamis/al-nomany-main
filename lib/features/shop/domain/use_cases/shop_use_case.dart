import 'package:dartz/dartz.dart';
import '../../data/repositories/shop_repo.dart';
import '../../data/models/product_model/product_detail_response.dart';
import '../../data/models/order_model/process_order_model.dart';
import '../entities/product_category_entity.dart';
import '../entities/product_entity.dart';

typedef ShopCategoriesResponse = Either<String, List<ProductCategoryEntity>>;
typedef ShopProductsResponse = Either<String, List<ProductEntity>>;
typedef ProductDetailResponseType = Either<String, ProductDetailResponse>;
typedef CouponValidationResponse = Either<String, Map<String, dynamic>>;
typedef ProcessOrderResponse = Either<String, ProcessOrderModel>;

abstract class UseCase<type, Param> {
  Future<ShopCategoriesResponse> callShopCategories();
  Future<ShopProductsResponse> callProductsByCategory(String categoryId);
  Future<ProductDetailResponseType> callProductDetail(String productId);
  Future<CouponValidationResponse> callValidateCouponCode(String couponCode);
  Future<ProcessOrderResponse> callProcessOrder({
    required String memId,
    required List<Map<String, dynamic>> cartItems,
    required String paymentMethod,
    String? couponCode,
  });
}

class ShopUseCase extends UseCase<ProductCategoryEntity, void> {
  final ShopRepo shopRepository;
  ShopUseCase(this.shopRepository);

  @override
  Future<ShopCategoriesResponse> callShopCategories() async {
    return await shopRepository.fetchShopCategories();
  }

  @override
  Future<ShopProductsResponse> callProductsByCategory(String categoryId) async {
    return await shopRepository.fetchProductsByCategory(categoryId);
  }

  @override
  Future<ProductDetailResponseType> callProductDetail(String productId) async {
    return await shopRepository.fetchProductDetail(productId);
  }

  @override
  Future<CouponValidationResponse> callValidateCouponCode(String couponCode) async {
    return await shopRepository.validateCouponCode(couponCode);
  }

  @override
  Future<ProcessOrderResponse> callProcessOrder({
    required String memId,
    required List<Map<String, dynamic>> cartItems,
    required String paymentMethod,
    String? couponCode,
  }) async {
    return await shopRepository.processOrder(
      memId: memId,
      cartItems: cartItems,
      paymentMethod: paymentMethod,
      couponCode: couponCode,
    );
  }
}

