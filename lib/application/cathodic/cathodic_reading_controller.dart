import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/cathodic/cathodic_reading.dart';

/// Proveedor global de lecturas de protección catódica.
final cathodicReadingsProvider =
    StateNotifierProvider<CathodicReadingController, List<CathodicReading>>(
  (ref) => CathodicReadingController(),
);

/// StateNotifier que mantiene en memoria las lecturas.
/// Más adelante se puede conectar a Drift / backend sin cambiar la UI.
class CathodicReadingController extends StateNotifier<List<CathodicReading>> {
  CathodicReadingController() : super(_initialReadings);

  /// Lecturas de ejemplo para demo.
  static final List<CathodicReading> _initialReadings = [
    CathodicReading(
      id: 'rd-001',
      campaignId: 'cmp-001',
      postId: 'pst-001',
      timestamp: DateTime(2025, 11, 21, 4, 1),
      potentialOnMv: -780,
      potentialOffMv: -910,
      currentAmps: 1.20,
      temperatureC: 22.5,
      rectifierStatus: 'on',
      inspector: 'Inspector demo',
      notes: 'Lectura inicial de referencia.',
    ),
    CathodicReading(
      id: 'rd-002',
      campaignId: 'cmp-001',
      postId: 'pst-002',
      timestamp: DateTime(2025, 11, 21, 4, 5),
      potentialOnMv: -720,
      potentialOffMv: -840,
      currentAmps: 0.95,
      temperatureC: 21.0,
      rectifierStatus: 'on',
      inspector: 'Inspector demo',
      notes: 'OFF algo justo, revisar ajuste en próximo recorrido.',
    ),
    CathodicReading(
      id: 'rd-003',
      campaignId: 'cmp-002',
      postId: 'pst-004',
      timestamp: DateTime(2025, 11, 20, 15, 30),
      potentialOnMv: -800,
      potentialOffMv: -880,
      currentAmps: 1.05,
      temperatureC: 18.0,
      rectifierStatus: 'intermittent',
      inspector: 'Demo 2',
      notes: 'Rectificador en modo intermitente durante la medición.',
    ),
  ];

  /// Agrega una lectura nueva al final.
  void addReading(CathodicReading reading) {
    state = [...state, reading];
  }

  /// Actualiza una lectura existente (por id).
  void updateReading(CathodicReading reading) {
    state = [
      for (final r in state)
        if (r.id == reading.id) reading else r,
    ];
  }

  /// Elimina una lectura por id.
  void removeReading(String id) {
    state = state.where((r) => r.id != id).toList();
  }

  /// Devuelve las lecturas de un poste dentro de una campaña.
  List<CathodicReading> readingsForPost(String campaignId, String postId) {
    return state
        .where((r) => r.campaignId == campaignId && r.postId == postId)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }
}
