import 'package:flutter/foundation.dart';
import '../services/event_service.dart';
import '../models/event_model.dart';

class EventController {
  static final EventController _instance = EventController._internal();

  factory EventController() {
    return _instance;
  }

  EventController._internal();

  final EventService _eventService = EventService();

  // ============ EVENT OPERATIONS ============

  /// Create a new event with status
  Future<Map<String, dynamic>> createEventWithStatus({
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
      if (eventName.isEmpty) {
        return {'success': false, 'error': 'Event name is required'};
      }

      final success = await _eventService.createEventWithStatus(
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

      return {
        'success': success,
        'message': success ? 'Event created successfully' : 'Failed to create event',
      };
    } catch (e) {
      return {'success': false, 'error': 'Error: $e'};
    }
  }

  /// Create a new event
  Future<Map<String, dynamic>> createEvent({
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
      if (eventName.isEmpty) {
        return {'success': false, 'error': 'Event name is required'};
      }

      final success = await _eventService.createEvent(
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

      return {
        'success': success,
        'message': success ? 'Event created successfully' : 'Failed to create event',
      };
    } catch (e) {
      return {'success': false, 'error': 'Error: $e'};
    }
  }

  /// Get all user events
  Future<List<EventModel>> getUserEvents(String userId) async {
    try {
      final events = await _eventService.getUserEvents(userId);
      return events.map((e) => EventModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error getting user events: $e');
      return [];
    }
  }

  /// Get all events
  Future<List<EventModel>> getAllEvents() async {
    try {
      final events = await _eventService.getAllEvents();
      return events.map((e) => EventModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error getting all events: $e');
      return [];
    }
  }

  /// Get events by status
  Future<List<EventModel>> getEventsByStatus(String status) async {
    try {
      final events = await _eventService.getEventsByStatus(status);
      return events.map((e) => EventModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error getting events by status: $e');
      return [];
    }
  }

  /// Get event details
  Future<EventModel?> getEventById(String eventId) async {
    try {
      final event = await _eventService.getEventById(eventId);
      if (event != null) {
        return EventModel.fromJson(event);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting event: $e');
      return null;
    }
  }

  /// Update event
  Future<Map<String, dynamic>> updateEvent({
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
      final success = await _eventService.updateEvent(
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

      return {
        'success': success,
        'message': success ? 'Event updated successfully' : 'Failed to update event',
      };
    } catch (e) {
      return {'success': false, 'error': 'Error: $e'};
    }
  }

  /// Delete event
  Future<Map<String, dynamic>> deleteEvent(String eventId) async {
    try {
      final success = await _eventService.deleteEvent(eventId);
      return {
        'success': success,
        'message': success ? 'Event deleted successfully' : 'Failed to delete event',
      };
    } catch (e) {
      return {'success': false, 'error': 'Error: $e'};
    }
  }
}
