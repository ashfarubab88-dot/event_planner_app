import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  
  factory AuthService() {
    return _instance;
  }
  
  AuthService._internal();

  late SupabaseClient _client;
  late SharedPreferences _prefs;

  /// Initialize AuthService
  Future<void> initialize() async {
    _client = Supabase.instance.client;
    _prefs = await SharedPreferences.getInstance();
  }

  SupabaseClient get client => _client;

  // ============ AUTHENTICATION METHODS ============

  /// Sign up with email and password
  Future<Map<String, dynamic>> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      // Create auth user
      final AuthResponse response = await _client.auth.signUp(
        email: email,
        password: password,
      );

      if (response.user == null) {
        return {
          'success': false,
          'error': 'Sign up failed',
        };
      }

      // Create user profile in users table
      await _client.from('users').insert({
        'id': response.user!.id,
        'email': email,
        'full_name': fullName,
        'role': 'user',
        'is_active': true,
      });

      return {
        'success': true,
        'userId': response.user!.id,
        'message': 'Sign up successful',
      };
    } on AuthException catch (e) {
      return {
        'success': false,
        'error': e.message,
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'An error occurred: $e',
      };
    }
  }

  /// Login with email and password
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final AuthResponse response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        return {
          'success': false,
          'error': 'Login failed',
        };
      }

      final safeEmail = response.user!.email ?? email;
      final metadata = response.user!.userMetadata;
      String safeName = safeEmail.split('@').first;
      if (metadata is Map<String, dynamic>) {
        safeName = metadata['full_name']?.toString() ?? safeName;
      }
      await ensureUserProfile(
        userId: response.user!.id,
        email: safeEmail,
        fullName: safeName,
      );

      // Save session token
      await _saveSession(response.user!.id, response.session?.accessToken ?? '');

      return {
        'success': true,
        'userId': response.user!.id,
        'message': 'Login successful',
      };
    } on AuthException catch (e) {
      return {
        'success': false,
        'error': e.message,
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'An error occurred: $e',
      };
    }
  }

  /// Sign out
  Future<bool> signOut() async {
    try {
      await _client.auth.signOut();
      await _prefs.clear();
      return true;
    } catch (e) {
      debugPrint('Error signing out: $e');
      return false;
    }
  }

  /// Forgot password - send reset email
  Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
      return {
        'success': true,
        'message': 'Password reset email sent',
      };
    } on AuthException catch (e) {
      return {
        'success': false,
        'error': e.message,
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'An error occurred: $e',
      };
    }
  }

  // ============ SESSION MANAGEMENT ============

  /// Save session locally
  Future<void> _saveSession(String userId, String token) async {
    await _prefs.setString('user_id', userId);
    await _prefs.setString('auth_token', token);
    await _prefs.setString('last_login', DateTime.now().toIso8601String());
  }

  /// Get current user session
  Future<Map<String, dynamic>?> getCurrentSession() async {
    try {
      final session = _client.auth.currentSession;
      if (session == null) {
        return null;
      }

      return {
        'userId': session.user.id,
        'email': session.user.email,
        'token': session.accessToken,
      };
    } catch (e) {
      debugPrint('Error getting session: $e');
      return null;
    }
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    try {
      final session = _client.auth.currentSession;
      return session != null;
    } catch (e) {
      return false;
    }
  }

  /// Get current user ID
  String? getCurrentUserId() {
    try {
      return _client.auth.currentUser?.id;
    } catch (e) {
      return null;
    }
  }

  /// Get current user email
  String? getCurrentUserEmail() {
    try {
      return _client.auth.currentUser?.email;
    } catch (e) {
      return null;
    }
  }

  /// Get user details from users table
  Future<Map<String, dynamic>?> getUserDetails(String userId) async {
    try {
      final data = await _client
          .from('users')
          .select()
          .eq('id', userId)
          .single();
      return data;
    } catch (e) {
      debugPrint('Error fetching user details: $e');
      return null;
    }
  }

  /// Ensure a users table profile exists for an authenticated user
  Future<bool> ensureUserProfile({
    required String userId,
    String? email,
    String? fullName,
    String role = 'user',
  }) async {
    try {
      debugPrint('ensureUserProfile called for userId: $userId');
      final existingUser = await _client
          .from('users')
          .select()
          .eq('id', userId)
          .maybeSingle();
      if (existingUser != null) {
        debugPrint('User profile already exists for userId: $userId');
        return true;
      }

      debugPrint('Creating user profile for userId: $userId');
      final profile = <String, dynamic>{
        'id': userId,
        'role': role,
        'is_active': true,
      };
      if (email != null) profile['email'] = email;
      if (fullName != null) profile['full_name'] = fullName;

      await _client.from('users').insert(profile);
      debugPrint('User profile created successfully for userId: $userId');
      return true;
    } catch (e) {
      debugPrint('Error ensuring user profile: $e');
      return false;
    }
  }

  // ============ PASSWORD RESET ============

  /// Confirm password reset with token
  Future<Map<String, dynamic>> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      await _client.auth.exchangeCodeForSession(token);
      await _client.auth.updateUser(
        UserAttributes(password: newPassword),
      );

      return {
        'success': true,
        'message': 'Password reset successful',
      };
    } on AuthException catch (e) {
      return {
        'success': false,
        'error': e.message,
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'An error occurred: $e',
      };
    }
  }
}
