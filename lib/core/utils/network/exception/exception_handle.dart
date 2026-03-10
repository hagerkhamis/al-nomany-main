import 'dart:io';

import 'package:dio/dio.dart';

import 'error_status.dart';

class ExceptionHandle {
  static String globalError = "Some Thing Wrong Happened...";

  static NetError handleException(dynamic error) {
    if (error is DioException) {
      // Log the error for debugging
      print('DioException Type: ${error.type}');
      print('DioException Message: ${error.message}');
      print('DioException Response: ${error.response?.data}');
      print('DioException Status Code: ${error.response?.statusCode}');
      
      if (error.type == DioExceptionType.unknown ||
          error.type == DioExceptionType.badResponse) {
        dynamic e = error.error;

        ///网络异常 - Network exception
        if (e is SocketException) {
          print('SocketException: ${e.message}');
          return NetError(ErrorStatus.sOCKETERROR, "لا يمكن الاتصال بالخادم. تحقق من اتصال الإنترنت");
        }

        ///服务器异常 - Server exception
        if (e is HttpException) {
          print('HttpException: ${e.message}');
          return NetError(ErrorStatus.sERVERERROR, "خطأ في الخادم. يرجى المحاولة لاحقاً");
        }
        
        // Check if response is null (server not responding)
        if (error.response == null) {
          print('Response is null - Server may be down or unreachable');
          return NetError(ErrorStatus.sOCKETERROR, "الخادم غير متاح. تحقق من اتصال الإنترنت");
        }
        
        // Check status code
        if (error.response?.statusCode != null) {
          int statusCode = error.response!.statusCode!;
          if (statusCode >= 500) {
            return NetError(ErrorStatus.sERVERERROR, "خطأ في الخادم (${statusCode})");
          } else if (statusCode == 404) {
            return NetError(ErrorStatus.notFound, "الصفحة غير موجودة");
          } else if (statusCode == 403) {
            return NetError(ErrorStatus.fORBIDDEN, "غير مصرح بالوصول");
          }
        }
        
        //默认返回网络异常 - Default network error
        return NetError(ErrorStatus.nETWORKERROR, "خطأ في الاتصال بالشبكة");

        ///各种超时 - Timeout errors
      } else if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        print('Timeout error: ${error.type}');
        return NetError(ErrorStatus.tIMEOUTERROR, "انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى");

        ///取消请求操作 - Cancel request
      } else if (error.type == DioExceptionType.cancel) {
        return NetError(ErrorStatus.cACCELERATOR, "");

        //其他异常 - Other exceptions
      } else {
        print('Unknown DioException type: ${error.type}');
        return NetError(ErrorStatus.uNKNOWNERROR, globalError);
      }
    } else {
      print('Non-DioException error: $error');
      return NetError(ErrorStatus.uNKNOWNERROR, globalError);
    }
  }
}

class NetError {
  int code;
  String msg;

  NetError(this.code, this.msg);
}
