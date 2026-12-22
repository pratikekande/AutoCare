class AuthUser {
  final String username;
  final String name;
  final String role; // 'ADMIN' | 'CUSTOMER'
  final bool mustChangePassword;

  const AuthUser({
    required this.username,
    required this.name,
    required this.role,
    required this.mustChangePassword,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        username: json['username'] as String? ?? '',
        name: json['name'] as String? ?? '',
        role: json['role'] as String? ?? '',
        mustChangePassword: json['mustChangePassword'] as bool? ?? false,
      );

  bool get isAdmin => role == 'ADMIN';
}

class LoginResult {
  final String token;
  final AuthUser user;

  const LoginResult({required this.token, required this.user});

  factory LoginResult.fromJson(Map<String, dynamic> json) => LoginResult(
        token: json['token'] as String,
        user: AuthUser.fromJson(json['user'] as Map<String, dynamic>),
      );
}
