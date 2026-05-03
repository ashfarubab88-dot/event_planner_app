class EventModel {
  final String id;
  final String userId;
  final String eventName;
  final String? eventDescription;
  final DateTime startDate;
  final DateTime endDate;
  final String? location;
  final String? eventType;
  final double? budget;
  final int? estimatedGuests;
  final String status; // 'planned', 'ongoing', 'completed', 'cancelled'
  final String? aiGeneratedDescription;
  final String? aiSuggestions;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  EventModel({
    required this.id,
    required this.userId,
    required this.eventName,
    this.eventDescription,
    required this.startDate,
    required this.endDate,
    this.location,
    this.eventType,
    this.budget,
    this.estimatedGuests,
    required this.status,
    this.aiGeneratedDescription,
    this.aiSuggestions,
    this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  // Convert JSON to EventModel
  factory EventModel.fromJson(Map<String, dynamic> json) {
    final dateString = json['date'] ?? json['start_date'] ?? DateTime.now().toIso8601String();
    final parsedDate = DateTime.tryParse(dateString.toString()) ?? DateTime.now();

    return EventModel(
      id: json['id'] ?? '',
      userId: json['created_by'] ?? json['user_id'] ?? '',
      eventName: json['title'] ?? json['event_name'] ?? '',
      eventDescription: json['description'] ?? json['event_description'],
      eventType: json['event_type'],
      startDate: parsedDate,
      endDate: parsedDate,
      location: json['location'],
      budget: json['budget'] != null ? double.tryParse(json['budget'].toString()) : null,
      estimatedGuests: json['estimated_guests'],
      status: json['status'] ?? 'planned',
      aiGeneratedDescription: json['ai_generated_description'],
      aiSuggestions: json['ai_suggestions'],
      imageUrl: json['image_url'],
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  // Convert EventModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'created_by': userId,
      'title': eventName,
      'description': eventDescription,
      'date': startDate.toIso8601String().split('T').first,
      'location': location,
      'status': status,
      'image_url': imageUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Copy with method
  EventModel copyWith({
    String? id,
    String? userId,
    String? eventName,
    String? eventDescription,
    String? eventType,
    DateTime? startDate,
    DateTime? endDate,
    String? location,
    double? budget,
    int? estimatedGuests,
    String? status,
    String? aiGeneratedDescription,
    String? aiSuggestions,
    String? imageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return EventModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      eventName: eventName ?? this.eventName,
      eventDescription: eventDescription ?? this.eventDescription,
      eventType: eventType ?? this.eventType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      location: location ?? this.location,
      budget: budget ?? this.budget,
      estimatedGuests: estimatedGuests ?? this.estimatedGuests,
      status: status ?? this.status,
      aiGeneratedDescription: aiGeneratedDescription ?? this.aiGeneratedDescription,
      aiSuggestions: aiSuggestions ?? this.aiSuggestions,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
