import 'package:flutter/foundation.dart';
import '../../../domain/entities/product_category_entity.dart';
import '../../../domain/entities/product_entity.dart';
import 'product.dart';
import '../product_category_model/product_category.dart';

class ProductDetailResponse {
  final ProductEntity product;
  final ProductCategoryEntity? category;
  final List<String> productImages;
  final List<ProductEntity> relatedProducts;

  const ProductDetailResponse({
    required this.product,
    this.category,
    required this.productImages,
    required this.relatedProducts,
  });

  factory ProductDetailResponse.fromJson(Map<String, dynamic> json) {
    debugPrint('📦 ProductDetailResponse.fromJson - JSON keys: ${json.keys}');
    
    // Parse main product
    Product? mainProduct;
    if (json.containsKey("product") && json["product"] is Map<String, dynamic>) {
      try {
        mainProduct = Product.fromJson(json["product"] as Map<String, dynamic>);
        debugPrint('✅ Parsed main product: id=${mainProduct.id}, name=${mainProduct.nameAr}, imageUrl=${mainProduct.imageUrl}');
      } catch (error) {
        debugPrint('❌ Error parsing main product: ${json["product"]}, error: $error');
      }
    }
    
    if (mainProduct == null) {
      throw Exception('Main product is required but not found in API response');
    }
    
    // Parse category
    ProductCategoryEntity? category;
    if (json.containsKey("category") && json["category"] is Map<String, dynamic>) {
      try {
        category = ProductCategory.fromJson(json["category"] as Map<String, dynamic>);
        debugPrint('✅ Parsed category: id=${category.id}, name=${category.nameAr}');
      } catch (error) {
        debugPrint('❌ Error parsing category: ${json["category"]}, error: $error');
      }
    }
    
    // Parse product_images
    List<String> productImages = [];
    if (json.containsKey("product_images")) {
      debugPrint('📦 ProductDetailResponse.fromJson - product_images key exists');
      debugPrint('📦 ProductDetailResponse.fromJson - product_images type: ${json["product_images"].runtimeType}');
      debugPrint('📦 ProductDetailResponse.fromJson - product_images raw value: ${json["product_images"]}');
      
      if (json["product_images"] is List) {
        final imagesList = json["product_images"] as List<dynamic>;
        debugPrint('📦 ProductDetailResponse.fromJson - Found product_images with ${imagesList.length} items');
        
        if (imagesList.isEmpty) {
          debugPrint('⚠️⚠️⚠️ WARNING: product_images list is EMPTY! API returned no images for this product.');
          debugPrint('⚠️⚠️⚠️ This means the backend is not returning images for product_id=${mainProduct?.id}');
          debugPrint('⚠️⚠️⚠️ Please check with backend engineer - API should return images array with image URLs');
        }
        
        for (int i = 0; i < imagesList.length; i++) {
          final item = imagesList[i];
          debugPrint('📦 Processing image item $i: ${item.runtimeType}');
          
          if (item is String && item.isNotEmpty) {
            productImages.add(item);
            debugPrint('✅ Added image $i (String): $item');
          } else if (item is Map<String, dynamic>) {
            debugPrint('📦 Image item $i keys: ${item.keys.toList()}');
            debugPrint('📦 Image item $i full data: $item');
            
            String? imageUrl;
            bool imageAdded = false;
            
            // Try "image" field first (full URL)
            if (item.containsKey("image")) {
              final imageValue = item["image"];
              if (imageValue != null) {
                imageUrl = _fixUrl(imageValue.toString().trim());
                if (imageUrl != null) {
                  productImages.add(imageUrl);
                  imageAdded = true;
                  debugPrint('✅ Added image $i (from "image" field): $imageUrl');
                }
              }
            }
            
            // Try "image_path" field as fallback (only if "image" was not added)
            if (!imageAdded && item.containsKey("image_path")) {
              final imagePathValue = item["image_path"];
              if (imagePathValue != null) {
                imageUrl = _fixUrl(imagePathValue.toString().trim());
                if (imageUrl != null) {
                  productImages.add(imageUrl);
                  imageAdded = true;
                  debugPrint('✅ Added image $i (from "image_path" field): $imageUrl');
                }
              }
            }
            
            if (!imageAdded) {
              debugPrint('❌ Image item $i - No valid image URL found! Skipping this image.');
            }
          } else {
            debugPrint('⚠️ Image item $i - Unknown type: ${item.runtimeType}');
          }
        }
        debugPrint('📦 Total productImages parsed: ${productImages.length}');
        for (int i = 0; i < productImages.length; i++) {
          debugPrint('📦 Final image $i: ${productImages[i]}');
        }
      } else {
        debugPrint('⚠️ product_images is not a List, type: ${json["product_images"].runtimeType}');
        debugPrint('⚠️ product_images value: ${json["product_images"]}');
      }
    } else {
      debugPrint('⚠️ product_images key not found in JSON');
      debugPrint('📦 Available keys: ${json.keys.toList()}');
    }
    
    // Parse related_products
    List<Product> relatedProducts = [];
    if (json.containsKey("related_products") && json["related_products"] is List) {
      final relatedProductsList = json["related_products"] as List<dynamic>;
      debugPrint('📦 ProductDetailResponse.fromJson - Found related_products with ${relatedProductsList.length} items');
      
      for (var item in relatedProductsList) {
        try {
          if (item is Map<String, dynamic>) {
            final product = Product.fromJson(item);
            debugPrint('✅ Parsed related product: id=${product.id}, name=${product.nameAr}, imageUrl=${product.imageUrl}');
            relatedProducts.add(product);
          }
        } catch (error) {
          debugPrint('❌ Error parsing related product: $item, error: $error');
        }
      }
    }
    
    debugPrint('✅ ProductDetailResponse.fromJson - Main product: ${mainProduct.id}, Related products: ${relatedProducts.length}, Images: ${productImages.length}');
    
    return ProductDetailResponse(
      product: mainProduct,
      category: category,
      productImages: productImages,
      relatedProducts: relatedProducts,
    );
  }

  Map<String, dynamic> toJson() => {
        "product": (product as Product).toJson(),
        "category": category != null
            ? (category as ProductCategory).toJson()
            : null,
        "product_images": productImages,
        "related_products": relatedProducts.map((e) => (e as Product).toJson()).toList(),
      };

  static String? _fixUrl(String? url) {
    if (url == null || url.isEmpty || url == "null" || url == "NULL") return null;
    if (url.startsWith('http')) return url;
    
    // Remove leading slash if present
    final cleanUrl = url.startsWith('/') ? url.substring(1) : url;
    return 'https://noamanycenter.com/$cleanUrl';
  }
}

