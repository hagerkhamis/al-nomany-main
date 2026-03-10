import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:gyms/core/utils/network/api/network_api.dart';
import 'package:gyms/core/utils/network/network_utils.dart';
import '../models/class_model.dart';
import 'package:flutter/foundation.dart';

typedef ClassesResponse = Either<String, List<GymClass>>;

abstract class ClassesRemoteDataSource {
  Future<ClassesResponse> fetchClasses(String branchId, String classType);
}

class ClassesRemoteDataSourceImpl implements ClassesRemoteDataSource {
  @override
  Future<ClassesResponse> fetchClasses(String branchId, String classType) async {
    final completer = Completer<ClassesResponse>();

    try {
      final body = {
        "branch_id": branchId,
        "class_type": classType,
      };

      DioUtils.instance.requestDataFuture<ClassModel>(
        Method.post,
        NewApi.getClasses,
        NewApi.baseUrl,
        params: body,
        options: Options(contentType: Headers.formUrlEncodedContentType),
        onSuccess: (data) {
          if (data.status == 200) {
            completer.complete(Right(data.data as List<GymClass>? ?? []));
          } else {
            completer.complete(Left(data.message ?? "Error fetching classes"));
          }
        },
        onError: (code, msg) {
          completer.complete(Left(msg));
        },
      );
    } catch (e) {
      completer.complete(Left(e.toString()));
    }

    return completer.future;
  }
}
