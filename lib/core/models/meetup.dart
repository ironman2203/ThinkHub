class Meetup {
  final String id;
  final String groupId;
  final String title;
  final String? description;
  final String location;
  final double latitude;
  final double longitude;
  final DateTime dateTime;
  final String? agenda;
  final List<String> participants;
  final bool isPublicLocation;
  final String createdBy;
  final DateTime createdAt;
  
  Meetup({
    required this.id,
    required this.groupId,
    required this.title,
    this.description,
    required this.location,
    required this.latitude,
    required this.longitude,
    required this.dateTime,
    this.agenda,
    required this.participants,
    this.isPublicLocation = true,
    required this.createdBy,
    required this.createdAt,
  });
  
  factory Meetup.fromJson(Map<String, dynamic> json) {
    return Meetup(
      id: json['id'],
      groupId: json['groupId'],
      title: json['title'],
      description: json['description'],
      location: json['location'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      dateTime: DateTime.parse(json['dateTime']),
      agenda: json['agenda'],
      participants: List<String>.from(json['participants'] ?? []),
      isPublicLocation: json['isPublicLocation'] ?? true,
      createdBy: json['createdBy'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'groupId': groupId,
      'title': title,
      'description': description,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'dateTime': dateTime.toIso8601String(),
      'agenda': agenda,
      'participants': participants,
      'isPublicLocation': isPublicLocation,
      'createdBy': createdBy,
      'createdAt': createdAt.toIso8601String(),
    };
  }
  
  bool get isUpcoming {
    return dateTime.isAfter(DateTime.now());
  }
  
  bool get isToday {
    final now = DateTime.now();
    return dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day;
  }
}
