import 'package:flutter/material.dart';
import '../controllers/event_controller.dart';
import '../models/event_model.dart';

class EventProvider with ChangeNotifier {
  final EventController _eventController = EventController();

  // State variables
  bool _isLoading = false;
  List<EventModel> _userEvents = [];
  EventModel? _selectedEvent;
  String? _errorMessage;

  // Getters
  bool get isLoading => _isLoading;
  List<EventModel> get userEvents => _userEvents;
  EventModel? get selectedEvent => _selectedEvent;
  String? get errorMessage => _errorMessage;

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
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (userId == 'mock-user-id') {
        await Future.delayed(const Duration(seconds: 1));
        _isLoading = false;
        notifyListeners();
        return true;
      }

      // Debug: Check if user profile exists
      debugPrint('Creating event for userId: $userId');

      final result = await _eventController.createEvent(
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

      if (result['success']) {
        // Refresh user events
        await loadUserEvents(userId);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['error'] ?? 'Failed to create event';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Create a new event with status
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
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Call controller to create event directly in database
      final result = await _eventController.createEventWithStatus(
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

      if (result['success']) {
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['error'] ?? 'Failed to create event';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Load all user events
  Future<void> loadUserEvents(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (userId == 'mock-user-id') {
        _userEvents = [];
        _errorMessage = null;
        _isLoading = false;
        notifyListeners();
        return;
      }
      _userEvents = await _eventController.getUserEvents(userId);
      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading events: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load all events
  Future<void> loadAllEvents() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Mock check if needed, but for all events we can just try or return empty
      _userEvents = await _eventController.getAllEvents();
      
      // Debug logging
      debugPrint('=== Loaded ${_userEvents.length} events ===');
      for (var event in _userEvents) {
        debugPrint('Event: ${event.eventName} | Status: ${event.status} (${event.status.runtimeType})');
      }
      
      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading events: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load events by status
  Future<void> loadEventsByStatus(String status) async {
    _isLoading = true;
    notifyListeners();

    try {
      _userEvents = await _eventController.getEventsByStatus(status);
      
      // Debug logging
      debugPrint('=== Loaded ${_userEvents.length} events with status: $status ===');
      
      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading events by status: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get event details
  Future<void> loadEventById(String eventId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _selectedEvent = await _eventController.getEventById(eventId);
      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading event: $e';
      _isLoading = false;
      notifyListeners();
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
    required String userId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _eventController.updateEvent(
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

      if (result['success']) {
        await loadUserEvents(userId);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['error'] ?? 'Failed to update event';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Delete event
  Future<bool> deleteEvent({
    required String eventId,
    required String userId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _eventController.deleteEvent(eventId);

      if (result['success']) {
        await loadUserEvents(userId);
        _selectedEvent = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['error'] ?? 'Failed to delete event';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Clear selected event
  void clearSelectedEvent() {
    _selectedEvent = null;
    notifyListeners();
  }
}
