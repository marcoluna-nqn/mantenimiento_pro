class Equipment {
  final String id;
  final String name;
  final String? code;
  final String? type;
  final String? locationName;
  final double? latitude;
  final double? longitude;
  final DateTime? installedAt;
  final DateTime? lastServiceAt;
  final bool isCritical;

  const Equipment({
    required this.id,
    required this.name,
    this.code,
    this.type,
    this.locationName,
    this.latitude,
    this.longitude,
    this.installedAt,
    this.lastServiceAt,
    this.isCritical = false,
  });

  Equipment copyWith({
    String? id,
    String? name,
    String? code,
    String? type,
    String? locationName,
    double? latitude,
    double? longitude,
    DateTime? installedAt,
    DateTime? lastServiceAt,
    bool? isCritical,
  }) {
    return Equipment(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      type: type ?? this.type,
      locationName: locationName ?? this.locationName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      installedAt: installedAt ?? this.installedAt,
      lastServiceAt: lastServiceAt ?? this.lastServiceAt,
      isCritical: isCritical ?? this.isCritical,
    );
  }
}
