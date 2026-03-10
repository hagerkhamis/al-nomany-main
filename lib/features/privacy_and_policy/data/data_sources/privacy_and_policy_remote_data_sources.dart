import 'package:gyms/features/privacy_and_policy/data/models/privacy_and_policy_model.dart';
import 'package:gyms/features/privacy_and_policy/domain/entities/privacy_and_policy_entity.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../../core/utils/functions/setup_service_locator.dart';
import '../../../../../../core/utils/network/api/network_api.dart';
import '../../../../../../core/utils/network/network_request.dart';
import '../../../../../../core/utils/network/network_utils.dart';

typedef PrivacyAndPolicyResponse = Either<String, PrivacyAndPolicyEntity>;

abstract class PrivacyAndPolicyRemoteDataSource {
  Future<PrivacyAndPolicyResponse> getPrivacyAndPolicyData();
}

class PrivacyAndPolicyRemoteDataSourceImpl
    extends PrivacyAndPolicyRemoteDataSource {
  @override
  Future<PrivacyAndPolicyResponse> getPrivacyAndPolicyData() async {
    PrivacyAndPolicyResponse privacyAndPolicyResponse = left("");

    print('🔍 Fetching Privacy Policy');
    print('🔍 URL: ${NewApi.baseUrl}${NewApi.doServerPrivacyAndPolicyCall}');

    await getIt<NetworkRequest>().requestFutureData<PrivacyAndPolicyModel>(
      Method.get,
      options: Options(contentType: Headers.formUrlEncodedContentType),
      url: NewApi.doServerPrivacyAndPolicyCall,
      newBaseUrl: NewApi.baseUrl,
      onSuccess: (data) {
        print('✅ Privacy Policy Success - Status: ${data.status}, Has Data: ${data.data != null}');
        print('✅ Message: ${data.message}');
        print('✅ Data type: ${data.data.runtimeType}');
        if (data.data != null) {
          print('✅ Data value: ${data.data}');
          print('✅ Data length: ${(data.data as String?)?.length ?? "N/A"}');
        }
        
        // Check if data is empty or null
        if (data.status == 200) {
          if (data.data != null && data.data!.isNotEmpty) {
            print('✅ Returning privacy policy data');
          privacyAndPolicyResponse = right(data);
          } else {
            print('⚠️ Status 200 but data is empty or null');
            String errorMsg = data.message ?? "لا توجد سياسة خصوصية متاحة";
            privacyAndPolicyResponse = left(errorMsg);
          }
        } else {
          print('❌ Status is not 200: ${data.status}, message: ${data.message}');
          String errorMsg = data.message ?? "حدث خطأ في جلب سياسة الخصوصية";
          privacyAndPolicyResponse = left(errorMsg);
        }
      },
      onError: (code, msg) {
        print('❌ Privacy Policy Error - Code: $code, Message: $msg');
        String errorMessage = msg.toString();
        if (errorMessage.isEmpty || errorMessage == "null" || errorMessage == code.toString()) {
          // If message is just the code or empty, provide a better message
          if (code == 1004) {
            errorMessage = "انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى";
          } else if (code == 404) {
            errorMessage = "لا توجد سياسة خصوصية متاحة";
          } else {
            errorMessage = "حدث خطأ في جلب سياسة الخصوصية. يرجى المحاولة مرة أخرى";
          }
        }
        privacyAndPolicyResponse = left(errorMessage);
      },
    );
    return privacyAndPolicyResponse;
  }
}
