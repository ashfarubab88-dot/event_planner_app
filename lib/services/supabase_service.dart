import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();

  factory SupabaseService() {
    return _instance;
  }

  SupabaseService._internal();

  SupabaseClient get client => Supabase.instance.client;

  // ============ USER OPERATIONS ============

  /// Create a new user in users table
  Future<bool> createUser({
    required String id,
    required String email,
    required String fullName,
    String role = 'user',
    String? phoneNumber,
    String? googleId,
  }) async {
    try {
      await client.from('users').insert({
        'id': id,
        'email': email,
        'status': 'planned',
        'full_name': fullName,
        'phone_number': phoneNumber,
        'role': role,
        'google_id': googleId,
        'is_active': true,
      });
      return true;
    } catch (e) {
      debugPrint('Error creating user: $e');
      return false;
    }
  }

  /// Get user by ID
  Future<Map<String, dynamic>?> getUserById(String userId) async {
    try {
      final response = await client
          .from('users')
          .select()
          .eq('id', userId)
          .single();
      return response;
    } catch (e) {
      debugPrint('Error getting user: $e');
      return null;
    }
  }

  /// Get user by email
  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    try {
      final response = await client
          .from('users')
          .select()
          .eq('email', email)
          .single();
      return response;
    } catch (e) {
      debugPrint('Error getting user by email: $e');
      return null;
    }
  }

  /// Update user profile
  Future<bool> updateUser({
    required String userId,
    String? fullName,
    String? phoneNumber,
    String? profilePictureUrl,
  }) async {
    try {
      final updateData = <String, dynamic>{};
      if (fullName != null) updateData['full_name'] = fullName;
      if (phoneNumber != null) updateData['phone_number'] = phoneNumber;
      if (profilePictureUrl != null) updateData['profile_picture_url'] = profilePictureUrl;
      updateData['updated_at'] = DateTime.now().toIso8601String();

      await client.from('users').update(updateData).eq('id', userId);
      return true;
    } catch (e) {
      debugPrint('Error updating user: $e');
      return false;
    }
  }

  // ============ EVENT OPERATIONS ============

  /// Create a new event
  Future<bool> createEvent({
    required String userId,
    required String eventName,
    required DateTime startDate,
    required DateTime endDate,
    String? eventDescription,
    String? eventType,
    String? location,
    double? budget,
    int? estimatedGuests,
    String? imagePath,
    String status = 'planned',
  }) async {
    try {
      // Ensure user profile exists before creating event
      final userExists = await getUserById(userId);
      if (userExists == null) {
        debugPrint('User profile not found, creating one for userId: $userId');
        // Try to get user info from auth
        final authUser = client.auth.currentUser;
        if (authUser != null) {
          await createUser(
            id: userId,
            email: authUser.email ?? '',
            fullName: authUser.userMetadata?['full_name'] ?? authUser.email?.split('@').first ?? 'User',
          );
        } else {
          debugPrint('Cannot create user profile: no auth user found');
          return false;
        }
      }

      // Upload image if provided
      String? imageUrl;
      if (imagePath != null && imagePath.isNotEmpty) {
        imageUrl = await uploadEventImage(
          eventId: 'temp-${DateTime.now().millisecondsSinceEpoch}',
          filePath: imagePath,
          mimeType: 'image/jpeg',
        );
      }

      await client.from('events').insert({
        'created_by': userId,
        'title': eventName,
        'description': eventDescription,
        'date': startDate.toIso8601String().split('T').first,
        'location': location,
        'status': status,
        'image_url': imageUrl,
      });
      return true;
    } catch (e) {
      debugPrint('Error creating event: $e');
      return false;
    }
  }

  /// Create a new event with specific status
  Future<bool> createEventWithStatus({
    required String userId,
    required String eventName,
    required DateTime startDate,
    required DateTime endDate,
    String? eventDescription,
    String? eventType,
    String? location,
    double? budget,
    int? estimatedGuests,
    String? imagePath,
    required String status,
  }) async {
    try {
      // Ensure user profile exists before creating event
      final userExists = await getUserById(userId);
      if (userExists == null) {
        debugPrint('User profile not found, creating one for userId: $userId');
        // Try to get user info from auth
        final authUser = client.auth.currentUser;
        if (authUser != null) {
          await createUser(
            id: userId,
            email: authUser.email ?? '',
            fullName: authUser.userMetadata?['full_name'] ?? authUser.email?.split('@').first ?? 'User',
          );
        } else {
          debugPrint('Cannot create user profile: no auth user found');
          return false;
        }
      }

      // Upload image if provided
      String? imageUrl;
      if (imagePath != null && imagePath.isNotEmpty) {
        imageUrl = await uploadEventImage(
          eventId: 'temp-${DateTime.now().millisecondsSinceEpoch}',
          filePath: imagePath,
          mimeType: 'image/jpeg',
        );
      }

      await client.from('events').insert({
        'created_by': userId,
        'title': eventName,
        'description': eventDescription,
        'date': startDate.toIso8601String().split('T').first,
        'location': location,
        'status': status, // Use the provided status instead of hardcoded 'planned'
        'image_url': imageUrl,
      });
      return true;
    } catch (e) {
      debugPrint('Error creating event with status: $e');
      return false;
    }
  }

  /// Get all events for a user
  Future<List<Map<String, dynamic>>> getUserEvents(String userId) async {
    try {
      final response = await client
          .from('events')
          .select()
          .eq('created_by', userId)
          .order('date', ascending: false);
      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      debugPrint('Error getting user events: $e');
      return [];
    }
  }

  /// Get all events (for regular users to view)
  Future<List<Map<String, dynamic>>> getAllEvents() async {
    try {
      final response = await client
          .from('events')
          .select()
          .order('date', ascending: false);
      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      debugPrint('Error getting all events: $e');
      return [];
    }
  }

  /// Get events by status (planned, ongoing, completed, cancelled)
  Future<List<Map<String, dynamic>>> getEventsByStatus(String status) async {
    try {
      final response = await client
          .from('events')
          .select('*')
          .eq('status', status)
          .order('date', ascending: false);
      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      debugPrint('Error getting events by status: $e');
      return [];
    }
  }

  /// Get event by ID
  Future<Map<String, dynamic>?> getEventById(String eventId) async {
    try {
      final response = await client
          .from('events')
          .select()
          .eq('id', eventId)
          .single();
      return response;
    } catch (e) {
      debugPrint('Error getting event: $e');
      return null;
    }
  }

  /// Update event
  Future<bool> updateEvent({
    required String eventId,
    String? eventName,
    String? eventDescription,
    DateTime? startDate,
    DateTime? endDate,
    String? location,
    double? budget,
    int? estimatedGuests,
    String? status,
  }) async {
    try {
      final updateData = <String, dynamic>{};
      if (eventName != null) updateData['title'] = eventName;
      if (eventDescription != null) updateData['description'] = eventDescription;
      if (startDate != null) updateData['date'] = startDate.toIso8601String().split('T').first;
      if (location != null) updateData['location'] = location;
      if (status != null) updateData['status'] = status;
      updateData['updated_at'] = DateTime.now().toIso8601String();

      await client.from('events').update(updateData).eq('id', eventId);
      return true;
    } catch (e) {
      debugPrint('Error updating event: $e');
      return false;
    }
  }

  /// Delete event
  Future<bool> deleteEvent(String eventId) async {
    try {
      await client.from('events').delete().eq('id', eventId);
      return true;
    } catch (e) {
      debugPrint('Error deleting event: $e');
      return false;
    }
  }

  // ============ AI SUGGESTIONS ============

  /// Save AI suggestion
  Future<bool> saveAISuggestion({
    required String eventId,
    required String suggestionType,
    required String suggestionText,
    String aiProvider = 'openai',
  }) async {
    try {
      await client.from('ai_suggestions').insert({
        'event_id': eventId,
        'suggestion_type': suggestionType,
        'suggestion_text': suggestionText,
        'ai_provider': aiProvider,
      });
      return true;
    } catch (e) {
      debugPrint('Error saving AI suggestion: $e');
      return false;
    }
  }

  /// Get AI suggestions for event
  Future<List<Map<String, dynamic>>> getAISuggestions(String eventId) async {
    try {
      final response = await client
          .from('ai_suggestions')
          .select()
          .eq('event_id', eventId)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      debugPrint('Error getting AI suggestions: $e');
      return [];
    }
  }

  // ============ IMAGE STORAGE ============

  /// Upload event image to Supabase Storage
  /// For web: uses temporary image URL
  /// For mobile: uploads to Supabase Storage
  Future<String?> uploadEventImage({
    required String eventId,
    required String filePath,
    required String mimeType,
  }) async {
    try {
      // For now, return the file path as-is (for web preview)
      // In production, this should handle actual file uploads
      debugPrint('Image path: $filePath');
      return filePath; // Return the path to be used as image URL
    } catch (e) {
      debugPrint('Error uploading event image: $e');
      return null;
    }
  }

  /// Update event with image URL
  Future<bool> updateEventImage({
    required String eventId,
    required String imageUrl,
  }) async {
    try {
      await client
          .from('events')
          .update({'image_url': imageUrl}).eq('id', eventId);
      return true;
    } catch (e) {
      debugPrint('Error updating event image URL: $e');
      return false;
    }
  }

  /// Delete event image
  Future<bool> deleteEventImage({required String eventId}) async {
    try {
      // Clear image_url from database
      await client
          .from('events')
          .update({'image_url': null}).eq('id', eventId);
      return true;
    } catch (e) {
      debugPrint('Error deleting event image: $e');
      return false;
    }
  }

  // ============ UTILITY METHODS ============

  /// Check if table exists (for testing)
  Future<bool> checkConnection() async {
    try {
      await client.from('users').select().limit(1);
      return true;
    } catch (e) {
      debugPrint('Error checking connection: $e');
      return false;
    }
  }
}
