import 'package:gyms/core/utils/functions/base_one_response.dart';
import 'product_detail_response.dart';

class ProductDetailModel extends BaseOneResponse {
  const ProductDetailModel({
    super.status,
    super.data,
    super.message,
  });

  factory ProductDetailModel.fromJson(Map<String, dynamic> json) {
    return ProductDetailModel(
      status: json['status'] as int?,
      message: json['message'] as String?,
      data: json['data'] != null
          ? ProductDetailResponse.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
        'message': message,
        'data': (data as ProductDetailResponse?)?.toJson(),
      };
}

