import '../../data/data_sources/remote_data_source/shop_categories_remote_data_source.dart';
import '../../data/data_sources/remote_data_source/shop_products_remote_data_source.dart';
import '../../data/data_sources/remote_data_source/shop_product_detail_remote_data_source.dart';
import '../../data/data_sources/remote_data_source/shop_coupon_remote_data_source.dart';
import '../../data/data_sources/remote_data_source/shop_order_remote_data_source.dart';
import '../../domain/entities/product_category_entity.dart';
import 'shop_repo.dart';

class ShopRepositoryImpl extends ShopRepo {
  final ShopCategoriesRemoteDataSource shopCategoriesRemoteDataSource;
  final ShopProductsRemoteDataSource shopProductsRemoteDataSource;
  final ShopProductDetailRemoteDataSource shopProductDetailRemoteDataSource;
  final ShopCouponRemoteDataSource shopCouponRemoteDataSource;
  final ShopOrderRemoteDataSource shopOrderRemoteDataSource;

  ShopRepositoryImpl(
    this.shopCategoriesRemoteDataSource,
    this.shopProductsRemoteDataSource,
    this.shopProductDetailRemoteDataSource,
    this.shopCouponRemoteDataSource,
    this.shopOrderRemoteDataSource,
  );

  @override
  Future<ShopCategoriesResponse> fetchShopCategories() async {
    var categoriesData = await shopCategoriesRemoteDataSource.fetchShopCategories();
    return categoriesData;
  }

  @override
  Future<ShopProductsResponse> fetchProductsByCategory(String categoryId) async {
    var productsData = await shopProductsRemoteDataSource.fetchProductsByCategory(categoryId);
    return productsData;
  }

  @override
  Future<ProductDetailResponseType> fetchProductDetail(String productId) async {
    var productDetailData = await shopProductDetailRemoteDataSource.fetchProductDetail(productId);
    return productDetailData;
  }

  @override
  Future<CouponValidationResponse> validateCouponCode(String couponCode) async {
    var couponData = await shopCouponRemoteDataSource.validateCouponCode(couponCode);
    return couponData;
  }

  @override
  Future<ProcessOrderResponse> processOrder({
    required String memId,
    required List<Map<String, dynamic>> cartItems,
    required String paymentMethod,
    String? couponCode,
  }) async {
    var orderData = await shopOrderRemoteDataSource.processOrder(
      memId: memId,
      cartItems: cartItems,
      paymentMethod: paymentMethod,
      couponCode: couponCode,
    );
    return orderData;
  }
}

