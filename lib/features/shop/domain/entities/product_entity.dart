import 'package:equatable/equatable.dart';

class ProductEntity extends Equatable {
  final String? id;
  final String? nameAr;
  final String? nameEn;
  final String? description;
  final String? imageUrl;
  final double? price;
  final double? oldPrice;
  final bool? isAvailable;
  final int? quantity;
  final String? badge; // 'new', 'special', 'discount', null
  final String? categoryId;

  const ProductEntity({
    this.id,
    this.nameAr,
    this.nameEn,
    this.description,
    this.imageUrl,
    this.price,
    this.oldPrice,
    this.isAvailable,
    this.quantity,
    this.badge,
    this.categoryId,
  });

  @override
  List<Object?> get props => [
        id,
        nameAr,
        nameEn,
        description,
        imageUrl,
        price,
        oldPrice,
        isAvailable,
        quantity,
        badge,
        categoryId,
      ];
}

