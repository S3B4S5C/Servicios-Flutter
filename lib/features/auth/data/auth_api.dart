import 'package:dio/dio.dart';
import 'package:servicios_ya/core/network/api_client.dart';

class AuthApi {
  final Dio _dio = ApiClient().dio;

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final res = await _dio.post(
      '/api/auth/login/',
      data: {
        'email': email,
        'password': password,
      },
    );
    print("User");
    print(res.data);
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> register({
    required String nombre,
    required String apellido,
    required String email,
    required String username,
    required String celular,
    required String password,
  }) async {
    final res = await _dio.post(
      '/api/auth/register/',
      data: {
        'nombre': nombre,
        'apellido': apellido,
        'email': email,
        'username': username,
        'celular': celular,
        'password': password,
      },
    );
    return res.data as Map<String, dynamic>;
  }
}
