import 'supabase_service.dart';

class EventService {
  final SupabaseService _supabaseService = SupabaseService();

  /// Create event (delegates to Supabase service)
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
    return await _supabaseService.createEvent(
      userId: '142f4127-d35a-4c94-8420-c9d33b2cc242',
      eventName: eventName,
      startDate: startDate,
      endDate: endDate,
      eventDescription: eventDescription,
      eventType: eventType,
      location: location,
      budget: budget,
      estimatedGuests: estimatedGuests,
      imagePath: imagePath,
      status: status,
    );
  }

  /// Create event with status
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
    return await _supabaseService.createEventWithStatus(
      userId: userId,
      eventName: eventName,
      startDate: startDate,
      endDate: endDate,
      eventDescription: eventDescription,
      eventType: eventType,
      location: location,
      budget: budget,
      estimatedGuests: estimatedGuests,
      imagePath: imagePath,
      status: status,
    );
  }

  /// Get user events
  Future<List<Map<String, dynamic>>> getUserEvents(String userId) async {
    return await _supabaseService.getUserEvents(userId);
  }

  /// Get all events
  Future<List<Map<String, dynamic>>> getAllEvents() async {
    return await _supabaseService.getAllEvents();
  }

  /// Get events filtered by status
  Future<List<Map<String, dynamic>>> getEventsByStatus(String status) async {
    return await _supabaseService.getEventsByStatus(status);
  }

  /// Get event details
  Future<Map<String, dynamic>?> getEventById(String eventId) async {
    return await _supabaseService.getEventById(eventId);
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
    return await _supabaseService.updateEvent(
      eventId: eventId,
      eventName: eventName,
      eventDescription: eventDescription,
      startDate: startDate,
      endDate: endDate,
      location: location,
      budget: budget,
      estimatedGuests: estimatedGuests,
      status: status,
    );
  }

  /// Delete event
  Future<bool> deleteEvent(String eventId) async {
    return await _supabaseService.deleteEvent(eventId);
  }

  /// Upload event image
  Future<String?> uploadEventImage({
    required String eventId,
    required String filePath,
    required String mimeType,
  }) async {
    return await _supabaseService.uploadEventImage(
      eventId: eventId,
      filePath: filePath,
      mimeType: mimeType,
    );
  }

  /// Update event image URL
  Future<bool> updateEventImage({
    required String eventId,
    required String imageUrl,
  }) async {
    return await _supabaseService.updateEventImage(
      eventId: eventId,
      imageUrl: imageUrl,
    );
  }

  /// Delete event image
  Future<bool> deleteEventImage({required String eventId}) async {
    return await _supabaseService.deleteEventImage(eventId: eventId);
  }
}
