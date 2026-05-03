import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';

class AuthProvider with ChangeNotifier {
  final AuthController _authController = AuthController();

  // State variables
  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _currentUserId;
  String? _currentUserEmail;
  String? _userRole = 'user';
  String? _errorMessage;

  // Getters
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String? get currentUserId => _currentUserId;
  String? get currentUserEmail => _currentUserEmail;
  String? get userRole => _userRole;
  String? get errorMessage => _errorMessage;

  /// Initialize AuthProvider
  Future<void> initialize() async {
    debugPrint('🔄 AuthProvider.initialize() called');
    await _authController.initialize();
    await checkAuthStatus();
    debugPrint('✅ AuthProvider initialized - isLoggedIn: $_isLoggedIn, userRole: $_userRole');
  }

  /// Check current authentication status
  Future<void> checkAuthStatus() async {
    debugPrint('🔍 Checking auth status...');
    _isLoggedIn = await _authController.isLoggedIn();
    debugPrint('Auth status check result - isLoggedIn: $_isLoggedIn');
    
    if (_isLoggedIn) {
      _currentUserId = _authController.getCurrentUserId();
      _currentUserEmail = _authController.getCurrentUserEmail();
      debugPrint('User found - ID: $_currentUserId, Email: $_currentUserEmail');
      
      if (_currentUserId != null) {
        var details = await _authController.getUserDetails(_currentUserId!);
        if (details == null) {
          debugPrint('No user details found, creating profile...');
          await _authController.ensureUserProfile(
            userId: _currentUserId!,
            email: _currentUserEmail,
            fullName: _currentUserEmail?.split('@').first,
          );
          details = await _authController.getUserDetails(_currentUserId!);
        }
        if (details != null && details['role'] != null) {
          _userRole = details['role'];
          debugPrint('User role set to: $_userRole');
        }
      }
    }
    notifyListeners();
  }

  /// Sign up with email and password
  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authController.signUp(
        email: email,
        password: password,
        fullName: fullName,
      );

      if (result['success']) {
        _isLoggedIn = true;
        _currentUserId = result['userId'];
        _currentUserEmail = email;
        
        final details = await _authController.getUserDetails(_currentUserId!);
        if (details != null && details['role'] != null) {
          _userRole = details['role'];
        }
        
        _errorMessage = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['error'] ?? 'Sign up failed';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'An error occurred: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Login with email and password
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authController.login(
        email: email,
        password: password,
      );

      if (result['success']) {
        _isLoggedIn = true;
        _currentUserId = result['userId'];
        _currentUserEmail = email;
        _userRole = 'user'; // Default role
        
        // Fetch user details and role
        final details = await _authController.getUserDetails(_currentUserId!);
        if (details != null && details['role'] != null) {
          _userRole = details['role'];
        }
        
        _errorMessage = null;
        _isLoading = false;
        notifyListeners();
        
        debugPrint('✅ Login successful - User: $_currentUserEmail, Role: $_userRole, IsLoggedIn: $_isLoggedIn');
        return true;
      } else {
        _errorMessage = result['error'] ?? 'Login failed';
        _isLoading = false;
        notifyListeners();
        debugPrint('❌ Login failed: ${result['error']}');
        return false;
      }
    } catch (e) {
      _errorMessage = 'An error occurred: $e';
      _isLoading = false;
      notifyListeners();
      debugPrint('❌ Login error: $e');
      return false;
    }
  }

  /// Sign in with Google
  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authController.signInWithGoogle();

      if (result['success']) {
        _isLoggedIn = true;
        _currentUserId = result['userId'];
        _currentUserEmail = result['email'];
        
        final details = await _authController.getUserDetails(_currentUserId!);
        if (details != null && details['role'] != null) {
          _userRole = details['role'];
        } else {
          // If google sign in is new, they might not have a profile yet in users table
          // that logic needs to be handled either in GoogleSignInService or here
          // For now default to user
          _userRole = 'user';
        }
        
        _errorMessage = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['error'] ?? 'Google sign in failed';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'An error occurred: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Sign out
  Future<bool> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _authController.signOut();
      if (result) {
        _isLoggedIn = false;
        _currentUserId = null;
        _currentUserEmail = null;
        _userRole = 'user';
        _errorMessage = null;
      }
      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _errorMessage = 'Sign out failed: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Forgot password
  Future<bool> forgotPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authController.forgotPassword(email);

      if (result['success']) {
        _errorMessage = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['error'] ?? 'Request failed';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'An error occurred: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Mock Login for development/testing
  Future<void> loginMock(String role) async {
    _isLoading = true;
    notifyListeners();
    
    await Future.delayed(const Duration(seconds: 1));
    
    _isLoggedIn = true;
    _currentUserId = 'mock-user-id';
    _currentUserEmail = 'dev@example.com';
    _userRole = role;
    
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

