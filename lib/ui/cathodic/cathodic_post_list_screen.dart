import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../application/cathodic/cathodic_post_controller.dart';
import '../../domain/models/cathodic/cathodic_campaign.dart';
import '../../domain/models/cathodic/cathodic_post.dart';
import 'cathodic_reading_list_screen.dart';

/// Lista de postes de una campaña de protección catódica.
/// Desde acá se puede ver el historial de lecturas y abrir el mapa.
class CathodicPostListScreen extends ConsumerWidget {
  const CathodicPostListScreen({
    super.key,
    required this.campaign,
  });

  final CathodicCampaign campaign;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Traemos todos los postes y filtramos por campaña.
    final allPosts = ref.watch(cathodicPostsProvider);
    final posts = allPosts
        .where((p) => p.campaignId == campaign.id)
        .toList()
      ..sort((a, b) => a.kp.compareTo(b.kp));

    return Scaffold(
      appBar: AppBar(
        title: Text('Postes – ${campaign.name}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: posts.isEmpty
            ? const Center(
                child: Text(
                  'No hay postes cargados para esta campaña.\n'
                  'Usá el botón "Nuevo poste" para registrar el primero.',
                  textAlign: TextAlign.center,
                ),
              )
            : ListView.separated(
                itemCount: posts.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final post = posts[index];

                  // Título: código + KP formateado.
                  final title =
                      '${post.code} · ${post.kpLabel ?? 'KP ${post.kp.toStringAsFixed(3)}'}';

                  // Armamos líneas de detalle.
                  final lines = <String>[];

                  if (post.description != null &&
                      post.description!.trim().isNotEmpty) {
                    lines.add(post.description!.trim());
                  }

                  if (post.lastReadingAt != null) {
                    lines.add(
                      'Última lectura: ${_formatDateTime(post.lastReadingAt!)}',
                    );
                  }

                  if (post.latitude != null && post.longitude != null) {
                    lines.add(
                      'Ubicación: '
                      '${post.latitude!.toStringAsFixed(5)}, '
                      '${post.longitude!.toStringAsFixed(5)}',
                    );
                  }

                  // Flags de diseño de la red
                  if (post.isTestStation) {
                    lines.add('Caja de prueba');
                  }
                  if (post.isRectifierNear) {
                    lines.add('Cerca de rectificador');
                  }

                  final subtitle =
                      lines.isNotEmpty ? lines.join('\n') : null;

                  return Card(
                    child: ListTile(
                      title: Text(title),
                      subtitle: subtitle != null ? Text(subtitle) : null,
                      isThreeLine: true,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (post.latitude != null &&
                              post.longitude != null)
                            IconButton(
                              tooltip: 'Ver en mapa',
                              icon:
                                  const Icon(Icons.location_on_outlined),
                              onPressed: () => _openInMaps(post),
                            ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                      onTap: () => _openReadings(context, campaign, post),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Próxima iteración: formulario de alta/edición de poste.
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Alta de poste (formulario) pendiente de implementar.',
              ),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Nuevo poste'),
      ),
    );
  }

  void _openReadings(
    BuildContext context,
    CathodicCampaign campaign,
    CathodicPost post,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CathodicReadingListScreen(
          campaign: campaign,
          post: post,
        ),
      ),
    );
  }

  Future<void> _openInMaps(CathodicPost post) async {
    final lat = post.latitude;
    final lon = post.longitude;
    if (lat == null || lon == null) return;

    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lon',
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  String _formatDateTime(DateTime dt) {
    String two(int v) => v.toString().padLeft(2, '0');
    final date = '${two(dt.day)}/${two(dt.month)}/${dt.year}';
    final time = '${two(dt.hour)}:${two(dt.minute)}';
    return '$date $time';
  }
}
