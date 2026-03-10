import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:sprintf/sprintf.dart';

import '../log_utils.dart';
import 'exception/error_status.dart';

///Header management interceptor
class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // ignore: todo
    // TODO: add header to each request {
    //  options.headers["Authorization"] = " $value"
    //  }
    options.headers["Accept"] = "application/json";
    // options.headers["authorization"] = "54|WEM0KwmG7Q1r9GPfMymksr5hlOAsmg3sbUqUS18O";
    super.onRequest(options, handler);
  }
}

///Log interceptor settings
class LoggingInterceptor extends Interceptor {
  DateTime? startTime;
  DateTime? endTime;

  @override
  onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    startTime = DateTime.now();
    Log.d("----------Request Start---------");
    Log.i(" path :${options.path}");

    ///print full path request
    if (options.queryParameters.isEmpty) {
      if (options.path.contains(options.baseUrl)) {
        Log.i("RequestUrl:${options.path}");
      } else {
        Log.i("RequestUrl:${options.baseUrl}${options.path}");
      }
    } else {
      ///If queryParameters is not empty, splice into a complete URl
      Log.i(
          "RequestUrl:${options.baseUrl}${options.path}?${Transformer.urlEncodeMap(options.queryParameters)}");
    }

    Log.w("RequestMethod:${options.method}");
    Log.w("RequestHeaders:${options.headers}");
    Log.w("RequestContentType:${options.contentType}");
    Log.w("RequestDataOptions:"
        "${options.data is FormData ? '${(options.data as FormData).fields}\n${(options.data as FormData).files}' : options.data.toString()}");
    
    // Additional logging for login requests
    if (options.path.contains("login_app")) {
      Log.d("🔐 LOGIN REQUEST DEBUG:");
      Log.d("🔐 Full URL: ${options.baseUrl}${options.path}");
      Log.d("🔐 Request Data Type: ${options.data.runtimeType}");
      Log.d("🔐 Request Data: ${options.data}");
      Log.d("🔐 Content-Type: ${options.contentType}");
      Log.d("🔐 Headers: ${options.headers}");
      Log.d("🔐 Method: ${options.method}");
      
      // Try to decode form data if it's a Map
      if (options.data is Map) {
        final dataMap = options.data as Map;
        Log.d("🔐 Data Map Keys: ${dataMap.keys.toList()}");
        Log.d("🔐 Data Map Values: ${dataMap.values.toList()}");
        dataMap.forEach((key, value) {
          Log.d("🔐   $key: ${value.toString().length > 20 ? '${value.toString().substring(0, 20)}...' : value}");
        });
      }
    }
    
    return super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    endTime = DateTime.now();
    //Request duration
    int duration = endTime!.difference(startTime!).inMilliseconds;
    Log.i("----------End Request $duration millisecond---------");
    Log.d("📥 LoggingInterceptor: Received response for ${response.requestOptions.path}");
    Log.d("📥 Response status code: ${response.statusCode}");
    Log.d("📥 Response data type: ${response.data.runtimeType}");
    if (response.data != null) {
      String dataStr = response.data.toString();
      int previewLength = dataStr.length > 200 ? 200 : dataStr.length;
      Log.d("📥 Response data preview: ${dataStr.substring(0, previewLength)}");
    }
    super.onResponse(response, handler);
  }
}

//parsing data
class AdapterInterceptor extends Interceptor {
  static const String mSG = "msg";
  static const String sLASH = "\"";
  static const String mESSAGE = "message";
  static const String eRROR = "validateError";

  static const String dEFAULT = "\"NOT_FOUND\"";
  static const String notFound = "Some Thing Wrong Happened";

  static const String fAILUREFORMAT = "{\"code\":%d,\"message\":\"%s\"}";
  static const String sUCCESSFORMAT =
      "{\"code\":0,\"data\":%s,\"message\":\"\"}";

  @override
  onResponse(Response response, ResponseInterceptorHandler handler) {
    Log.d("📥 AdapterInterceptor: Processing response for ${response.requestOptions.path}");
    Response mResponse = adapterData(response);
    Log.d("📥 AdapterInterceptor: Response processed, status: ${mResponse.statusCode}");
    return super.onResponse(mResponse, handler);
  }

  @override
  onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response != null) {
      adapterData(err.response!);
    }
    return super.onError(err, handler);
  }

  Response adapterData(Response response) {
    String result;
    
    // Handle response.data - it might be a Map or String
    Map<String, dynamic>? responseMap;
    if (response.data == null) {
      responseMap = null;
    } else if (response.data is Map) {
      responseMap = response.data as Map<String, dynamic>;
    } else {
      try {
        String content = response.data.toString().trim();
    if (content.isEmpty || content == "null") {
          responseMap = null;
        } else {
          responseMap = json.decode(content) as Map<String, dynamic>;
        }
      } catch (e) {
        Log.d("Failed to parse response.data: $e");
        responseMap = null;
      }
    }
    
    if (response.statusCode == ErrorStatus.sUCCESS) {
      // Check if response has error code in body (even if HTTP status is 200)
      if (responseMap != null && responseMap.containsKey("code")) {
        final codeValue = responseMap["code"];
        final codeInt = codeValue is int ? codeValue : (codeValue is String ? int.tryParse(codeValue) : null);
        
        // If code exists and is not 0 (success), treat as error
        if (codeInt != null && codeInt != 0) {
          String errMsg = notFound;
          if (responseMap.containsKey(mESSAGE) && responseMap[mESSAGE].toString().isNotEmpty) {
            errMsg = responseMap[mESSAGE].toString();
          } else if (responseMap.containsKey(mSG) && responseMap[mSG].toString().isNotEmpty) {
            errMsg = responseMap[mSG].toString();
          }
          Log.d("⚠️ AdapterInterceptor: HTTP 200 but code=$codeInt, treating as error: $errMsg");
          result = sprintf(fAILUREFORMAT, [codeInt, errMsg]);
          response.statusCode = ErrorStatus.sUCCESS;
          Log.json(result);
          response.data = result;
          return response;
        }
      }
      
      // Check if response has "status" and "data" keys (new API format)
      if (responseMap != null && responseMap.containsKey("status") && responseMap.containsKey("data")) {
        // Keep the original response format with "status" instead of converting to "code"
        // This preserves the API's response format
        response.statusCode = ErrorStatus.sUCCESS;
        Log.d("✅ AdapterInterceptor: Keeping status format, status=${responseMap["status"]}");
        Log.json(json.encode(responseMap));
        response.data = json.encode(responseMap);
        return response;
      } else {
        // Old format or different structure - use original content
        String content = responseMap != null ? json.encode(responseMap) : dEFAULT;
      if (content.isEmpty || content == "null") {
        content = dEFAULT;
      }
      result = sprintf(sUCCESSFORMAT, [content]);
      response.statusCode = ErrorStatus.sUCCESS;
      }
    } else if (response.statusCode == ErrorStatus.notToken) {
      result = sprintf(fAILUREFORMAT, [response.statusCode, "No Token"]);
      response.statusCode = ErrorStatus.sUCCESS;
    } else {
      String errMsg = notFound;
      try {
        if (responseMap != null) {
          if (responseMap.containsKey(mESSAGE) && responseMap[mESSAGE].toString().isNotEmpty) {
             errMsg = responseMap[mESSAGE].toString();
          } else if (responseMap.containsKey(mSG) && responseMap[mSG].toString().isNotEmpty) {
             errMsg = responseMap[mSG].toString();
          }
        }
      } catch (e) {
        // If parsing fails, use default error message
        Log.d("Failed to parse error message: $e");
      }
      result = sprintf(fAILUREFORMAT, [response.statusCode ?? ErrorStatus.uNKNOWNERROR, errMsg]);
      response.statusCode = ErrorStatus.sUCCESS;
    }
    if (response.statusCode == ErrorStatus.sUCCESS) {
      Log.d("ResponseCode:${response.statusCode}");
      try {
        Log.d("response:${jsonDecode(result)}");
      } catch (e) {
        Log.d("response:$result");
      }
    } else {
      //Logo.e("ResponseCode:${response.statusCode}");
      try {
        Log.d("response:${jsonDecode(result)}");
      } catch (e) {
        Log.d("response:$result");
      }
    }
    Log.json(result);
    response.data = result;
    return response;
  }
}
