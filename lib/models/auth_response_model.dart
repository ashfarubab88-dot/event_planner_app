class AuthResponse {
  final bool success;
  final String? message;
  final UserAuthData? user;
  final String? error;

  AuthResponse({
    required this.success,
    this.message,
    this.user,
    this.error,
  });
}

class UserAuthData {
  final String id;
  final String email;
  final String? googleId;

  UserAuthData({
    required this.id,
    required this.email,
    this.googleId,
  });
}
