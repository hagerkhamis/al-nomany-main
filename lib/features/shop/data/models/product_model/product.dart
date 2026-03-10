import 'package:flutter/foundation.dart';
import '../../../domain/entities/product_entity.dart';

class Product extends ProductEntity {
  const Product({
    super.id,
    super.nameAr,
    super.nameEn,
    super.description,
    super.imageUrl,
    super.price,
    super.oldPrice,
    super.isAvailable,
    super.quantity,
    super.badge,
    super.categoryId,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    // قراءة الصورة والتأكد من أنها ليست فارغة
    // Check image or image_path
    String? imageUrl;
    final imageValue = json["image"] ?? json["image_path"];
    
    if (imageValue != null) {
      if (imageValue is String) {
        final trimmed = imageValue.trim();
        imageUrl = _fixUrl(trimmed);
      } else {
        final imageStr = imageValue.toString().trim();
        imageUrl = _fixUrl(imageStr);
      }
    }
    
    debugPrint('🖼️ Product.fromJson - id=${json["id"]}, raw image: $imageValue, final imageUrl: $imageUrl');
    
    return Product(
      id: json["id"]?.toString(),
      nameAr: json["name"],
      nameEn: json["name_en"],
      description: json["description"] ?? json["short_description"] ?? "",
      imageUrl: imageUrl,
      price: _parseDouble(json["price"]),
      oldPrice: _parseDouble(json["old_price"]),
      isAvailable: json["stock_status"] == "in_stock",
      quantity: _parseInt(json["current_stock"]),
      badge: _parseBadge(json["selected_badge"]),
      categoryId: json["category_id"]?.toString(),
    );
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value);
      return parsed;
    }
    return null;
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) {
      final parsed = int.tryParse(value);
      return parsed;
    }
    return null;
  }

  static String? _parseBadge(dynamic value) {
    if (value == null) return null;
    final badgeValue = value.toString();
    // Map badge values: "1" -> "new", "2" -> "special", "4" -> "discount"
    switch (badgeValue) {
      case "1":
        return "new";
      case "2":
        return "special";
      case "4":
        return "discount";
      default:
        return null;
    }
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": nameAr,
        "name_en": nameEn,
        "description": description,
        "image": imageUrl,
        "price": price?.toString(),
        "old_price": oldPrice?.toString(),
        "stock_status": isAvailable == true ? "in_stock" : "out_of_stock",
        "current_stock": quantity?.toString(),
        "selected_badge": _badgeToApiValue(badge),
        "category_id": categoryId,
      };

  static String? _fixUrl(String? url) {
    if (url == null || url.isEmpty || url == "null" || url == "NULL") return null;
    if (url.startsWith('http')) return url;
    
    // Remove leading slash if present
    final cleanUrl = url.startsWith('/') ? url.substring(1) : url;
    return 'https://noamanycenter.com/$cleanUrl';
  }

  String? _badgeToApiValue(String? badge) {
    switch (badge) {
      case "new":
        return "1";
      case "special":
        return "2";
      case "discount":
        return "4";
      default:
        return null;
    }
  }
}

