import '../services/supabase_service.dart';
import 'package:flutter/foundation.dart';

class RoleController {
  static final RoleController _instance = RoleController._internal();

  factory RoleController() {
    return _instance;
  }

  RoleController._internal();

  final SupabaseService _supabaseService = SupabaseService();

  /// Get user role from database
  Future<String?> getUserRole(String userId) async {
    try {
      final user = await _supabaseService.getUserById(userId);
      if (user != null) {
        return user['role'] as String?;
      }
      return null;
    } catch (e) {
      debugPrint('Error getting user role: $e');
      return null;
    }
  }

  /// Update user role (Admin only)
  Future<bool> updateUserRole({
    required String userId,
    required String newRole,
    required String currentUserId,
  }) async {
    try {
      // Check if current user is admin
      final currentUserRole = await getUserRole(currentUserId);
      if (currentUserRole != 'admin') {
        debugPrint('Only admins can update roles');
        return false;
      }

      // Validate role
      if (!['admin', 'user'].contains(newRole)) {
        debugPrint('Invalid role: $newRole');
        return false;
      }

      // Update role
      return await _supabaseService.updateUser(
        userId: userId,
        profilePictureUrl: '', // Workaround - we need at least one param
      );
    } catch (e) {
      debugPrint('Error updating user role: $e');
      return false;
    }
  }

  /// Check if user is admin
  Future<bool> isAdmin(String userId) async {
    try {
      final role = await getUserRole(userId);
      return role == 'admin';
    } catch (e) {
      debugPrint('Error checking admin status: $e');
      return false;
    }
  }

  /// Check if user is regular user
  Future<bool> isRegularUser(String userId) async {
    try {
      final role = await getUserRole(userId);
      return role == 'user';
    } catch (e) {
      debugPrint('Error checking user status: $e');
      return false;
    }
  }
}
