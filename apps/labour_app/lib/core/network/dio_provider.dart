import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'api_constants.dart';

class DioProvider {
  DioProvider._();

  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      headers: {
        "Content-Type": "application/json",
      },
    ),
  )..interceptors.addAll([
      if (kDebugMode)
        LogInterceptor(
          request: true,
          requestBody: false,
          responseBody: false,
          error: true,
        ),
    ]);
}
