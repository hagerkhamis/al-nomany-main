import 'package:gyms/features/auth/login/data/models/login_model/login_model/employee.dart';
import 'package:gyms/core/utils/functions/base_one_response.dart';

class EmployeeModel extends BaseOneResponse {
  const EmployeeModel(
      {super.status, super.data, super.message, super.logoutOption});

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    dynamic dataValue;
    if (json['data'] != null) {
      if (json['data'] is List<dynamic>) {
        dataValue = (json['data'] as List<dynamic>?)
            ?.map((e) => e is Map<String, dynamic> ? Employee.fromJson(e) : null)
            .whereType<Employee>()
            .toList();
      } else if (json['data'] is Map) {
        try {
          dataValue = Employee.fromJson(json['data'] as Map<String, dynamic>);
        } catch (e) {
          print('⚠️ Error parsing Employee data: $e');
          dataValue = null;
        }
      }
    }
    
    return EmployeeModel(
      status: json['status'] as int?,
      message: json['message'] as String?,
      data: dataValue,
      logoutOption: json['logout_option'] as int?,
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
        'message': message,
        'data': data?.map((e) => e.toJson()).toList(),
        'logout_option': logoutOption
      };
}
