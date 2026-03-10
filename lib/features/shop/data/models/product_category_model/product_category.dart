import '../../../domain/entities/product_category_entity.dart';

class ProductCategory extends ProductCategoryEntity {
  const ProductCategory({
    super.id,
    super.name,
    super.nameAr,
    super.imageUrl,
    super.iconName,
    super.description,
  });

  factory ProductCategory.fromJson(Map<String, dynamic> json) =>
      ProductCategory(
        id: json["id"]?.toString(),
        name: json["name"],
        nameAr: json["name"],
        imageUrl: _fixUrl(json["image"] ?? json["image_path"]),
        iconName: _convertIconClass(json["icon_class"]),
        description: null,
      );

  static String? _fixUrl(String? url) {
    if (url == null || url.isEmpty || url == "null" || url == "NULL") return null;
    if (url.startsWith('http')) return url;
    
    // Remove leading slash if present
    final cleanUrl = url.startsWith('/') ? url.substring(1) : url;
    return 'https://noamanycenter.com/$cleanUrl';
  }

  static String? _convertIconClass(String? iconClass) {
    if (iconClass == null) return null;
    // Convert Bootstrap icon classes to icon names
    // bi bi-capsule -> capsule
    // bi bi-lightning-fill -> lightning
    // etc.
    final parts = iconClass.split(' ');
    if (parts.isNotEmpty) {
      final lastPart = parts.last;
      // Remove 'bi-' prefix if exists
      if (lastPart.startsWith('bi-')) {
        return lastPart.substring(3);
      }
      return lastPart;
    }
    return iconClass;
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": nameAr ?? name,
        "image": imageUrl,
        "icon_class": iconName,
      };
}

