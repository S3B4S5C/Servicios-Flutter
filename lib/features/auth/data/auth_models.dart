enum UserRole { admin, trabajador, cliente }

UserRole userRoleFromString(String role) {
  switch (role) {
    case 'admin':
      return UserRole.admin;
    case 'trabajador':
      return UserRole.trabajador;
    case 'cliente':
    default:
      return UserRole.cliente;
  }
}

String userRoleToString(UserRole role) {
  switch (role) {
    case UserRole.admin:
      return 'admin';
    case UserRole.trabajador:
      return 'trabajador';
    case UserRole.cliente:
      return 'cliente';
  }
}

class Usuario {
  final int id;
  final String nombre;
  final String apellido;
  final String email;
  final String username;
  final String celular;
  final bool isActive;
  final bool isStaff;
  final String role;

  Usuario({
    required this.id,
    required this.nombre,
    required this.apellido,
    required this.email,
    required this.username,
    required this.celular,
    required this.isActive,
    required this.isStaff,
    required this.role,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'] as int,
      nombre: json['nombre'] as String? ?? '',
      apellido: json['apellido'] as String? ?? '',
      email: json['email'] as String? ?? '',
      username: json['username'] as String? ?? '',
      celular: json['celular'] as String? ?? '',
      isActive: json['is_active'] as bool? ?? true,
      isStaff: json['is_staff'] as bool? ?? false,
      role: json['role']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'apellido': apellido,
      'email': email,
      'username': username,
      'celular': celular,
      'is_active': isActive,
      'is_staff': isStaff,
      'role': role,
    };
  }
}

class LoginResponse {
  final String access;
  final String refresh;
  final UserRole role;
  final Usuario user;

  LoginResponse({
    required this.access,
    required this.refresh,
    required this.role,
    required this.user,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    final roleStr = json['role']?.toString()
        ?? (json['user']?['role']?.toString() ?? 'cliente');

    return LoginResponse(
      access: json['access'] as String,
      refresh: json['refresh'] as String,
      role: userRoleFromString(roleStr),
      user: Usuario.fromJson(json['user'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access': access,
      'refresh': refresh,
      'role': userRoleToString(role),
      'user': user.toJson(),
    };
  }
}
