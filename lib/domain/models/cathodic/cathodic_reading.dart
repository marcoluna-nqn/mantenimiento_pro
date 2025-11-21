/// Modelo de una lectura de protección catódica en un poste.
/// Pensado para uso de campo y futura persistencia (Drift / backend).
class CathodicReading {
  /// Id interno de la lectura.
  final String id;

  /// Campaña a la que pertenece (FK lógica a CathodicCampaign.id).
  final String campaignId;

  /// Poste al que pertenece (FK lógica a CathodicPost.id).
  final String postId;

  /// Fecha y hora de la lectura.
  final DateTime timestamp;

  /// Potencial ON en mV (respecto al electrodo de referencia configurado en la campaña).
  final double potentialOnMv;

  /// Potencial OFF en mV (criterio típico de protección: <= -850 mV CSE).
  final double potentialOffMv;

  /// Corriente del sistema (A o mA, según práctica del cliente).
  final double? currentAmps;

  /// Temperatura ambiente / del suelo en °C.
  final double? temperatureC;

  /// Estado del rectificador en el momento de la lectura: on / off / intermittent.
  final String rectifierStatus;

  /// Nombre / iniciales del inspector que tomó la lectura.
  final String? inspector;

  /// Observaciones libres (estado de caja, cables, interferencias, etc.).
  final String? notes;

  const CathodicReading({
    required this.id,
    required this.campaignId,
    required this.postId,
    required this.timestamp,
    required this.potentialOnMv,
    required this.potentialOffMv,
    this.currentAmps,
    this.temperatureC,
    this.rectifierStatus = 'on',
    this.inspector,
    this.notes,
  });

  CathodicReading copyWith({
    String? id,
    String? campaignId,
    String? postId,
    DateTime? timestamp,
    double? potentialOnMv,
    double? potentialOffMv,
    double? currentAmps,
    double? temperatureC,
    String? rectifierStatus,
    String? inspector,
    String? notes,
  }) {
    return CathodicReading(
      id: id ?? this.id,
      campaignId: campaignId ?? this.campaignId,
      postId: postId ?? this.postId,
      timestamp: timestamp ?? this.timestamp,
      potentialOnMv: potentialOnMv ?? this.potentialOnMv,
      potentialOffMv: potentialOffMv ?? this.potentialOffMv,
      currentAmps: currentAmps ?? this.currentAmps,
      temperatureC: temperatureC ?? this.temperatureC,
      rectifierStatus: rectifierStatus ?? this.rectifierStatus,
      inspector: inspector ?? this.inspector,
      notes: notes ?? this.notes,
    );
  }

  @override
  String toString() {
    return 'CathodicReading('
        'id: $id, '
        'campaignId: $campaignId, '
        'postId: $postId, '
        'timestamp: $timestamp, '
        'ON: $potentialOnMv mV, '
        'OFF: $potentialOffMv mV'
        ')';
  }
}
