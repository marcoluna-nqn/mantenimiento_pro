// lib/domain/models/cathodic/cathodic_post.dart
// Modelo de poste de protección catódica asociado a una campaña.

class CathodicPost {
  /// Identificador único del poste (ej. 'pst-001').
  final String id;

  /// Id de la campaña a la que pertenece (CathodicCampaign.id).
  final String campaignId;

  /// Código visible para el técnico (ej. 'P-001').
  final String code;

  /// Progresiva en kilómetros (ej. 0.000, 150.250).
  final double kp;

  /// Etiqueta de progresiva (ej. 'KP 0+000').
  final String? kpLabel;

  /// Descripción libre (ej. 'Cruce de ruta', 'Estación de prueba').
  final String? description;

  /// Coordenadas opcionales del poste.
  final double? latitude;
  final double? longitude;

  /// Fecha/hora de la última lectura registrada en este poste.
  final DateTime? lastReadingAt;

  /// true si es una estación de prueba / test station.
  final bool isTestStation;

  /// true si hay un rectificador cercano que afecte a este poste.
  final bool isRectifierNear;

  const CathodicPost({
    required this.id,
    required this.campaignId,
    required this.code,
    required this.kp,
    this.kpLabel,
    this.description,
    this.latitude,
    this.longitude,
    this.lastReadingAt,
    this.isTestStation = true,
    this.isRectifierNear = false,
  });

  CathodicPost copyWith({
    String? id,
    String? campaignId,
    String? code,
    double? kp,
    String? kpLabel,
    String? description,
    double? latitude,
    double? longitude,
    DateTime? lastReadingAt,
    bool? isTestStation,
    bool? isRectifierNear,
  }) {
    return CathodicPost(
      id: id ?? this.id,
      campaignId: campaignId ?? this.campaignId,
      code: code ?? this.code,
      kp: kp ?? this.kp,
      kpLabel: kpLabel ?? this.kpLabel,
      description: description ?? this.description,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      lastReadingAt: lastReadingAt ?? this.lastReadingAt,
      isTestStation: isTestStation ?? this.isTestStation,
      isRectifierNear: isRectifierNear ?? this.isRectifierNear,
    );
  }

  /// Etiqueta de KP calculada si no se cargó una custom.
  String get displayKpLabel {
    if (kpLabel != null && kpLabel!.trim().isNotEmpty) {
      return kpLabel!;
    }
    // Ejemplo simple: 'KP 150.250'
    return 'KP ${kp.toStringAsFixed(3)}';
  }
}
