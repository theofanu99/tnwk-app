class DeviceModel {
  final String id;
  final String guid;
  final String name;
  final String type;
  final double lat;
  final double lng;
  final String status;
  final int battery;
  final DateTime lastUpdate;

  DeviceModel({
    required this.id,
    required this.guid,
    required this.name,
    required this.type,
    required this.lat,
    required this.lng,
    required this.status,
    required this.battery,
    required this.lastUpdate,
  });

  factory DeviceModel.fromJson(Map<String, dynamic> json) {
    final DateTime parsedLastUpdate = json['lastUpdate'] != null
        ? DateTime.parse(json['lastUpdate'])
        : DateTime.now();

    String computedStatus = json['status'] ?? 'offline';

    if (json['status'] == null) {
      final diff = DateTime.now().difference(parsedLastUpdate).inMinutes;
      computedStatus = diff <= 5 ? 'online' : 'offline';
    }

    return DeviceModel(
      id: json['id'] ?? json['_id'] ?? '',
      guid: json['guid'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? 'unknown',
      lat: (json['lat'] ?? json['latitude'] ?? 0).toDouble(),
      lng: (json['lng'] ?? json['longitude'] ?? 0).toDouble(),
      status: computedStatus,
      battery: json['battery'] ?? 100,
      lastUpdate: parsedLastUpdate,
    );
  }
}
