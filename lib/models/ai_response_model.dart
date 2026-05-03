class AIResponse {
  final bool success;
  final String? data;
  final String? error;

  AIResponse({
    required this.success,
    this.data,
    this.error,
  });
}
