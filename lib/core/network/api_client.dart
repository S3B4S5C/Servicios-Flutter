import 'package:dio/dio.dart';
import 'package:servicios_ya/core/config/environment.dart';
import 'package:servicios_ya/core/network/auth_interceptor.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ApiClient {
  ApiClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: Environment.apiBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        contentType: 'application/json',
      ),
    );
    dio.interceptors.add(AuthInterceptor());
  }

  static final ApiClient _instance = ApiClient._internal();

  late final Dio dio;

  factory ApiClient() => _instance;

  final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});
}
