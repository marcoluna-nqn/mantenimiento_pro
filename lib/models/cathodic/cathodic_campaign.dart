class CathodicCampaign {
  final String id;
  final String name;

  /// Nombre del ducto o sistema (ej: Oleoducto Norte).
  final String pipelineName;

  /// Tramo / sección del ducto (ej: Tramo 1, KP 0+000 a 50+000).
  final String? section;

  /// Fecha de inicio de la campaña de mediciones.
  final DateTime startDate;

  /// Fecha de cierre de la campaña, si aplica.
  final DateTime? endDate;

  /// Norma de referencia (ej: NACE SP0169, ISO 15589-1).
  final String? standard;

  /// Criterio de protección utilizado (ej: -850 mV CSE OFF).
  final String? protectionCriterion;

  /// Tipo de sistema: impressed_current / galvanic / mixed.
  final String systemType;

  /// Tipo de electrodo de referencia (ej: Cu/CuSO4, Ag/AgCl).
  final String? referenceElectrode;

  /// Estado de la campaña: planned / in_progress / closed.
  final String status;

  const CathodicCampaign({
    required this.id,
    required this.name,
    required this.pipelineName,
    this.section,
    required this.startDate,
    this.endDate,
    this.standard,
    this.protectionCriterion,
    this.systemType = 'impressed_current',
    this.referenceElectrode,
    this.status = 'planned',
  });

  CathodicCampaign copyWith({
    String? id,
    String? name,
    String? pipelineName,
    String? section,
    DateTime? startDate,
    DateTime? endDate,
    String? standard,
    String? protectionCriterion,
    String? systemType,
    String? referenceElectrode,
    String? status,
  }) {
    return CathodicCampaign(
      id: id ?? this.id,
      name: name ?? this.name,
      pipelineName: pipelineName ?? this.pipelineName,
      section: section ?? this.section,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      standard: standard ?? this.standard,
      protectionCriterion: protectionCriterion ?? this.protectionCriterion,
      systemType: systemType ?? this.systemType,
      referenceElectrode: referenceElectrode ?? this.referenceElectrode,
      status: status ?? this.status,
    );
  }
}
