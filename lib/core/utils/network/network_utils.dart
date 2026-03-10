import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants.dart';
import '../log_utils.dart';
import 'api/network_api.dart';
import 'entity_factory.dart';
import 'exception/error_status.dart';
import 'exception/exception_handle.dart';
import 'interceptors.dart';
import 'net_response.dart';
import '../../../features/auth/login/data/models/login_model/login_model/employee_model.dart';
import '../../../features/privacy_and_policy/data/models/privacy_and_policy_model.dart';
import '../../../features/about_app/data/models/about_app_model/about_app_model.dart';
import '../../../features/shop/data/models/coupon_model/coupon_validation_model.dart';

//Set default Header Not configured User-Agent Eye open API 403
Map<String, dynamic> headers = {
  "Accept": "application/json",
  HttpHeaders.authorizationHeader: ' '
  // "User-Agent": "insomnia/6.4.1",
//  "Content-Type":"application/x-www-form-urlencoded",
};

class DioUtils {
  factory DioUtils() {
    return _singleInstance;
  }

  DioUtils._internal() {
    _options = BaseOptions(
      baseUrl: Api.baseUrl,
      connectTimeout: const Duration(milliseconds: 60000), // Increased to 60 seconds

      ///The interval between receiving data before and after the response stream
      receiveTimeout: const Duration(milliseconds: 60000), // Increased to 60 seconds
      
      ///Send timeout
      sendTimeout: const Duration(milliseconds: 60000), // Increased to 60 seconds

      ///If the returned is json (content-type), dio is automatically converted to json by default, no need to manually transfer
      ///(https://github.com/flutterchina/dio/issues/30)
      responseType: ResponseType.plain,

      //Default headers configuration
      headers: headers,

      validateStatus: (status) {
        //Whether to use http status code for judgment, true means not to use http status code for judgment
        return true;
      },
    );
    _dio = Dio(_options);

    //Add cookie blocker management
//    _dio.interceptors.add(CookieManager(CookieJar()));

    //Unified request header interceptor
    _dio!.interceptors.add(AuthInterceptor());

    //Web log blocker
    _dio!.interceptors.add(LoggingInterceptor());

    _dio!.interceptors.add(AdapterInterceptor());
  }

  static Dio? _dio;
  static final DioUtils _singleInstance = DioUtils._internal();

  BaseOptions? _options;

  static DioUtils get instance => DioUtils();

  Dio getDio() {
    return _dio!;
  }

  Future requestDataFuture<T>(Method method, String url, String newBaseUrl,
      {Function(T t)? onSuccess,
      Function(List<T> list)? onSuccessList,
      Function(int code, String msg)? onError,
      dynamic params,
      FormData? dataForm,
      bool? isFormData,
      Map<String, dynamic>? queryParameters,
      CancelToken? cancelToken,
      Options? options,
      bool isList = false}) async {
    if (newBaseUrl.isNotEmpty) {
      _options!.baseUrl = newBaseUrl;
    } else {
      _options!.baseUrl = Api.baseUrl;
    }
    String requestMethod = _getMethod(method);
    return await _request<T>(requestMethod, url,
            data: params,
            isFormData: isFormData,
            dataForm: dataForm,
            queryParameters: queryParameters,
            options: options,
            cancelToken: cancelToken)
        .then((BaseResponse<T> result) {
      debugPrint('🔍 Checking result for URL: $url');
      debugPrint('🔍 Result code: ${result.code}, Expected: ${ErrorStatus.rEQUESTDATAOK}');
      debugPrint('🔍 Result data is null: ${result.data == null}');
      debugPrint('🔍 isList: $isList');
      
      if (result.code == ErrorStatus.rEQUESTDATAOK) {
        debugPrint('✅ Code matches! Calling success handler');
        // Check if we have listData (data was a List in JSON)
        bool hasListData = result.listData != null && result.listData!.isNotEmpty;
        
        if (isList || hasListData) {
          if (onSuccessList != null) {
            debugPrint('✅ Calling onSuccessList with ${result.listData?.length ?? 0} items');
            onSuccessList(result.listData!);
          } else {
            debugPrint('⚠️ onSuccessList is null but we have listData');
            // If onSuccessList is null but we have listData, try to call onSuccess with first item
            if (onSuccess != null && result.listData!.isNotEmpty) {
              debugPrint('✅ Falling back to onSuccess with first list item');
              onSuccess(result.listData![0]);
            }
          }
        } else {
          if (onSuccess != null) {
            if (result.data != null) {
              debugPrint('✅ Calling onSuccess with data');
            onSuccess(result.data as T);
            } else {
              debugPrint('⚠️ result.data is null, checking if this is a "no data" case');
              // Check if this is a "no data" case (valid empty state)
              String errorMsg = result.message ?? "";
              bool isNoDataCase = errorMsg.contains("لا يوجد بيانات") || 
                                 errorMsg.contains("لا توجد") ||
                                 errorMsg.contains("لم يتم العثور") ||
                                 errorMsg.contains("No data") ||
                                 errorMsg.contains("تأكد من البيانات المدخلة") ||
                                 errorMsg.contains("تأكد من") ||
                                 errorMsg.trim().isEmpty;
              
              // Special handling for models that expect a list in their data field
              // Check if T is MyMessagesModel, MySubscribtionsModel, MyInbodyModel, etc.
              String typeString = T.toString();
              bool isListModel = typeString.contains("MyMessagesModel") ||
                                 typeString.contains("MySubscribtionsModel") ||
                                 typeString.contains("SubscribtionsModel") ||
                                 typeString.contains("MyInbodyModel") ||
                                 typeString.contains("AllNewsModel") ||
                                 typeString.contains("AllOffersModel") ||
                                 typeString.contains("ExerciseModel") ||
                                 typeString.contains("ExerciseCatModel") ||
                                 typeString.contains("CaptainsModel") ||
                                 typeString.contains("ProductCategoryModel");
              
              if (isNoDataCase && isListModel) {
                // For models that expect a list, create the model with empty list
                debugPrint('✅ "No data" case for list model ($typeString) - creating model with empty list');
                try {
                  // Create a model with status 200, message, and empty data list
                  final modelMap = {
                    "status": 200,
                    "message": errorMsg.isEmpty ? "لا توجد بيانات متاحة" : errorMsg,
                    "data": <dynamic>[],
                  };
                  
                  // Try to create the model using EntityFactory
                  final obj = EntityFactory.generateOBJ<T>(modelMap);
                  if (obj != null) {
                    debugPrint('✅ Created $typeString with empty list');
                    onSuccess(obj);
                  } else {
                    debugPrint('⚠️ EntityFactory returned null for $typeString, calling onError');
                    if (onError != null) {
                      _onError(ErrorStatus.pARSEERROR, errorMsg.isEmpty ? "لا توجد بيانات متاحة" : errorMsg, onError);
                    }
                  }
                } catch (e) {
                  debugPrint('❌ Error creating $typeString with empty list: $e');
                  if (onError != null) {
                    _onError(ErrorStatus.pARSEERROR, errorMsg.isEmpty ? "لا توجد بيانات متاحة" : errorMsg, onError);
                  }
                }
              } else if (isNoDataCase && isList) {
                // For list requests, "no data" is a valid state - return empty list
                debugPrint('✅ "No data" case for list request - calling onSuccessList with empty list');
                if (onSuccessList != null) {
                  onSuccessList([]);
                } else {
                  debugPrint('⚠️ onSuccessList is null for list request');
                  if (onError != null) {
                    _onError(ErrorStatus.pARSEERROR, errorMsg.isEmpty ? "لا توجد بيانات متاحة" : errorMsg, onError);
                  }
                }
              } else {
                // For non-list requests or actual errors, call onError
                debugPrint('⚠️ Calling onError because data is null: $errorMsg');
                if (onError != null) {
                  _onError(ErrorStatus.pARSEERROR, errorMsg.isEmpty ? "لا توجد بيانات متاحة" : errorMsg, onError);
                }
              }
            }
          } else {
            debugPrint('⚠️ onSuccess is null');
          }
        }
      } else {
        debugPrint('❌ Code does not match! Code: ${result.code}, Expected: ${ErrorStatus.rEQUESTDATAOK}');
        //Logo.e(result.toString());
        _onError(result.code ?? ErrorStatus.pARSEERROR, result.message ?? "Unknown error", onError!);
      }
    }, onError: (e) {
      //Logo.e(e.toString());
      debugPrint('❌❌❌ Request error for URL: $url');
      debugPrint('❌❌❌ Error type: ${e.runtimeType}');
      debugPrint('❌❌❌ Error details: $e');
      if (e is DioException) {
        debugPrint('❌❌❌ DioException type: ${e.type}');
        debugPrint('❌❌❌ DioException message: ${e.message}');
        debugPrint('❌❌❌ DioException response: ${e.response}');
        debugPrint('❌❌❌ DioException status code: ${e.response?.statusCode}');
        debugPrint('❌❌❌ DioException requestOptions: ${e.requestOptions.uri}');
        debugPrint('❌❌❌ DioException requestOptions headers: ${e.requestOptions.headers}');
        debugPrint('❌❌❌ DioException requestOptions data: ${e.requestOptions.data}');
        
        // Check if it's a connection timeout
        if (e.type == DioExceptionType.connectionTimeout) {
          debugPrint('⚠️⚠️⚠️ CONNECTION TIMEOUT - Request did not reach the server!');
          debugPrint('⚠️ Possible causes:');
          debugPrint('   1. Emulator/Device cannot reach the server');
          debugPrint('   2. Network configuration issue');
          debugPrint('   3. DNS resolution problem');
          debugPrint('   4. SSL certificate issue');
          debugPrint('   5. Firewall blocking the connection');
        }
      }
      _cancelLog(e, url);
      NetError error = ExceptionHandle.handleException(e);
      debugPrint('❌❌❌ Handled error code: ${error.code}, message: ${error.msg}');
      _onError(error.code, error.msg, onError!);
    });
  }

  BaseResponse parseError() {
    return BaseResponse(ErrorStatus.pARSEERROR, "Data parsing error", null);
  }

  //Request the operation of a single object
  Future<BaseResponse<T?>> request<T>(String method, String url,
      {dynamic params,
      Map<String, dynamic>? dataForm,
      bool? isFormData,
      Map<String, dynamic>? queryParameters,
      CancelToken? cancelToken,
      Options? options}) async {
    var response = await _request<T>(method, url,
        data: isFormData == true ? dataForm : params,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken);
    return response;
  }

  requestData<T>(Method method, String url,
      {Function(T t)? onSuccess,
      Function(List<T> t)? onSuccessList,
      Function(int code, String msg)? onError,
      dynamic params,
      FormData? dataForm,
      bool? isFormData = false,
      Map<String, dynamic>? queryParameters,
      CancelToken? cancelToken,
      Options? options,
      bool isList = false}) {
    String requestMethod = _getMethod(method);
    Stream.fromFuture(_request<T>(requestMethod, url,
            data: isFormData == true ? dataForm : params,
            queryParameters: queryParameters,
            options: options,
            cancelToken: cancelToken))
        .asBroadcastStream()
        .listen((result) {
      //Successful data returned
      if (result.code == ErrorStatus.rEQUESTDATAOK) {
        if (isList) {
          if (onSuccessList != null) {
            onSuccessList(result.listData!);
          }
        } else {
          if (onSuccess != null && result.data != null) {
            onSuccess(result.data as T);
          }
        }
      } else {
        _onError(result.code!, result.message!, onError!);
        if (result.code! == 401) {
          // Utils.showToast(
          //   message: S.current.logoutSuccess,
          // );
          ////    AppSharedPreferences().clearPref();
          // GoRoute(
          //   path: RouterPathsConstant.moveToLogin,
          //   pageBuilder: (context, state) {
          //     Navigator.of(context).pushAndRemoveUntil(
          //         MaterialPageRoute(builder: (context) => const LoginScreen()),
          //         (Route<dynamic> route) => false);
          //     return MaterialPage(
          //       key: state.pageKey,
          //       child: BlocProvider(
          //         create: (context) => getIt<LoginCubit>(),
          //         child: const LoginScreen(),
          //       ),
          //     );
          //   },
          // );
          // context.go(RouterPathsConstant.moveToOpening);
        }
      }
    }, onError: (e) {
      _cancelLog(e, url);
      NetError error = ExceptionHandle.handleException(e);

      _onError(error.code, error.msg, onError!);
    });
  }

  ///The returned data is processed uniformly and parsed into corresponding Bean
  Future<BaseResponse<T>> _request<T>(String method, String url,
      {Map<String, dynamic>? data,
      FormData? dataForm,
      bool? isFormData = false,
      Map<String, dynamic>? queryParameters,
      CancelToken? cancelToken,
      Options? options}) async {
    try {
      debugPrint('Making request: $method $url');
      debugPrint('Base URL: ${_options?.baseUrl}');
      debugPrint('Full URL: ${_options?.baseUrl}$url');
      debugPrint('Request data: ${isFormData == true ? dataForm : data}');
      debugPrint('Request queryParameters: $queryParameters');
      
      // Ensure options is not null
      final requestOptions = options ?? Options();
      debugPrint('📤 Sending request: $method $url');
      debugPrint('📤 Request start time: ${DateTime.now()}');
      
      var response = await _dio!.request(url,
          data: isFormData == true ? dataForm : data,
          queryParameters: queryParameters,
          options: _setOptions(method, requestOptions),
          cancelToken: cancelToken);
      
      debugPrint('📥 Request end time: ${DateTime.now()}');
      
      debugPrint('📥 Received response for: $url');
      debugPrint('Response status code: ${response.statusCode}');
      debugPrint('Response headers: ${response.headers}');
      debugPrint('Response data type: ${response.data.runtimeType}');
      if (response.data != null) {
        String dataStr = response.data.toString();
        int previewLength = dataStr.length > 200 ? 200 : dataStr.length;
        debugPrint('Response data preview: ${dataStr.substring(0, previewLength)}');
      } else {
        debugPrint('Response data preview: null');
      }
      
      try {
        // Check if response.data is null or empty
        if (response.data == null) {
          debugPrint('⚠️ Response data is null for URL: $url');
          debugPrint('⚠️ This usually means the backend server returned an empty response');
          return BaseResponse(ErrorStatus.pARSEERROR, "الخادم لم يعد بأي بيانات. قد يكون الخادم متوقفاً أو هناك مشكلة في الاتصال", null);
        }

        String responseDataString = response.data.toString().trim();
        
        // Check if response data is empty
        if (responseDataString.isEmpty || responseDataString == "null") {
          debugPrint('⚠️ Response data is empty or null for URL: $url');
          debugPrint('⚠️ This usually means the backend server returned an empty response');
          return BaseResponse(ErrorStatus.pARSEERROR, "الخادم لم يعد بأي بيانات. قد يكون الخادم متوقفاً أو هناك مشكلة في الاتصال", null);
        }

        Map<String, dynamic> map = await compute(parseData, responseDataString);
        debugPrint('✅ Successfully parsed response for URL: $url');
        debugPrint('📋 Parsed map keys: ${map.keys}');
        debugPrint('📋 Parsed map status value: ${map["status"]}');
        debugPrint('📋 Parsed map code value: ${map[AppConstant.code]}');
        
        // Create BaseResponse<T> directly instead of using fromJson which returns BaseResponse<dynamic>
        // Handle status/code - API might return "status" or "code"
        int? code;
        
        // First check for "status" field (new API format)
        if (map.containsKey("status")) {
          final statusValue = map["status"];
          if (statusValue is int) {
            // Convert status 200 to code 0 (success)
            if (statusValue == 200) {
              code = 0; // rEQUESTDATAOK
              debugPrint('✅ Using status field: 200 -> converted to code: 0');
            } else {
              code = statusValue;
              debugPrint('✅ Using status field: $code');
            }
          } else if (statusValue is String) {
            final parsedStatus = int.tryParse(statusValue);
            if (parsedStatus == 200) {
              code = 0; // rEQUESTDATAOK
              debugPrint('✅ Using status field (parsed from string): 200 -> converted to code: 0');
            } else {
              code = parsedStatus;
              debugPrint('✅ Using status field (parsed from string): $code');
            }
          }
        }
        
        // If status not found, check for "code" field (old format)
        if (code == null && map.containsKey(AppConstant.code)) {
          final codeValue = map[AppConstant.code];
          if (codeValue is int) {
            code = codeValue;
            debugPrint('✅ Using code field: $code');
            
            // Special handling: If code is 400 with "لا يوجد بيانات" message, treat as success (empty data)
            final messageValue = map[AppConstant.message] as String?;
            debugPrint('🔍 Checking code 400 conversion - code: $code, message: $messageValue');
            if (code == 400 && messageValue != null) {
              debugPrint('🔍 Message contains check: ${messageValue.contains("لا يوجد بيانات") || messageValue.contains("لا توجد") || messageValue.contains("No data")}');
              if (messageValue.contains("لا يوجد بيانات") || 
                  messageValue.contains("لا توجد") ||
                  messageValue.contains("لم يتم العثور") ||
                  messageValue.contains("No data") ||
                  messageValue.trim().isEmpty) {
                debugPrint('⚠️⚠️⚠️ Code 400 with "no data" message - converting to code: 0');
                code = 0; // Convert to success code
                debugPrint('✅✅✅ Code converted successfully to: $code');
              }
            }
          } else if (codeValue is String) {
            code = int.tryParse(codeValue);
            debugPrint('✅ Using code field (parsed from string): $code');
            
            // Special handling for string code
            if (code == 400) {
              final messageValue = map[AppConstant.message] as String?;
              debugPrint('🔍 Checking code 400 (string) conversion - message: $messageValue');
              if (messageValue != null && 
                  (messageValue.contains("لا يوجد بيانات") || 
                   messageValue.contains("لا توجد") ||
                   messageValue.contains("No data") ||
                   messageValue.contains("تأكد من البيانات المدخلة") ||
                   messageValue.contains("تأكد من") ||
                   messageValue.trim().isEmpty)) {
                debugPrint('⚠️⚠️⚠️ Code 400 (string) with "no data" message - converting to code: 0');
                code = 0; // Convert to success code
                debugPrint('✅✅✅ Code converted successfully to: $code');
              }
            }
          } else if (codeValue != null) {
            code = int.tryParse(codeValue.toString());
            debugPrint('✅ Using code field (parsed from toString): $code');
            
            // Special handling for parsed code
            if (code == 400) {
              final messageValue = map[AppConstant.message] as String?;
              debugPrint('🔍 Checking code 400 (parsed) conversion - message: $messageValue');
              if (messageValue != null && 
                  (messageValue.contains("لا يوجد بيانات") || 
                   messageValue.contains("لا توجد") ||
                   messageValue.contains("No data") ||
                   messageValue.contains("تأكد من البيانات المدخلة") ||
                   messageValue.contains("تأكد من") ||
                   messageValue.trim().isEmpty)) {
                debugPrint('⚠️⚠️⚠️ Code 400 (parsed) with "no data" message - converting to code: 0');
                code = 0; // Convert to success code
                debugPrint('✅✅✅ Code converted successfully to: $code');
              }
            }
          }
        }
        
        // If code is still null and we have a successful response, default to 0
        if (code == null && map.containsKey(AppConstant.data)) {
          debugPrint('⚠️ Code/Status is null but data exists, defaulting to 0');
          code = 0;
        } else if (code == null) {
          debugPrint('⚠️⚠️⚠️ Code/Status is still null after all checks!');
          debugPrint('⚠️ Map keys: ${map.keys}');
          debugPrint('⚠️ Map values: ${map.values}');
          // Default to 0 if we have data, otherwise use a default error code
          if (map.containsKey(AppConstant.data)) {
            code = 0;
          } else {
            code = ErrorStatus.pARSEERROR;
          }
        }
        final message = map[AppConstant.message] as String?;
        debugPrint('📋 Final code: $code, message: $message');
        T? data;
        List<T> listData = [];
        
        debugPrint('📋 Checking for data field in map...');
        debugPrint('📋 Map contains data: ${map.containsKey(AppConstant.data)}');
        if (map.containsKey(AppConstant.data)) {
          final dataValue = map[AppConstant.data];
          debugPrint('📋 Data value type: ${dataValue.runtimeType}');
          debugPrint('📋 Data value: $dataValue');
          debugPrint('📋 Data is null: ${dataValue == null}');
          debugPrint('📋 Data is empty string: ${dataValue == ""}');
          debugPrint('📋 Data is empty list: ${dataValue is List && (dataValue as List).isEmpty}');
          
          // Handle ProductsModel - data is an object with category and products
          if (T.toString().contains("ProductsModel") && dataValue is Map<String, dynamic>) {
            debugPrint('✅ ProductsModel: data is Map, creating model with object structure');
            final modelMap = Map<String, dynamic>.from(map);
            
            // Ensure status exists
            if (!modelMap.containsKey("status")) {
              if (modelMap.containsKey("code")) {
                final codeValue = modelMap["code"];
                if (codeValue == 0) {
                  modelMap["status"] = 200;
                } else {
                  modelMap["status"] = codeValue;
                }
              } else {
                modelMap["status"] = 200;
              }
            }
            
            try {
              final obj = EntityFactory.generateOBJ<T>(modelMap);
              if (obj == null) {
                debugPrint('⚠️⚠️⚠️ EntityFactory.generateOBJ returned NULL for ProductsModel');
              } else {
                debugPrint('✅ EntityFactory.generateOBJ succeeded for ProductsModel');
              }
              data = obj;
            } catch (e) {
              debugPrint('❌ Failed to create ProductsModel: $e');
              data = null;
            }
          }
          // Handle null or empty data for PrivacyAndPolicyModel
          else if (dataValue == null || dataValue == "" || (dataValue is List && (dataValue as List).isEmpty)) {
            if (T.toString().contains("PrivacyAndPolicyModel")) {
              debugPrint('⚠️ PrivacyAndPolicyModel: data is null/empty, creating model with empty string');
              final modelMap = Map<String, dynamic>.from(map);
              modelMap[AppConstant.data] = ""; // Set empty string for data
              // Ensure status exists
              if (!modelMap.containsKey("status")) {
                if (modelMap.containsKey("code")) {
                  final codeValue = modelMap["code"];
                  if (codeValue == 0) {
                    modelMap["status"] = 200;
                  } else {
                    modelMap["status"] = codeValue;
                  }
                } else {
                  modelMap["status"] = 200;
                }
              }
              try {
                data = PrivacyAndPolicyModel.fromJson(modelMap) as T?;
                debugPrint('✅ Created PrivacyAndPolicyModel with empty data');
              } catch (e) {
                debugPrint('❌ Failed to create PrivacyAndPolicyModel: $e');
                data = null;
              }
            } else {
              data = null;
            }
          } else if (map[AppConstant.data] is List) {
            // Check if T expects the full structure (models that extend BaseOneResponse or have status field)
            if (T.toString().contains("AboutAppModel") || 
                T.toString().contains("PrivacyAndPolicyModel") ||
                T.toString().contains("EmployeeModel") ||
                T.toString().contains("MyNewsModel") ||
                T.toString().contains("MyOffersModel") ||
                T.toString().contains("AdsModel") ||
                T.toString().contains("MyServicesModel") ||
                T.toString().contains("MyMessagesModel") ||
                T.toString().contains("MySubscribtionsModel") ||
                T.toString().contains("SubscribtionsModel") ||
                T.toString().contains("MyInbodyModel") ||
                T.toString().contains("ExerciseModel") ||
                T.toString().contains("ExerciseCatModel") ||
                T.toString().contains("CaptainsModel") ||
                T.toString().contains("ProductCategoryModel") ||
                T.toString().contains("ProductsModel") ||
                T.toString().contains("ProductDetailModel") ||
                T.toString().contains("ClassModel")) {
              // For these models, create the model with the full structure
              final modelMap = Map<String, dynamic>.from(map);
              
              // Check if data is empty list - for PrivacyAndPolicyModel, data should be String, not List
              if (T.toString().contains("PrivacyAndPolicyModel") && dataValue is List) {
                debugPrint('⚠️ PrivacyAndPolicyModel expects String data but got List');
                if ((dataValue as List).isEmpty) {
                  debugPrint('⚠️ List is empty, setting data to empty string');
                  modelMap[AppConstant.data] = "";
                } else {
                  // Try to extract string from first item
                  final firstItem = (dataValue as List)[0];
                  if (firstItem is Map && firstItem.containsKey('policy_content')) {
                    modelMap[AppConstant.data] = firstItem['policy_content']?.toString() ?? "";
                  } else if (firstItem is Map && firstItem.containsKey('data')) {
                    modelMap[AppConstant.data] = firstItem['data']?.toString() ?? "";
                  } else {
                    modelMap[AppConstant.data] = firstItem.toString();
                  }
                }
              }
              
              // Always ensure status exists for these models
              // If status exists, keep it. Otherwise, convert code to status
              if (!modelMap.containsKey("status")) {
                if (modelMap.containsKey("code")) {
                  // Convert code 0 to status 200 for success
                  final codeValue = modelMap["code"];
                  if (codeValue == 0) {
                    modelMap["status"] = 200;
                    debugPrint('✅ Converted code 0 to status 200 for ${T.toString()}');
                  } else {
                    modelMap["status"] = codeValue;
                    debugPrint('✅ Converted code $codeValue to status for ${T.toString()}');
                  }
                } else {
                  // If neither status nor code exists, default to 200 for success
                  modelMap["status"] = 200;
                  debugPrint('⚠️ No status or code found, defaulting to status 200 for ${T.toString()}');
                }
              } else {
                // If status exists, make sure it's 200 (not 0 or other values)
                if (modelMap["status"] == 0) {
                  modelMap["status"] = 200;
                  debugPrint('✅ Converted status 0 to 200 for ${T.toString()}');
                } else {
                  debugPrint('✅ Status already exists in map: ${modelMap["status"]}');
                }
              }
              
              debugPrint('🔧 Creating ${T.toString()} with status: ${modelMap["status"]}');
              final obj = EntityFactory.generateOBJ<T>(modelMap);
              if (obj == null) {
                debugPrint('⚠️⚠️⚠️ EntityFactory.generateOBJ returned NULL for ${T.toString()}');
              } else {
                debugPrint('✅ EntityFactory.generateOBJ succeeded for ${T.toString()}');
              }
              data = obj;
            } else {
              // For other models, add each item to listData
              for (var item in (map[AppConstant.data] as List)) {
                if (T.toString() == "String") {
                  listData.add(item.toString() as T);
                } else {
                  final obj = EntityFactory.generateOBJ<T>(item);
                  if (obj != null) {
                    listData.add(obj);
                  }
                }
              }
            }
          } else {
            // data is not a List - it might be String, Map, or null
            debugPrint('📋 Data is not a List, type: ${map[AppConstant.data].runtimeType}');
            
            if (T.toString() == "String") {
              data = map[AppConstant.data].toString() as T;
            } else if (T.toString() == "Map<dynamic, dynamic>") {
              data = map[AppConstant.data] as T;
            } else {
              // Handle ProductDetailModel - data is an object with product, category, product_images, related_products
              if (T.toString().contains("ProductDetailModel") && map[AppConstant.data] is Map<String, dynamic>) {
                debugPrint('✅ ProductDetailModel: data is Map, creating model with object structure');
                final modelMap = Map<String, dynamic>.from(map);
                
                // Ensure status exists
                if (!modelMap.containsKey("status")) {
                  if (modelMap.containsKey("code")) {
                    final codeValue = modelMap["code"];
                    if (codeValue == 0) {
                      modelMap["status"] = 200;
                    } else {
                      modelMap["status"] = codeValue;
                    }
                  } else {
                    modelMap["status"] = 200;
                  }
                } else {
                  // If status exists, make sure it's 200 (not 0 or other values)
                  if (modelMap["status"] == 0) {
                    modelMap["status"] = 200;
                    debugPrint('✅ Converted status 0 to 200 for ProductDetailModel');
                  }
                }
                
                debugPrint('🔧 Creating ProductDetailModel with status: ${modelMap["status"]}');
                try {
                  final obj = EntityFactory.generateOBJ<T>(modelMap);
                  if (obj == null) {
                    debugPrint('⚠️⚠️⚠️ EntityFactory.generateOBJ returned NULL for ProductDetailModel');
                  } else {
                    debugPrint('✅ EntityFactory.generateOBJ succeeded for ProductDetailModel');
                  }
                  data = obj;
                } catch (e) {
                  debugPrint('❌ Failed to create ProductDetailModel: $e');
                  data = null;
                }
              } else if (T.toString().contains("CouponValidationModel") && map[AppConstant.data] is Map<String, dynamic>) {
                debugPrint('✅ CouponValidationModel: data is Map, creating model with object structure');
                final modelMap = Map<String, dynamic>.from(map);
                
                // Ensure status exists
                if (!modelMap.containsKey("status")) {
                  if (modelMap.containsKey("code")) {
                    final codeValue = modelMap["code"];
                    if (codeValue == 0) {
                      modelMap["status"] = 200;
                    } else {
                      modelMap["status"] = codeValue;
                    }
                  } else {
                    modelMap["status"] = 200;
                  }
                } else {
                  // If status exists, make sure it's 200 (not 0 or other values)
                  if (modelMap["status"] == 0) {
                    modelMap["status"] = 200;
                    debugPrint('✅ Converted status 0 to 200 for CouponValidationModel');
                  }
                }
                
                debugPrint('🔧 Creating CouponValidationModel with status: ${modelMap["status"]}');
                debugPrint('🔧 CouponValidationModel data: ${modelMap[AppConstant.data]}');
                try {
                  final obj = EntityFactory.generateOBJ<T>(modelMap);
                  if (obj == null) {
                    debugPrint('⚠️⚠️⚠️ EntityFactory.generateOBJ returned NULL for CouponValidationModel');
                    // Try direct fromJson as fallback
                    try {
                      data = CouponValidationModel.fromJson(modelMap) as T?;
                      debugPrint('✅ Created CouponValidationModel using direct fromJson');
                    } catch (e2) {
                      debugPrint('❌ Failed to create CouponValidationModel with direct fromJson: $e2');
                      data = null;
                    }
                  } else {
                    debugPrint('✅ EntityFactory.generateOBJ succeeded for CouponValidationModel');
                    data = obj;
                  }
                } catch (e) {
                  debugPrint('❌ Failed to create CouponValidationModel: $e');
                  // Try direct fromJson as fallback
                  try {
                    data = CouponValidationModel.fromJson(modelMap) as T?;
                    debugPrint('✅ Created CouponValidationModel using direct fromJson (fallback)');
                  } catch (e2) {
                    debugPrint('❌ Failed to create CouponValidationModel with direct fromJson (fallback): $e2');
                    data = null;
                  }
                }
              } else if (map[AppConstant.data] is String) {
                final dataString = map[AppConstant.data] as String;
                debugPrint('📋 Data is String: "$dataString"');
                // For PrivacyAndPolicyModel, if data is empty string, still create the model
                if (T.toString().contains("PrivacyAndPolicyModel")) {
                  debugPrint('📋 PrivacyAndPolicyModel with String data (may be empty)');
                  final modelMap = Map<String, dynamic>.from(map);
                  // Ensure status exists
                  if (!modelMap.containsKey("status")) {
                    if (modelMap.containsKey("code")) {
                      final codeValue = modelMap["code"];
                      if (codeValue == 0) {
                        modelMap["status"] = 200;
                      } else {
                        modelMap["status"] = codeValue;
                      }
                    } else {
                      modelMap["status"] = 200;
                    }
                  }
                  try {
                    data = PrivacyAndPolicyModel.fromJson(modelMap) as T?;
                    debugPrint('✅ Created PrivacyAndPolicyModel with String data');
                  } catch (e) {
                    debugPrint('❌ Failed to create PrivacyAndPolicyModel: $e');
                    data = null;
                  }
                } else {
                  data = null;
                }
              } else if (map[AppConstant.data] is Map) {
                    // For models that extend BaseOneResponse and expect status field instead of code
                    // Check if T expects status field
                    if (T.toString().contains("AboutAppModel") ||
                        T.toString().contains("PrivacyAndPolicyModel") ||
                        T.toString().contains("EmployeeModel") ||
                        T.toString().contains("MyNewsModel") ||
                        T.toString().contains("MyOffersModel") ||
                        T.toString().contains("AdsModel") ||
                        T.toString().contains("MyServicesModel") ||
                        T.toString().contains("MyMessagesModel") ||
                        T.toString().contains("MySubscribtionsModel") ||
                        T.toString().contains("SubscribtionsModel") ||
                        T.toString().contains("MyInbodyModel") ||
                        T.toString().contains("ExerciseModel") ||
                        T.toString().contains("ExerciseCatModel") ||
                        T.toString().contains("ProductDetailModel")) {
                  // Convert code to status for these models
                  final modelMap = Map<String, dynamic>.from(map);
                  
                  // Always ensure status exists for these models
                  // If status exists, keep it. Otherwise, convert code to status
                  if (!modelMap.containsKey("status")) {
                    if (modelMap.containsKey("code")) {
                      // Convert code 0 to status 200 for success
                      final codeValue = modelMap["code"];
                      if (codeValue == 0) {
                        modelMap["status"] = 200;
                        debugPrint('✅ Converted code 0 to status 200 for ${T.toString()}');
                      } else {
                        modelMap["status"] = codeValue;
                        debugPrint('✅ Converted code $codeValue to status for ${T.toString()}');
                      }
                    } else {
                      // If neither status nor code exists, default to 200 for success
                      modelMap["status"] = 200;
                      debugPrint('⚠️ No status or code found, defaulting to status 200 for ${T.toString()}');
                    }
                  } else {
                    // If status exists, make sure it's 200 (not 0 or other values)
                    if (modelMap["status"] == 0) {
                      modelMap["status"] = 200;
                      debugPrint('✅ Converted status 0 to 200 for ${T.toString()}');
                    } else {
                      debugPrint('✅ Status already exists in map: ${modelMap["status"]}');
                    }
                  }
                  
                  debugPrint('🔧 Creating ${T.toString()} with modelMap: ${modelMap.keys}');
                  debugPrint('🔧 modelMap status: ${modelMap["status"]}, code: ${modelMap["code"]}');
                  if (modelMap["data"] != null) {
                    debugPrint('🔧 modelMap data type: ${modelMap["data"].runtimeType}');
                  } else {
                    debugPrint('⚠️ modelMap data is NULL!');
                  }
                  try {
                    final obj = EntityFactory.generateOBJ<T>(modelMap);
                    if (obj == null) {
                      debugPrint('⚠️⚠️⚠️ EntityFactory.generateOBJ returned NULL for ${T.toString()}');
                      debugPrint('⚠️ Trying to create ${T.toString()} manually...');
                      // If EntityFactory fails, try to create the object manually
                      if (T.toString().contains("EmployeeModel")) {
                        // EmployeeModel expects status, message, data
                        data = EmployeeModel.fromJson(modelMap) as T?;
                        debugPrint('✅ Created EmployeeModel manually');
                      } else if (T.toString().contains("PrivacyAndPolicyModel")) {
                        // PrivacyAndPolicyModel expects status, message, data
                        try {
                          data = PrivacyAndPolicyModel.fromJson(modelMap) as T?;
                          debugPrint('✅ Created PrivacyAndPolicyModel manually');
                        } catch (e2) {
                          debugPrint('❌ Failed to create PrivacyAndPolicyModel manually: $e2');
                          data = null;
                        }
                      } else if (T.toString().contains("AboutAppModel")) {
                        // AboutAppModel expects status, message, data
                        try {
                          data = AboutAppModel.fromJson(modelMap) as T?;
                          debugPrint('✅ Created AboutAppModel manually');
                        } catch (e2) {
                          debugPrint('❌ Failed to create AboutAppModel manually: $e2');
                          data = null;
                        }
                      }
                    } else {
                      debugPrint('✅ EntityFactory.generateOBJ succeeded for ${T.toString()}');
                      data = obj;
                    }
                  } catch (e) {
                    debugPrint('❌❌❌ Error in EntityFactory.generateOBJ: $e');
                    debugPrint('❌ Error type: ${e.runtimeType}');
                    // Try to create models manually if EntityFactory fails
                    if (T.toString().contains("EmployeeModel")) {
                      try {
                        data = EmployeeModel.fromJson(modelMap) as T?;
                        debugPrint('✅ Created EmployeeModel manually after error');
                      } catch (e2) {
                        debugPrint('❌ Failed to create EmployeeModel manually: $e2');
                        data = null;
                      }
                    } else if (T.toString().contains("PrivacyAndPolicyModel")) {
                      try {
                        data = PrivacyAndPolicyModel.fromJson(modelMap) as T?;
                        debugPrint('✅ Created PrivacyAndPolicyModel manually after error');
                      } catch (e2) {
                        debugPrint('❌ Failed to create PrivacyAndPolicyModel manually: $e2');
                        data = null;
                      }
                    } else if (T.toString().contains("AboutAppModel")) {
                      try {
                        data = AboutAppModel.fromJson(modelMap) as T?;
                        debugPrint('✅ Created AboutAppModel manually after error');
                      } catch (e2) {
                        debugPrint('❌ Failed to create AboutAppModel manually: $e2');
                        data = null;
                      }
                    } else {
                      data = null;
                    }
                  }
                } else {
                  debugPrint('🔧 Creating ${T.toString()} with data only');
                  final obj = EntityFactory.generateOBJ<T>(map[AppConstant.data]);
                  data = obj;
                }
              } else {
                final obj = EntityFactory.generateOBJ<T>(map[AppConstant.data]);
                data = obj;
              }
            }
          }
        }
        
        // Final check: If code is 400 with "no data" message, convert to 0 before creating BaseResponse
        final messageValue = message ?? "";
        if (code == 400 && (messageValue.contains("لا يوجد بيانات") || 
                           messageValue.contains("لا توجد") ||
                           messageValue.contains("No data") ||
                           messageValue.contains("تأكد من البيانات المدخلة") ||
                           messageValue.contains("تأكد من") ||
                           messageValue.trim().isEmpty)) {
          debugPrint('⚠️⚠️⚠️ FINAL CHECK: Code 400 with "no data" message - converting to code: 0');
          code = 0;
          debugPrint('✅✅✅ FINAL: Code converted to: $code');
        }
        
        final baseResponse = BaseResponse<T>(code, message, data);
        baseResponse.listData = listData;
        debugPrint('📋 BaseResponse created - code: ${baseResponse.code}, message: ${baseResponse.message}');
        debugPrint('📋 BaseResponse data is null: ${baseResponse.data == null}');
        debugPrint('📋 BaseResponse listData length: ${baseResponse.listData?.length ?? 0}');
        if (code == null) {
          debugPrint('⚠️⚠️⚠️ WARNING: code is NULL after parsing!');
        }
        return baseResponse;
      } catch (e) {
        debugPrint('❌ Parse error for URL: $url');
        debugPrint('❌ Error type: ${e.runtimeType}');
        debugPrint('❌ Error details: $e');
        debugPrint('❌ Response data that failed to parse: ${response.data}');
        
        // Return a safe error response without accessing uninitialized map
        String errorMessage = "خطأ في تحليل البيانات من الخادم";
        if (e is FormatException) {
          errorMessage = "تنسيق البيانات غير صحيح من الخادم. قد يكون الخادم يعيد بيانات غير صحيحة";
        } else if (e.toString().contains("Unexpected end of input")) {
          errorMessage = "الخادم لم يعد ببيانات كاملة. قد يكون هناك مشكلة في الخادم";
        } else if (e.toString().contains("is not a subtype of type 'Map<String, dynamic>'")) {
          // Backend returned string instead of object (e.g., "NOT_FOUND")
          errorMessage = "الخادم يعيد بيانات بتنسيق خاطئ. يرجى التواصل مع فريق الباك إند";
        }
        return BaseResponse(ErrorStatus.pARSEERROR, errorMessage, null);
      }
    } catch (e) {
      debugPrint('❌❌ Request failed completely for URL: $url');
      debugPrint('❌❌ Error type: ${e.runtimeType}');
      debugPrint('❌❌ Error details: $e');
      // Re-throw to be handled by the caller's onError handler
      rethrow;
    }
  }

  Options _setOptions(String method, Options options) {
    options.method = method;
    // Note: Timeout is set in BaseOptions, not in Options
    // Options doesn't have connectTimeout, receiveTimeout, or sendTimeout properties
    return options;
  }

  _cancelLog(dynamic e, String url) {
    if (e is DioException && CancelToken.isCancel(e)) {
      Log.i("Cancel network request：$url");
    }
  }

  _onError(int code, String msg, Function(int code, String msg) onError) {
    if (code == 401) {
      // Utils.showToast(
      //   message: S.current.logoutSuccess,
      // );
      //    AppSharedPreferences().clearPref();
      // common_utils.showToastMessage("you Should Log In First");
      // GoRoute(
      //   path: RouterPathsConstant.moveToLogin,
      //   pageBuilder: (context, state) => MaterialPage(
      //     key: state.pageKey,
      //     child: BlocProvider(
      //       create: (context) => getIt<LoginCubit>(),
      //       child: const LoginScreen(),
      //     ),
      //   ),
      // );
      // context.go(RouterPathsConstant.moveToOpening);
    }
    //Logo.e("Interface request exception code:$code message:$msg");
    onError(code, msg);
  }

  //Request type
  String _getMethod(Method method) {
    String netMethod;
    switch (method) {
      case Method.get:
        netMethod = "GET";
        break;
      case Method.post:
        netMethod = "POST";
        break;
      case Method.put:
        netMethod = "PUT";
        break;
      case Method.delete:
        netMethod = "DELETE";
        break;
    }
    return netMethod;
  }
}

Map<String, dynamic> parseData(String data) {
  return json.decode(data);
}

enum Method {
  get,
  post,
  put,
  delete,
}
