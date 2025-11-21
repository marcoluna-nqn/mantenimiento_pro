import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/cathodic/cathodic_campaign.dart';

/// Proveedor global de campañas de catódica.
final cathodicCampaignsProvider =
    StateNotifierProvider<CathodicCampaignController, List<CathodicCampaign>>(
  (ref) => CathodicCampaignController(),
);

class CathodicCampaignController extends StateNotifier<List<CathodicCampaign>> {
  CathodicCampaignController() : super(_initialCampaigns);

  /// Campañas de ejemplo para demo / desarrollo.
  static final List<CathodicCampaign> _initialCampaigns = [
    CathodicCampaign(
      id: 'cmp-001',
      name: 'Campaña Q1 2026',
      pipelineName: 'Oleoducto Norte',
      section: 'Tramo 1 (KP 0+000 – 50+000)',
      startDate: DateTime(2026, 1, 10),
      standard: 'NACE SP0169',
      protectionCriterion: '-850 mV CSE OFF',
      systemType: 'impressed_current',
      referenceElectrode: 'Cu/CuSO4',
      status: 'in_progress',
    ),
    CathodicCampaign(
      id: 'cmp-002',
      name: 'Campaña Anual 2025',
      pipelineName: 'Gasoducto Sur',
      section: 'Tramo 3 (KP 150+000 – 210+000)',
      startDate: DateTime(2025, 6, 1),
      endDate: DateTime(2025, 6, 30),
      standard: 'NACE SP0169',
      protectionCriterion: '-850 mV CSE OFF',
      systemType: 'galvanic',
      referenceElectrode: 'Cu/CuSO4',
      status: 'closed',
    ),
  ];

  /// Agrega una campaña nueva.
  void addCampaign(CathodicCampaign campaign) {
    state = [...state, campaign];
  }

  /// Actualiza una campaña existente (por id).
  void updateCampaign(CathodicCampaign campaign) {
    state = [
      for (final c in state)
        if (c.id == campaign.id) campaign else c,
    ];
  }

  /// Elimina una campaña por id.
  void removeCampaign(String id) {
    state = state.where((c) => c.id != id).toList();
  }
}
