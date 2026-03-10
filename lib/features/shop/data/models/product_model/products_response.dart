import 'package:flutter/foundation.dart';
import '../../../domain/entities/product_category_entity.dart';
import '../../../domain/entities/product_entity.dart';
import 'product.dart';
import '../product_category_model/product_category.dart';

class ProductsResponse {
  final ProductCategoryEntity? category;
  final List<ProductEntity> products;

  const ProductsResponse({
    this.category,
    required this.products,
  });

  factory ProductsResponse.fromJson(Map<String, dynamic> json) {
    debugPrint('📦 ProductsResponse.fromJson - JSON keys: ${json.keys}');
    
    final List<Product> products = [];
    
    // Handle related_products إذا كان موجوداً
    if (json.containsKey("related_products") && json["related_products"] is List) {
      final relatedProductsList = json["related_products"] as List<dynamic>;
      debugPrint('📦 ProductsResponse.fromJson - Found related_products with ${relatedProductsList.length} items');
      
      for (var item in relatedProductsList) {
        try {
          if (item is Map<String, dynamic>) {
            final product = Product.fromJson(item);
            debugPrint('✅ Parsed related product: id=${product.id}, name=${product.nameAr}, imageUrl=${product.imageUrl}');
            // إضافة المنتج فقط إذا كان له صورة صحيحة
            if (product.imageUrl != null && product.imageUrl!.isNotEmpty) {
              products.add(product);
            } else {
              debugPrint('⚠️ Skipping product ${product.id} - no image URL');
            }
          }
        } catch (error) {
          debugPrint('❌ Error parsing related product: $item, error: $error');
        }
      }
    }
    
    // Handle products (plural) - هذا هو الـ API الحقيقي
    if (json.containsKey("products") && json["products"] is List) {
      final productsList = json["products"] as List<dynamic>;
      debugPrint('📦 ProductsResponse.fromJson - Found products (plural) with ${productsList.length} items');
      
      // إذا كان هناك related_products، لا نضيف products
      if (products.isEmpty) {
        const int maxProducts = 10; // فقط الـ 10 منتجات الأولى من API
        
        for (int i = 0; i < productsList.length && products.length < maxProducts; i++) {
          final item = productsList[i];
          try {
            if (item is Map<String, dynamic>) {
              // Debug: طباعة البيانات الخام قبل parsing
              debugPrint('🔍 Raw product ${i + 1} data: id=${item["id"]}, image=${item["image"]}, image type=${item["image"].runtimeType}');
              
              final product = Product.fromJson(item);
              debugPrint('✅ Parsed product ${i + 1}: id=${product.id}, name=${product.nameAr}, imageUrl=${product.imageUrl}');
              
              // التحقق من الصورة بعد parsing
              if (product.imageUrl == null || product.imageUrl!.isEmpty) {
                debugPrint('⚠️ WARNING: Product ${product.id} has no image URL after parsing!');
                debugPrint('⚠️ Original image value from API: ${item["image"]}');
              }
              
              // إضافة المنتج (حتى لو لم يكن له صورة)
              products.add(product);
            }
          } catch (error) {
            debugPrint('❌ Error parsing product: $item, error: $error');
          }
        }
        
        debugPrint('📦 ProductsResponse.fromJson - Added ${products.length} products (max 10)');
      }
    }
    
    debugPrint('✅ ProductsResponse.fromJson - Total parsed products: ${products.length}');
    debugPrint('✅ ProductsResponse.fromJson - Products with images: ${products.where((p) => p.imageUrl != null && p.imageUrl!.isNotEmpty).length}');
    
    // نرجع فقط المنتجات التي لها صور صحيحة
    return ProductsResponse(
      category: json["category"] != null
          ? ProductCategory.fromJson(json["category"] as Map<String, dynamic>)
          : null,
      products: products, // فقط المنتجات التي لها صور من API
    );
  }

  Map<String, dynamic> toJson() => {
        "category": category != null
            ? (category as ProductCategory).toJson()
            : null,
        "products": products.map((e) => (e as Product).toJson()).toList(),
      };
}

