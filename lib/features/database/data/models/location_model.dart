class LocationModel {
  final int? id;
  final double latitude;
  final double longitude;
  final DateTime timestamp;

  LocationModel({
    this.id,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'latitude': latitude,
      'longitude': longitude,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory LocationModel.fromMap(Map<String, dynamic> map) {
    return LocationModel(
      id: map['id'] is int? ? map['id'] as int? : null,
      latitude:
          (map['latitude'] is num) ? (map['latitude'] as num).toDouble() : 0.0,
      longitude: (map['longitude'] is num)
          ? (map['longitude'] as num).toDouble()
          : 0.0,
      timestamp: map['timestamp'] is String
          ? DateTime.parse(map['timestamp'] as String)
          : DateTime.now(),
    );
  }
}
