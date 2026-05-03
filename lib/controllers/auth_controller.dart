import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';
import '../services/google_sign_in_service.dart';

class AuthController {
  static final AuthController _instance = AuthController._internal();

  factory AuthController() {
    return _instance;
  }

  AuthController._internal();

  late AuthService _authService;
  late GoogleSignInService _googleSignInService;

  /// Initialize controller
  Future<void> initialize() async {
    _authService = AuthService();
    await _authService.initialize();
    
    _googleSignInService = GoogleSignInService();
    try {
      await _googleSignInService.initialize();
    } catch (e) {
      debugPrint('Google Sign-In initialization skipped: $e');
    }
  }

  // ============ AUTHENTICATION METHODS ============

  /// Sign up with email and password
  Future<Map<String, dynamic>> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      // Validate inputs
      if (email.isEmpty || password.isEmpty || fullName.isEmpty) {
        return {
          'success': false,
          'error': 'All fields are required',
        };
      }

      if (password.length < 6) {
        return {
          'success': false,
          'error': 'Password must be at least 6 characters',
        };
      }

      // Call auth service
      return await _authService.signUp(
        email: email,
        password: password,
        fullName: fullName,
      );
    } catch (e) {
      return {
        'success': false,
        'error': 'Sign up failed: $e',
      };
    }
  }

  /// Login with email and password
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      if (email.isEmpty || password.isEmpty) {
        return {
          'success': false,
          'error': 'Email and password are required',
        };
      }

      return await _authService.login(
        email: email,
        password: password,
      );
    } catch (e) {
      return {
        'success': false,
        'error': 'Login failed: $e',
      };
    }
  }

  /// Sign in with Google
  Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      return await _googleSignInService.signInWithGoogle();
    } catch (e) {
      return {
        'success': false,
        'error': 'Google sign in failed: $e',
      };
    }
  }

  /// Sign out
  Future<bool> signOut() async {
    try {
      return await _authService.signOut();
    } catch (e) {
      debugPrint('Sign out error: $e');
      return false;
    }
  }

  /// Forgot password
  Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      if (email.isEmpty) {
        return {
          'success': false,
          'error': 'Email is required',
        };
      }

      return await _authService.forgotPassword(email);
    } catch (e) {
      return {
        'success': false,
        'error': 'Request failed: $e',
      };
    }
  }

  // ============ SESSION MANAGEMENT ============

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    return await _authService.isLoggedIn();
  }

  /// Get current user ID
  String? getCurrentUserId() {
    return _authService.getCurrentUserId();
  }

  /// Get current user email
  String? getCurrentUserEmail() {
    return _authService.getCurrentUserEmail();
  }

  /// Get user details
  Future<Map<String, dynamic>?> getUserDetails(String userId) async {
    return await _authService.getUserDetails(userId);
  }

  /// Ensure a profile exists in the users table for an authenticated user
  Future<bool> ensureUserProfile({
    required String userId,
    String? email,
    String? fullName,
    String role = 'user',
  }) async {
    return await _authService.ensureUserProfile(
      userId: userId,
      email: email,
      fullName: fullName,
      role: role,
    );
  }

  /// Get current session
  Future<Map<String, dynamic>?> getCurrentSession() async {
    return await _authService.getCurrentSession();
  }
}

