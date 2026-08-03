class ReportModel {
  final String id;
  final String userId;
  final String reporterName;
  final String reporterEmail;
  final String type;
  final String description;
  final String locationName;
  final double latitude;
  final double longitude;
  final String status;
  final String priority;
  final DateTime createdAt;

  ReportModel({
    required this.id,
    required this.userId,
    required this.reporterName,
    required this.reporterEmail,
    required this.type,
    required this.description,
    required this.locationName,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.priority,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'reporterName': reporterName,
      'reporterEmail': reporterEmail,
      'type': type,
      'description': description,
      'locationName': locationName,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'priority': priority,
    };
  }

  factory ReportModel.fromJson(Map<String, dynamic> json) {
    return ReportModel(
      id: json['id'] ?? json['_id'] ?? '',
      userId: json['userId'] ?? '',
      reporterName: json['reporterName'] ?? '',
      reporterEmail: json['reporterEmail'] ?? '',
      type: json['type'] ?? '',
      description: json['description'] ?? '',
      locationName: json['locationName'] ?? '',
      latitude: (json['latitude'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? 0).toDouble(),
      status: json['status'] ?? 'pending',
      priority: json['priority'] ?? 'normal',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }
}