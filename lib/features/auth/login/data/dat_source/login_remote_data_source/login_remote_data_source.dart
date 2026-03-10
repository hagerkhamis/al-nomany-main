import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../../core/utils/functions/setup_service_locator.dart';
import '../../../../../../core/utils/network/api/network_api.dart';
import '../../../../../../core/utils/network/network_request.dart';
import '../../../../../../core/utils/network/network_utils.dart';
import 'package:gyms/features/auth/login/data/models/login_model/login_model/employee_model.dart';

typedef LoginResponse = Either<String, EmployeeModel>;

abstract class LoginRemoteDataSource {
  Future<LoginResponse> login(String phone, String password);
}

class LoginRemoteDataSourceImpl extends LoginRemoteDataSource {
  @override
  Future<LoginResponse> login(String phone, String password) async {
    LoginResponse loginResponse = left("");

    var body = {
      "phone": phone.trim(),
      "user_pass": password,
    };
    
    print('🔐 Login Request - Phone: ${phone.trim()}, Password: ${password.isNotEmpty ? "***" : "empty"}');
    print('🔐 Login URL: ${NewApi.baseUrl}${NewApi.doServerLoginApiCall}');
    print('🔐 Login Body: $body');
    print('🔐 Full URL: ${NewApi.baseUrl}${NewApi.doServerLoginApiCall}');
    print('🔐 Phone length: ${phone.trim().length}');
    print('🔐 Password length: ${password.length}');
    
    // Use form-urlencoded as the API expects it
    await getIt<NetworkRequest>().requestFutureData<EmployeeModel>(
      Method.post,
      params: body,
      options: Options(
        contentType: Headers.formUrlEncodedContentType,
        headers: {
          'Accept': 'application/json',
        },
      ),
      url: NewApi.doServerLoginApiCall,
      newBaseUrl: NewApi.baseUrl,
      onSuccess: (data) {
        print('✅ Login Success - Status: ${data.status}, Message: ${data.message}');
        if (data.status == 200) {
          loginResponse = right(data);
        } else {
          loginResponse = left(data.message ?? "Login failed");
        }
      },
      onError: (code, msg) {
        print('❌ Login Error - Code: $code, Message: $msg');
        print('❌ Login Error - Request Body was: $body');
        print('❌ Login Error - Phone: ${phone.trim()}, Password length: ${password.length}');
        
        // Provide more helpful error message
        String errorMessage = msg.toString();
        if (code == 500) {
          errorMessage = "حدث خطأ في الخادم. يرجى المحاولة مرة أخرى أو التواصل مع الدعم الفني";
        } else if (code == 401 || code == 403) {
          errorMessage = "اسم المستخدم أو كلمة المرور غير صحيحة";
        } else if (msg.toString().contains("Some Thing Wrong Happened")) {
          errorMessage = "حدث خطأ في الخادم. يرجى المحاولة مرة أخرى";
        }
        
        loginResponse = left(errorMessage);
      },
    );
    return loginResponse;
  }
}
