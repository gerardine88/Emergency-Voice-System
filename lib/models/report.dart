class Report {
  final String audioPath;
  final double latitude;
  final double longitude;
  final String deviceId;
  final String deviceModel;
  final String status;
  final DateTime createdAt;
  final String simInfo;

  Report({
    required this.audioPath,
    required this.latitude,
    required this.longitude,
    required this.deviceId,
    required this.deviceModel,
    required this.status,
    required this.createdAt,
    required this.simInfo,
  });

  factory Report.fromJson(Map<String, dynamic> json) => Report(
    audioPath: json["audioPath"] ?? "",
    latitude: json["latitude"]?.toDouble() ?? 0.0,
    longitude: json["longitude"]?.toDouble() ?? 0.0,
    deviceId: json["deviceId"] ?? "",
    deviceModel: json["deviceModel"] ?? "",
    status: json["status"] ?? "pending",
    createdAt: DateTime.parse(
      json["createdAt"] ?? DateTime.now().toIso8601String(),
    ),
    simInfo: json["simInfo"] ?? "Unknown",
  );

  Map<String, dynamic> toJson() => {
    "audioPath": audioPath,
    "latitude": latitude,
    "longitude": longitude,
    "deviceId": deviceId,
    "deviceModel": deviceModel,
    "status": status,
    "createdAt": createdAt.toIso8601String(),
    "simInfo": simInfo,
  };
}
