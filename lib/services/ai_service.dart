import 'package:google_generative_ai/google_generative_ai.dart';

class AIService {
  // Replace with your actual Gemini API key. Never commit this to public repos!
  final String apiKey = 'REPLACE_WITH_YOUR_GEMINI_API_KEY';
  late final GenerativeModel? _model;
  final bool _enabled;

  AIService()
      : _enabled = !(('REPLACE_WITH_YOUR_GEMINI_API_KEY').startsWith('REPLACE')) {
    if (_enabled) {
      _model = GenerativeModel(
        model: 'gemini-1.5-pro',
        apiKey: apiKey,
      );
    } else {
      _model = null;
    }
  }

  /// Feature 1: Generate event description using AI
  Future<Map<String, dynamic>> generateEventDescription({
    required String eventName,
    required String eventType,
    String? eventDetails,
  }) async {
    try {
      if (!_enabled || _model == null) {
        return {
          'success': false,
          'error': 'AI API key not configured. Set your Gemini API key in AIService.',
        };
      }
      final prompt =
          'Generate a professional event description for a $eventType event called "$eventName". Details: $eventDetails. Keep it concise, engaging, and ready to be used on an event invitation.';

      final content = [Content.text(prompt)];
      final response = await _model!.generateContent(content);

      if (response.text != null) {
        return {
          'success': true,
          'data': response.text,
        };
      } else {
        return {
          'success': false,
          'error': 'AI returned empty response',
        };
      }
    } catch (e) {
      print('Error generating description: $e');
      return {
        'success': false,
        'error': 'Failed to generate description: $e',
      };
    }
  }

  /// Feature 2: Generate event planning suggestions (Budget/Time/Venue)
  Future<Map<String, dynamic>> generateEventSuggestions({
    required String eventName,
    required int estimatedGuests,
    required double? budget,
    String? venue,
    String? eventType,
  }) async {
    try {
      if (!_enabled || _model == null) {
        return {
          'success': false,
          'error': 'AI API key not configured. Set your Gemini API key in AIService.',
        };
      }
      final prompt =
          'Act as an expert event planner. Provide planning suggestions for a $eventType event called "$eventName" with approximately $estimatedGuests guests and a budget of \$$budget. Venue: $venue. Provide actionable advice divided into three sections: 1. Budget allocation, 2. Timeline recommendations, 3. Venue & Logistics considerations. Keep it very organized and easy to read.';

      final content = [Content.text(prompt)];
      final response = await _model!.generateContent(content);

      if (response.text != null) {
        return {
          'success': true,
          'data': response.text,
        };
      } else {
        return {
          'success': false,
          'error': 'AI returned empty response',
        };
      }
    } catch (e) {
      print('Error generating suggestions: $e');
      return {
        'success': false,
        'error': 'Failed to generate suggestions: $e',
      };
    }
  }

  /// Feature 3: Generate event summary and reminders
  Future<Map<String, dynamic>> generateEventSummary({
    required String eventName,
    required DateTime startDate,
    required DateTime endDate,
    String? eventDescription,
    int? estimatedGuests,
  }) async {
    try {
      if (!_enabled || _model == null) {
        return {
          'success': false,
          'error': 'AI API key not configured. Set your Gemini API key in AIService.',
        };
      }
      final prompt =
          'Create a comprehensive summary and a checklist of important reminders for the organizer of the event "$eventName" happening from $startDate to $endDate. Description: $eventDescription. Estimated guests: $estimatedGuests. Include things to prepare 1 week before, 1 day before, and on the day of the event.';

      final content = [Content.text(prompt)];
      final response = await _model!.generateContent(content);

      if (response.text != null) {
        return {
          'success': true,
          'data': response.text,
        };
      } else {
        return {
          'success': false,
          'error': 'AI returned empty response',
        };
      }
    } catch (e) {
      print('Error generating summary: $e');
      return {
        'success': false,
        'error': 'Failed to generate summary: $e',
      };
    }
  }
}
