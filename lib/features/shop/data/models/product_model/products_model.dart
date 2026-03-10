import 'package:gyms/core/utils/functions/base_one_response.dart';
import 'products_response.dart';

class ProductsModel extends BaseOneResponse {
  const ProductsModel({
    super.status,
    super.data,
    super.message,
  });

  factory ProductsModel.fromJson(Map<String, dynamic> json) {
    return ProductsModel(
      status: json['status'] as int?,
      message: json['message'] as String?,
      data: json['data'] != null
          ? ProductsResponse.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
        'message': message,
        'data': (data as ProductsResponse?)?.toJson(),
      };
}

