// lib/ui/cathodic/cathodic_campaign_detail_screen.dart

import 'package:flutter/material.dart';

import '../../domain/models/cathodic/cathodic_campaign.dart';
import 'cathodic_post_list_screen.dart';

class CathodicCampaignDetailScreen extends StatelessWidget {
  const CathodicCampaignDetailScreen({
    super.key,
    required this.campaign,
  });

  final CathodicCampaign campaign;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(campaign.name),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Text(
              campaign.pipelineName,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            if (campaign.section != null && campaign.section!.isNotEmpty)
              Text(
                campaign.section!,
                style: theme.textTheme.bodyMedium,
              ),
            const SizedBox(height: 12),
            Text('Estado: ${_statusLabel(campaign.status)}'),
            const SizedBox(height: 8),
            Text('Inicio: ${campaign.startDate.toLocal()}'),
            if (campaign.endDate != null) ...[
              const SizedBox(height: 4),
              Text('Fin: ${campaign.endDate!.toLocal()}'),
            ],
            const SizedBox(height: 12),
            if (campaign.standard != null)
              Text('Norma: ${campaign.standard}'),
            if (campaign.protectionCriterion != null) ...[
              const SizedBox(height: 4),
              Text(
                'Criterio de protección: ${campaign.protectionCriterion}',
              ),
            ],
            const SizedBox(height: 8),
            Text('Sistema: ${_systemLabel(campaign.systemType)}'),
            if (campaign.referenceElectrode != null) ...[
              const SizedBox(height: 4),
              Text(
                'Electrodo de referencia: ${campaign.referenceElectrode}',
              ),
            ],
            const SizedBox(height: 24),
            Text(
              'Lecturas (próximamente)',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'En esta campaña vas a poder registrar lecturas por poste, '
              'potenciales ON/OFF, corrientes, temperatura y observaciones, '
              'y luego exportar todo a informe.',
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        CathodicPostListScreen(campaign: campaign),
                  ),
                );
              },
              icon: const Icon(Icons.route),
              label: const Text('Ver postes de esta campaña'),
            ),
          ],
        ),
      ),
    );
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

  String _systemLabel(String systemType) {
    switch (systemType) {
      case 'impressed_current':
        return 'Corriente impresa';
      case 'galvanic':
        return 'Galvánico';
      case 'mixed':
        return 'Mixto';
      default:
        return systemType;
    }
  }
}
