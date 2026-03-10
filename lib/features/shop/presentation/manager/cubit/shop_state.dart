part of 'shop_cubit.dart';

@immutable
abstract class ShopState {
  const ShopState();
}

class ShopInitial extends ShopState {}

class ShopLoading extends ShopState {
  const ShopLoading();
}

class ShopSuccess extends ShopState {
  final List<ProductCategoryEntity> categories;

  const ShopSuccess(this.categories);
}

class ShopProductsSuccess extends ShopState {
  final List<ProductEntity> products;

  const ShopProductsSuccess(this.products);
}

class ShopProductDetailSuccess extends ShopState {
  final ProductEntity product;
  final ProductCategoryEntity? category;
  final List<String> productImages;
  final List<ProductEntity> relatedProducts;

  const ShopProductDetailSuccess({
    required this.product,
    this.category,
    required this.productImages,
    required this.relatedProducts,
  });
}

class ShopError extends ShopState {
  final String message;

  const ShopError(this.message);
}

