import 'package:dio/dio.dart';
import 'package:servicios_ya/core/storage/secure_storage.dart';

class AuthInterceptor extends Interceptor {
  bool _isAuthPath(String path) {
    return path.contains('/api/auth/login/') ||
        path.contains('/api/auth/register/') ||
        path.contains('/api/auth/refresh/');
  }

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_isAuthPath(options.path)) {
      options.headers.remove('Authorization');
      handler.next(options);
      return;
    }

    final token = await AppSecureStorage.getAccessToken();

    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    } else {
      // Nos aseguramos de no dejar basura previa
      options.headers.remove('Authorization');
    }

    handler.next(options);
  }
}
