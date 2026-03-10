import 'package:equatable/equatable.dart';

class ProductCategoryEntity extends Equatable {
  final String? id;
  final String? name;
  final String? nameAr;
  final String? imageUrl;
  final String? iconName;
  final String? description;

  const ProductCategoryEntity({
    this.id,
    this.name,
    this.nameAr,
    this.imageUrl,
    this.iconName,
    this.description,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        nameAr,
        imageUrl,
        iconName,
        description,
      ];
}

