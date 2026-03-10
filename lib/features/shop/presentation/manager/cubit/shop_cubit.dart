import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:meta/meta.dart';

import '../../../domain/entities/product_category_entity.dart';
import '../../../domain/entities/product_entity.dart';
import '../../../domain/use_cases/shop_use_case.dart';
import '../../../data/models/product_model/product_detail_response.dart';

part 'shop_state.dart';

class ShopCubit extends Cubit<ShopState> {
  List<ProductEntity> _allProducts = [];
  final ShopUseCase shopUseCase;
  bool _categoriesLoaded = false;

  ShopCubit(this.shopUseCase, {bool autoLoadCategories = true}) : super(ShopInitial()) {
    if (autoLoadCategories) {
      loadCategories();
    }
  }

  Future<void> loadCategories() async {
    emit(const ShopLoading());
    
    final result = await shopUseCase.callShopCategories();
    
    result.fold(
      (error) => emit(ShopError(error)),
      (categories) {
        if (categories.isEmpty) {
          emit(const ShopError("لا توجد أقسام متاحة"));
        } else {
          emit(ShopSuccess(categories));
        }
      },
    );
  }

  Future<void> loadProductsByCategory(String categoryId) async {
    emit(const ShopLoading());
    
    debugPrint('🔄 ShopCubit.loadProductsByCategory - Starting load for category: $categoryId');
    debugPrint('🔄 ShopCubit.loadProductsByCategory - Current _allProducts count: ${_allProducts.length}');
    
    // Clear previous products to ensure we only show new data
    _allProducts = [];
    
    final result = await shopUseCase.callProductsByCategory(categoryId);
    
    result.fold(
      (error) {
        debugPrint('❌ ShopCubit.loadProductsByCategory - Error: $error');
        emit(ShopError(error));
      },
      (products) {
        debugPrint('✅ ShopCubit.loadProductsByCategory - Received ${products.length} products from API');
        
        // Clear and set only the products from API
        _allProducts = List.from(products);
        debugPrint('✅ ShopCubit.loadProductsByCategory - _allProducts now contains ${_allProducts.length} items');
        
        for (var i = 0; i < products.length; i++) {
          final product = products[i];
          debugPrint('📦 Product $i: id=${product.id}, name=${product.nameAr}, imageUrl=${product.imageUrl}');
        }
        
        if (products.isEmpty) {
          debugPrint('⚠️ ShopCubit.loadProductsByCategory - Products list is empty');
          // Emit success with empty list instead of error for better UX
          emit(const ShopProductsSuccess([]));
        } else {
          debugPrint('✅ ShopCubit.loadProductsByCategory - Emitting ShopProductsSuccess with ${products.length} items');
          emit(ShopProductsSuccess(List.from(products))); // Create a new list to ensure immutability
        }
      },
    );
  }

  void sortProducts(String sortType) {
    if (_allProducts.isEmpty) return;

    List<ProductEntity> sortedProducts = List.from(_allProducts);

    switch (sortType) {
      case 'price_low':
        sortedProducts.sort((a, b) => (a.price ?? 0).compareTo(b.price ?? 0));
        break;
      case 'price_high':
        sortedProducts.sort((a, b) => (b.price ?? 0).compareTo(a.price ?? 0));
        break;
      case 'name_az':
        sortedProducts.sort((a, b) {
          String nameA = a.nameAr ?? '';
          String nameB = b.nameAr ?? '';
          return nameA.compareTo(nameB);
        });
        break;
      case 'name_za':
        sortedProducts.sort((a, b) {
          String nameA = a.nameAr ?? '';
          String nameB = b.nameAr ?? '';
          return nameB.compareTo(nameA);
        });
        break;
      case 'newest':
        // Assuming newer products have higher IDs
        sortedProducts.sort((a, b) {
          int idA = int.tryParse(a.id ?? '0') ?? 0;
          int idB = int.tryParse(b.id ?? '0') ?? 0;
          return idB.compareTo(idA);
        });
        break;
      case 'default':
      default:
        // Keep original order
        sortedProducts = List.from(_allProducts);
        break;
    }

    emit(ShopProductsSuccess(sortedProducts));
  }

  Future<void> loadRelatedProducts(String categoryId, String excludeProductId) async {
    // Load products from API if not already loaded
    if (_allProducts.isEmpty && categoryId.isNotEmpty) {
      final result = await shopUseCase.callProductsByCategory(categoryId);
      result.fold(
        (error) {
          // If error, emit empty list for related products
          emit(ShopProductsSuccess([]));
        },
        (products) {
          _allProducts = products;
          _filterAndEmitRelatedProducts(categoryId, excludeProductId);
        },
      );
    } else {
      _filterAndEmitRelatedProducts(categoryId, excludeProductId);
    }
  }

  void _filterAndEmitRelatedProducts(String categoryId, String excludeProductId) {
    // Get products from the same category, excluding the current product
    final relatedProducts = _allProducts
        .where((product) => 
            product.categoryId == categoryId && 
            product.id != excludeProductId)
        .toList();
    
    // If not enough products in same category, add other products
    if (relatedProducts.length < 4) {
      final otherProducts = _allProducts
          .where((product) => product.id != excludeProductId)
          .take(4 - relatedProducts.length)
          .toList();
      relatedProducts.addAll(otherProducts);
    }
    
    // Limit to 4 products
    final limitedProducts = relatedProducts.take(4).toList();
    
    emit(ShopProductsSuccess(limitedProducts));
  }

  Future<void> loadProductDetail(String productId) async {
    emit(const ShopLoading());
    
    debugPrint('🔄 ShopCubit.loadProductDetail - Starting load for product: $productId');
    
    final result = await shopUseCase.callProductDetail(productId);
    
    result.fold(
      (error) {
        debugPrint('❌ ShopCubit.loadProductDetail - Error: $error');
        emit(ShopError(error));
      },
      (productDetail) {
        debugPrint('✅ ShopCubit.loadProductDetail - Received product detail');
        debugPrint('✅ ShopCubit.loadProductDetail - Main product: id=${productDetail.product.id}, name=${productDetail.product.nameAr}');
        debugPrint('✅ ShopCubit.loadProductDetail - Related products: ${productDetail.relatedProducts.length}');
        debugPrint('✅ ShopCubit.loadProductDetail - Product images: ${productDetail.productImages.length}');
        
        // Store related products for later use
        _allProducts = productDetail.relatedProducts;
        
        emit(ShopProductDetailSuccess(
          product: productDetail.product,
          category: productDetail.category,
          productImages: productDetail.productImages,
          relatedProducts: productDetail.relatedProducts,
        ));
      },
    );
  }
}

