import 'package:dio/dio.dart';
import 'dio_provider.dart';

class ApiClient {
  final Dio _dio = DioProvider.dio;

  Future<Response> post(
    String endpoint, {
    dynamic data,
  }) async {
    return await _dio.post(
      endpoint,
      data: data,
    );
  }

  Future<Response> get(
    String endpoint,
  ) async {
    return await _dio.get(endpoint);
  }
}