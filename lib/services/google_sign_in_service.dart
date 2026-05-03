import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class GoogleSignInService {
  static final GoogleSignInService _instance = GoogleSignInService._internal();
  
  factory GoogleSignInService() {
    return _instance;
  }
  
  GoogleSignInService._internal();

  GoogleSignIn? _googleSignIn;
  late SupabaseClient _supabaseClient;
  late SharedPreferences _prefs;
  bool _isAvailable = true;

  /// Initialize Google Sign-In
  Future<void> initialize() async {
    _isAvailable = true;
    _supabaseClient = Supabase.instance.client;
    _prefs = await SharedPreferences.getInstance();

    if (kIsWeb) {
      debugPrint('Google sign in is disabled on web because no client ID is configured.');
      _isAvailable = false;
      return;
    }

    try {
      _googleSignIn = GoogleSignIn(scopes: [
        'email',
        'profile',
      ]);
    } catch (e) {
      debugPrint('GoogleSignIn initialization failed: $e');
      _isAvailable = false;
    }
  }

  /// Sign in with Google
  Future<Map<String, dynamic>> signInWithGoogle() async {
    if (!_isAvailable || _googleSignIn == null) {
      return {
        'success': false,
        'error': 'Google sign in is unavailable on this platform or missing web client configuration.',
      };
    }

    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn!.signIn();

      if (googleUser == null) {
        return {
          'success': false,
          'error': 'Google sign in was cancelled',
        };
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Sign in to Supabase with Google token
      final AuthResponse response = await _supabaseClient.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: googleAuth.idToken ?? '',
        accessToken: googleAuth.accessToken,
      );

      if (response.user == null) {
        return {
          'success': false,
          'error': 'Failed to authenticate with Supabase',
        };
      }

      // Check if user exists in users table
      final existingUser = await _supabaseClient
          .from('users')
          .select()
          .eq('id', response.user!.id)
          .maybeSingle();

      if (existingUser == null) {
        // Create new user profile
        await _supabaseClient.from('users').insert({
          'id': response.user!.id,
          'email': response.user!.email,
          'full_name': googleUser.displayName ?? 'User',
          'google_id': googleUser.id,
          'profile_picture_url': googleUser.photoUrl,
          'role': 'user',
          'is_active': true,
        });
      } else {
        // Update existing user profile with Google info
        await _supabaseClient.from('users').update({
          'google_id': googleUser.id,
          'profile_picture_url': googleUser.photoUrl,
        }).eq('id', response.user!.id);
      }

      // Save session
      await _saveSession(
        response.user!.id,
        response.session?.accessToken ?? '',
        googleUser.displayName ?? '',
      );

      return {
        'success': true,
        'userId': response.user!.id,
        'email': response.user!.email,
        'displayName': googleUser.displayName,
        'photoUrl': googleUser.photoUrl,
        'message': 'Google sign in successful',
      };
    } catch (e) {
      debugPrint('Error signing in with Google: $e');
      return {
        'success': false,
        'error': 'Google sign in failed: $e',
      };
    }
  }

  /// Sign out from Google and Supabase
  Future<bool> signOut() async {
    try {
      if (_googleSignIn != null) {
        await _googleSignIn!.signOut();
      }
      await _supabaseClient.auth.signOut();
      await _prefs.clear();
      return true;
    } catch (e) {
      debugPrint('Error signing out: $e');
      return false;
    }
  }

  /// Get current signed-in user
  GoogleSignInAccount? get currentUser => _googleSignIn?.currentUser;

  /// Check if user is signed in
  Future<bool> isSignedIn() async {
    if (_googleSignIn == null) {
      return false;
    }
    final isSignedIn = await _googleSignIn!.isSignedIn();
    return isSignedIn;
  }

  /// Save session locally
  Future<void> _saveSession(String userId, String token, String displayName) async {
    await _prefs.setString('user_id', userId);
    await _prefs.setString('auth_token', token);
    await _prefs.setString('user_name', displayName);
    await _prefs.setString('last_login', DateTime.now().toIso8601String());
    await _prefs.setString('login_method', 'google');
  }

  /// Get user profile picture URL
  String? getProfilePictureUrl() {
    return currentUser?.photoUrl;
  }

  /// Get user email
  String? getUserEmail() {
    return currentUser?.email;
  }

  /// Get user display name
  String? getUserDisplayName() {
    return currentUser?.displayName;
  }
}
