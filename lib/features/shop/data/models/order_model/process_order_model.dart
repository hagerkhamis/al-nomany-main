import 'package:gyms/core/utils/functions/base_one_response.dart';

class ProcessOrderModel extends BaseOneResponse {
  final String? orderId;

  const ProcessOrderModel({
    super.status,
    super.data,
    super.message,
    this.orderId,
  });

  factory ProcessOrderModel.fromJson(Map<String, dynamic> json) {
    String? orderId;
    
    // Extract order_id from data if it exists
    if (json['data'] != null && json['data'] is Map<String, dynamic>) {
      final dataMap = json['data'] as Map<String, dynamic>;
      orderId = dataMap['order_id']?.toString();
    }
    
    return ProcessOrderModel(
      status: json['status'] as int?,
      message: json['message'] as String?,
      data: json['data'],
      orderId: orderId,
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
        'message': message,
        'data': data,
        'order_id': orderId,
      };
}

