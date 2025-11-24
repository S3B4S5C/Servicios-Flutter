import 'dart:convert';
import 'package:servicios_ya/core/storage/secure_storage.dart';
import 'package:servicios_ya/features/auth/data/auth_api.dart';
import 'package:servicios_ya/features/auth/data/auth_models.dart';

class AuthRepository {
  final AuthApi _api = AuthApi();

  Future<LoginResponse> login(String email, String password) async {
    final data = await _api.login(email: email, password: password);
    final loginResponse = LoginResponse.fromJson(data);

    await AppSecureStorage.saveTokens(
      loginResponse.access,
      loginResponse.refresh,
    );
    await AppSecureStorage.saveRole(
      userRoleToString(loginResponse.role),
    );
    await AppSecureStorage.saveUser(
      jsonEncode(loginResponse.user.toJson()),
    );

    return loginResponse;
  }

  Future<Usuario> register({
    required String nombre,
    required String apellido,
    required String email,
    required String username,
    required String celular,
    required String password,
  }) async {
    final data = await _api.register(
      nombre: nombre,
      apellido: apellido,
      email: email,
      username: username,
      celular: celular,
      password: password,
    );
    return Usuario.fromJson(data);
  }

  Future<void> logout() async {
    await AppSecureStorage.clear();
  }

  Future<LoginResponse?> getSavedSession() async {
    final access = await AppSecureStorage.getAccessToken();
    final refresh = await AppSecureStorage.getRefreshToken();
    final roleStr = await AppSecureStorage.getRole();
    final userStr = await AppSecureStorage.getUser();

    if (access == null ||
        refresh == null ||
        roleStr == null ||
        userStr == null) {
      return null;
    }

    final userJson =
        jsonDecode(userStr) as Map<String, dynamic>;

    return LoginResponse(
      access: access,
      refresh: refresh,
      role: userRoleFromString(roleStr),
      user: Usuario.fromJson(userJson),
    );
  }
}
