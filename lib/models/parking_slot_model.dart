class ParkingSlotModel {
  final String id;
  final String code;
  final bool isOccupied;
  final String floor;
  final String type; // e.g., 'Mobil' or 'Motor'
  final DateTime lastUpdated;

  ParkingSlotModel({
    required this.id,
    required this.code,
    required this.isOccupied,
    required this.floor,
    required this.type,
    required this.lastUpdated,
  });

  /// Membuat instance [ParkingSlotModel] dari data JSON (REST API / WebSocket / MQTT)
  factory ParkingSlotModel.fromJson(Map<String, dynamic> json) {
    return ParkingSlotModel(
      id: json['id'] as String? ?? '',
      code: json['code'] as String? ?? 'Unknown',
      isOccupied: json['isOccupied'] as bool? ?? false,
      floor: json['floor'] as String? ?? 'Unknown',
      type: json['type'] as String? ?? 'Mobil',
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'] as String)
          : DateTime.now(),
    );
  }

  /// Mengonversi instance [ParkingSlotModel] ke format JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'isOccupied': isOccupied,
      'floor': floor,
      'type': type,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  /// Membuat salinan objek dengan modifikasi field tertentu (untuk pola state immutable)
  ParkingSlotModel copyWith({
    String? id,
    String? code,
    bool? isOccupied,
    String? floor,
    String? type,
    DateTime? lastUpdated,
  }) {
    return ParkingSlotModel(
      id: id ?? this.id,
      code: code ?? this.code,
      isOccupied: isOccupied ?? this.isOccupied,
      floor: floor ?? this.floor,
      type: type ?? this.type,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}
