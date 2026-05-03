import '../services/ai_service.dart';

class AIController {
  static final AIController _instance = AIController._internal();

  factory AIController() {
    return _instance;
  }

  AIController._internal();

  final AIService _aiService = AIService();

  /// Generate event description
  Future<Map<String, dynamic>> generateEventDescription({
    required String eventName,
    required String eventType,
    String? eventDetails,
  }) async {
    try {
      if (eventName.isEmpty) {
        return {'success': false, 'error': 'Event name is required'};
      }

      return await _aiService.generateEventDescription(
        eventName: eventName,
        eventType: eventType,
        eventDetails: eventDetails,
      );
    } catch (e) {
      return {'success': false, 'error': 'Error: $e'};
    }
  }

  /// Generate event planning suggestions
  Future<Map<String, dynamic>> generateEventSuggestions({
    required String eventName,
    required int estimatedGuests,
    required double? budget,
    String? venue,
    String? eventType,
  }) async {
    try {
      if (eventName.isEmpty) {
        return {'success': false, 'error': 'Event name is required'};
      }

      return await _aiService.generateEventSuggestions(
        eventName: eventName,
        estimatedGuests: estimatedGuests,
        budget: budget,
        venue: venue,
        eventType: eventType,
      );
    } catch (e) {
      return {'success': false, 'error': 'Error: $e'};
    }
  }

  /// Generate event summary
  Future<Map<String, dynamic>> generateEventSummary({
    required String eventName,
    required DateTime startDate,
    required DateTime endDate,
    String? eventDescription,
    int? estimatedGuests,
  }) async {
    try {
      if (eventName.isEmpty) {
        return {'success': false, 'error': 'Event name is required'};
      }

      return await _aiService.generateEventSummary(
        eventName: eventName,
        startDate: startDate,
        endDate: endDate,
        eventDescription: eventDescription,
        estimatedGuests: estimatedGuests,
      );
    } catch (e) {
      return {'success': false, 'error': 'Error: $e'};
    }
  }
}
