class CathodicPost {
  final String id;

  /// Campaña a la que pertenece este poste.
  final String campaignId;

  /// Código del poste (ej: PT-001).
  final String code;

  /// Progresiva / KP (ej: 1+250).
  final String progressive;

  /// Coordenadas, si están disponibles.
  final double? latitude;
  final double? longitude;

  /// Resistividad del suelo en ohm·m (si se midió).
  final double? soilResistivity;

  /// Comentarios del técnico sobre el poste.
  final String? notes;

  const CathodicPost({
    required this.id,
    required this.campaignId,
    required this.code,
    required this.progressive,
    this.latitude,
    this.longitude,
    this.soilResistivity,
    this.notes,
  });

  CathodicPost copyWith({
    String? id,
    String? campaignId,
    String? code,
    String? progressive,
    double? latitude,
    double? longitude,
    double? soilResistivity,
    String? notes,
  }) {
    return CathodicPost(
      id: id ?? this.id,
      campaignId: campaignId ?? this.campaignId,
      code: code ?? this.code,
      progressive: progressive ?? this.progressive,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      soilResistivity: soilResistivity ?? this.soilResistivity,
      notes: notes ?? this.notes,
    );
  }
}
