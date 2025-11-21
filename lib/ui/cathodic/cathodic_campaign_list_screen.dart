import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/cathodic/cathodic_campaign_controller.dart';
import '../../domain/models/cathodic/cathodic_campaign.dart';
import 'cathodic_campaign_detail_screen.dart';

/// Pantalla principal: lista de campañas de catódica.
class CathodicCampaignListPage extends ConsumerWidget {
  const CathodicCampaignListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Traemos las campañas desde Riverpod.
    final campaigns = ref.watch(cathodicCampaignsProvider);
    final theme = Theme.of(context);

    // Ordenamos por fecha de inicio (más nuevas primero).
    final ordered = [...campaigns]
      ..sort((a, b) => b.startDate.compareTo(a.startDate));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campañas de catódica'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: ordered.length,
        itemBuilder: (context, index) {
          final c = ordered[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text(c.name),
              subtitle: Text(
                _buildSubtitle(c),
                style: theme.textTheme.bodyMedium,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openDetail(context, c),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // TODO: alta de campaña (formulario) en siguiente iteración.
        },
        icon: const Icon(Icons.add),
        label: const Text('Nueva campaña'),
      ),
    );
  }

  String _buildSubtitle(CathodicCampaign c) {
    final buffer = StringBuffer();

    buffer.write(c.pipelineName);

    if (c.section != null && c.section!.isNotEmpty) {
      buffer.write(' · ${c.section!}');
    }

    buffer.write(' · Estado: ${_statusLabel(c.status)}');

    return buffer.toString();
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'planned':
        return 'Planificada';
      case 'in_progress':
        return 'En curso';
      case 'closed':
        return 'Cerrada';
      default:
        return status;
    }
  }

  void _openDetail(BuildContext context, CathodicCampaign campaign) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CathodicCampaignDetailScreen(campaign: campaign),
      ),
    );
  }
}
