/// User — returned by `/api/auth/*` and `/api/users/me`.
class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    required this.name,
  });

  final String id;
  final String email;
  final String name;

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: j['id'] as String,
        email: j['email'] as String,
        name: j['name'] as String,
      );

  Map<String, dynamic> toJson() =>
      {'id': id, 'email': email, 'name': name};
}

/// AuthResponse — `{ access_token, token_type, user }`
class AuthResponse {
  const AuthResponse({required this.token, required this.user});
  final String token;
  final AppUser user;

  factory AuthResponse.fromJson(Map<String, dynamic> j) => AuthResponse(
        token: j['access_token'] as String,
        user: AppUser.fromJson(j['user'] as Map<String, dynamic>),
      );
}
