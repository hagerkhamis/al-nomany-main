import '../constants.dart';
import 'entity_factory.dart';

///Basic classes for data analysis
class BaseResponse<T> {
  int? code;
  String? message;
  T? data;
  List<T>? listData = [];

  BaseResponse(this.code, this.message, this.data);

  BaseResponse.fromJson(Map<String, dynamic> json) {
    code = json[AppConstant.code];
    message = json[AppConstant.message];
    // Debug: Check if code is being read correctly
    if (code == null) {
      print('⚠️ BaseResponse: code is null! Available keys: ${json.keys}');
    } else {
      print('✅ BaseResponse: code = $code, message = $message');
    }
    if (json.containsKey(AppConstant.data)) {
      if (json[AppConstant.data] is List) {
        for (var item in (json[AppConstant.data] as List)) {
          if (T.toString() == "String") {
            listData!.add(item.toString() as T);
          } else {
            listData!.add(EntityFactory.generateOBJ<T>(item) as T);
          }
        }
      } else {
        if (T.toString() == "String") {
          data = json[AppConstant.data].toString() as T;
        } else if (T.toString() == "Map<dynamic, dynamic>") {
          data = json[AppConstant.data] as T;
        } else {
          // Handle case where data is a string (like "NOT_FOUND") instead of an object
          if (json[AppConstant.data] is String) {
            // If backend returns string instead of object, set data to null
            // This indicates the resource was not found
            data = null;
          } else if (json[AppConstant.data] is Map) {
            data = EntityFactory.generateOBJ(json[AppConstant.data]);
          } else {
            // For other types, try to generate object
            data = EntityFactory.generateOBJ(json[AppConstant.data]);
          }
        }
      }
    }
  }
}
