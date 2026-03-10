import 'package:gyms/core/utils/functions/base_one_response.dart';

class CouponValidationModel extends BaseOneResponse {
  const CouponValidationModel({
    super.status,
    super.data,
    super.message,
  });

  factory CouponValidationModel.fromJson(Map<String, dynamic> json) {
    return CouponValidationModel(
      status: json['status'] as int?,
      message: json['message'] as String?,
      data: json['data'] != null && json['data'] is Map<String, dynamic>
          ? json['data'] as Map<String, dynamic>
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
        'message': message,
        'data': data,
      };
}

