// lib/application/cathodic/cathodic_post_controller.dart
// Controlador de postes de catódica en memoria, usando Riverpod.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/cathodic/cathodic_post.dart';

/// Proveedor global de la lista de postes de catódica.
final cathodicPostsProvider =
    StateNotifierProvider<CathodicPostController, List<CathodicPost>>(
  (ref) => CathodicPostController(),
);

/// Maneja la lista de postes en memoria (más adelante se conectará a DB).
class CathodicPostController extends StateNotifier<List<CathodicPost>> {
  CathodicPostController() : super(_initialPosts);

  /// Datos de ejemplo para dos campañas (cmp-001 y cmp-002).
  static final List<CathodicPost> _initialPosts = [
    CathodicPost(
      id: 'pst-001',
      campaignId: 'cmp-001',
      code: 'P-001',
      kp: 0.000,
      kpLabel: 'KP 0+000',
      description: 'Inicio de tramo · Test station',
      latitude: -38.95,
      longitude: -68.06,
      isTestStation: true,
      isRectifierNear: true,
    ),
    CathodicPost(
      id: 'pst-002',
      campaignId: 'cmp-001',
      code: 'P-002',
      kp: 5.000,
      kpLabel: 'KP 5+000',
      description: 'Cruce de ruta · Poste intermedio',
      isTestStation: false,
      isRectifierNear: false,
    ),
    CathodicPost(
      id: 'pst-003',
      campaignId: 'cmp-001',
      code: 'P-003',
      kp: 10.000,
      kpLabel: 'KP 10+000',
      description: 'Estación de prueba próxima a estación de bombeo',
      isTestStation: true,
      isRectifierNear: true,
    ),
    CathodicPost(
      id: 'pst-004',
      campaignId: 'cmp-002',
      code: 'P-101',
      kp: 150.000,
      kpLabel: 'KP 150+000',
      description: 'Poste zona rural',
      isTestStation: false,
      isRectifierNear: false,
    ),
    CathodicPost(
      id: 'pst-005',
      campaignId: 'cmp-002',
      code: 'P-102',
      kp: 160.250,
      kpLabel: 'KP 160+250',
      description: 'Caja de prueba en cruce de río',
      isTestStation: true,
      isRectifierNear: false,
    ),
  ];

  /// Devuelve los postes de una campaña, ordenados por KP.
  List<CathodicPost> postsForCampaign(String campaignId) {
    final filtered =
        state.where((p) => p.campaignId == campaignId).toList();
    filtered.sort((a, b) => a.kp.compareTo(b.kp));
    return filtered;
  }

  /// Agrega un nuevo poste.
  void addPost(CathodicPost post) {
    state = [...state, post];
  }

  /// Actualiza un poste existente (por id).
  void updatePost(CathodicPost post) {
    state = [
      for (final p in state)
        if (p.id == post.id) post else p,
    ];
  }

  /// Elimina un poste por id.
  void removePost(String id) {
    state = state.where((p) => p.id != id).toList();
  }
}
