import 'package:flutter/material.dart';
import '../controllers/ai_controller.dart';

class AIProvider with ChangeNotifier {
  final AIController _aiController = AIController();

  // State variables
  bool _isLoading = false;
  String? _generatedDescription;
  String? _generatedSuggestions;
  String? _generatedSummary;
  String? _errorMessage;

  // Getters
  bool get isLoading => _isLoading;
  String? get generatedDescription => _generatedDescription;
  String? get generatedSuggestions => _generatedSuggestions;
  String? get generatedSummary => _generatedSummary;
  String? get errorMessage => _errorMessage;

  /// Generate event description
  Future<bool> generateEventDescription({
    required String eventName,
    required String eventType,
    String? eventDetails,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _aiController.generateEventDescription(
        eventName: eventName,
        eventType: eventType,
        eventDetails: eventDetails,
      );

      if (result['success']) {
        _generatedDescription = result['data'];
        _errorMessage = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['error'] ?? 'Failed to generate description';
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

  /// Generate event planning suggestions
  Future<bool> generateEventSuggestions({
    required String eventName,
    required int estimatedGuests,
    required double? budget,
    String? venue,
    String? eventType,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _aiController.generateEventSuggestions(
        eventName: eventName,
        estimatedGuests: estimatedGuests,
        budget: budget,
        venue: venue,
        eventType: eventType,
      );

      if (result['success']) {
        _generatedSuggestions = result['data'];
        _errorMessage = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['error'] ?? 'Failed to generate suggestions';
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

  /// Generate event summary
  Future<bool> generateEventSummary({
    required String eventName,
    required DateTime startDate,
    required DateTime endDate,
    String? eventDescription,
    int? estimatedGuests,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _aiController.generateEventSummary(
        eventName: eventName,
        startDate: startDate,
        endDate: endDate,
        eventDescription: eventDescription,
        estimatedGuests: estimatedGuests,
      );

      if (result['success']) {
        _generatedSummary = result['data'];
        _errorMessage = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['error'] ?? 'Failed to generate summary';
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

  /// Clear all generated content
  void clearAll() {
    _generatedDescription = null;
    _generatedSuggestions = null;
    _generatedSummary = null;
    _errorMessage = null;
    notifyListeners();
  }
}
