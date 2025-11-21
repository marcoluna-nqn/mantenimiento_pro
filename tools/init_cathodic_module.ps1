param(
  [string]$ProjectRoot = "."
)

function New-Dir($path) {
  if (-not (Test-Path $path)) {
    New-Item -ItemType Directory -Path $path | Out-Null
  }
}

Write-Host "Creando módulo de Catódica..." -ForegroundColor Cyan

$lib               = Join-Path $ProjectRoot "lib"
$domainDir         = Join-Path $lib "domain"
$domainModels      = Join-Path $domainDir "models"
$cathodicModelsDir = Join-Path $domainModels "cathodic"

$appDir            = Join-Path $lib "application"
$cathodicAppDir    = Join-Path $appDir "cathodic"

$uiDir             = Join-Path $lib "ui"
$cathodicUiDir     = Join-Path $uiDir "cathodic"

$dirs = @(
  $cathodicModelsDir,
  $cathodicAppDir,
  $cathodicUiDir
)

foreach ($d in $dirs) {
  New-Dir $d
}

Write-Host "Carpetas de Catódica creadas." -ForegroundColor Green

# ---------- domain/models/cathodic/cathodic_campaign.dart ----------
$cathodicCampaignPath = Join-Path $cathodicModelsDir "cathodic_campaign.dart"
$cathodicCampaignContent = @'
class CathodicCampaign {
  final String id;
  final String name;
  final String pipelineName;
  final DateTime startDate;
  final DateTime? endDate;
  final String status; // planificada / en_curso / cerrada

  const CathodicCampaign({
    required this.id,
    required this.name,
    required this.pipelineName,
    required this.startDate,
    this.endDate,
    this.status = 'planificada',
  });

  CathodicCampaign copyWith({
    String? id,
    String? name,
    String? pipelineName,
    DateTime? startDate,
    DateTime? endDate,
    String? status,
  }) {
    return CathodicCampaign(
      id: id ?? this.id,
      name: name ?? this.name,
      pipelineName: pipelineName ?? this.pipelineName,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
    );
  }
}
'@
Set-Content -Path $cathodicCampaignPath -Value $cathodicCampaignContent -Encoding UTF8

# ---------- domain/models/cathodic/cathodic_post.dart ----------
$cathodicPostPath = Join-Path $cathodicModelsDir "cathodic_post.dart"
$cathodicPostContent = @'
class CathodicPost {
  final String id;
  final String code;        // Ej: PT-001
  final String progressive; // Ej: 1+250
  final double? latitude;
  final double? longitude;
  final String? description;

  const CathodicPost({
    required this.id,
    required this.code,
    required this.progressive,
    this.latitude,
    this.longitude,
    this.description,
  });

  CathodicPost copyWith({
    String? id,
    String? code,
    String? progressive,
    double? latitude,
    double? longitude,
    String? description,
  }) {
    return CathodicPost(
      id: id ?? this.id,
      code: code ?? this.code,
      progressive: progressive ?? this.progressive,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      description: description ?? this.description,
    );
  }
}
'@
Set-Content -Path $cathodicPostPath -Value $cathodicPostContent -Encoding UTF8

# ---------- domain/models/cathodic/cathodic_reading.dart ----------
$cathodicReadingPath = Join-Path $cathodicModelsDir "cathodic_reading.dart"
$cathodicReadingContent = @'
class CathodicReading {
  final String id;
  final String campaignId;
  final String postId;
  final DateTime dateTime;
  final double? onPotential;   // mV
  final double? offPotential;  // mV
  final double? current;       // A
  final double? temperature;   // °C
  final String? inspectorName;
  final String? notes;

  const CathodicReading({
    required this.id,
    required this.campaignId,
    required this.postId,
    required this.dateTime,
    this.onPotential,
    this.offPotential,
    this.current,
    this.temperature,
    this.inspectorName,
    this.notes,
  });

  CathodicReading copyWith({
    String? id,
    String? campaignId,
    String? postId,
    DateTime? dateTime,
    double? onPotential,
    double? offPotential,
    double? current,
    double? temperature,
    String? inspectorName,
    String? notes,
  }) {
    return CathodicReading(
      id: id ?? this.id,
      campaignId: campaignId ?? this.campaignId,
      postId: postId ?? this.postId,
      dateTime: dateTime ?? this.dateTime,
      onPotential: onPotential ?? this.onPotential,
      offPotential: offPotential ?? this.offPotential,
      current: current ?? this.current,
      temperature: temperature ?? this.temperature,
      inspectorName: inspectorName ?? this.inspectorName,
      notes: notes ?? this.notes,
    );
  }
}
'@
Set-Content -Path $cathodicReadingPath -Value $cathodicReadingContent -Encoding UTF8

# ---------- application/cathodic/cathodic_campaign_controller.dart ----------
$cathodicControllerPath = Join-Path $cathodicAppDir "cathodic_campaign_controller.dart"
$cathodicControllerContent = @'
import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../domain/models/cathodic/cathodic_campaign.dart";

final cathodicCampaignsProvider =
    StateNotifierProvider<CathodicCampaignController, List<CathodicCampaign>>(
  (ref) => CathodicCampaignController(),
);

class CathodicCampaignController extends StateNotifier<List<CathodicCampaign>> {
  CathodicCampaignController() : super(_initialCampaigns);

  static final List<CathodicCampaign> _initialCampaigns = [
    CathodicCampaign(
      id: "cmp-001",
      name: "Campaña Q1 2026",
      pipelineName: "Oleoducto Norte",
      startDate: DateTime(2026, 1, 10),
      status: "en_curso",
    ),
    CathodicCampaign(
      id: "cmp-002",
      name: "Campaña Anual 2025",
      pipelineName: "Gasoducto Sur",
      startDate: DateTime(2025, 6, 1),
      endDate: DateTime(2025, 6, 30),
      status: "cerrada",
    ),
  ];

  void addCampaign(CathodicCampaign campaign) {
    state = [...state, campaign];
  }

  void updateCampaign(CathodicCampaign campaign) {
    state = [
      for (final c in state) if (c.id == campaign.id) campaign else c,
    ];
  }

  void removeCampaign(String id) {
    state = state.where((c) => c.id != id).toList();
  }
}
'@
Set-Content -Path $cathodicControllerPath -Value $cathodicControllerContent -Encoding UTF8

# ---------- ui/cathodic/cathodic_campaign_list_screen.dart ----------
$cathodicListScreenPath = Join-Path $cathodicUiDir "cathodic_campaign_list_screen.dart"
$cathodicListScreenContent = @'
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../application/cathodic/cathodic_campaign_controller.dart";
import "../../domain/models/cathodic/cathodic_campaign.dart";
import "cathodic_campaign_detail_screen.dart";

class CathodicCampaignListScreen extends ConsumerWidget {
  const CathodicCampaignListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campaigns = ref.watch(cathodicCampaignsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Campañas de catódica"),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: campaigns.length,
        itemBuilder: (context, index) {
          final c = campaigns[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text(c.name),
              subtitle: Text(
                "${c.pipelineName} · Estado: ${c.status}",
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openDetail(context, c),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Alta de campaña se implementará más adelante.
        },
        icon: const Icon(Icons.add),
        label: const Text("Nueva campaña"),
      ),
    );
  }

  void _openDetail(BuildContext context, CathodicCampaign campaign) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CathodicCampaignDetailScreen(campaign: campaign),
      ),
    );
  }
}
'@
Set-Content -Path $cathodicListScreenPath -Value $cathodicListScreenContent -Encoding UTF8

# ---------- ui/cathodic/cathodic_campaign_detail_screen.dart ----------
$cathodicDetailScreenPath = Join-Path $cathodicUiDir "cathodic_campaign_detail_screen.dart"
$cathodicDetailScreenContent = @'
import "package:flutter/material.dart";

import "../../domain/models/cathodic/cathodic_campaign.dart";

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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              campaign.pipelineName,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text("Estado: ${campaign.status}"),
            const SizedBox(height: 8),
            Text("Inicio: ${campaign.startDate.toLocal()}"),
            if (campaign.endDate != null) ...[
              const SizedBox(height: 4),
              Text("Fin: ${campaign.endDate!.toLocal()}"),
            ],
            const SizedBox(height: 24),
            Text(
              "Lecturas (próximamente)",
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              "Aquí vas a poder ver y cargar lecturas por poste, "
              "potenciales ON/OFF, corrientes, temperatura y notas.",
            ),
          ],
        ),
      ),
    );
  }
}
'@
Set-Content -Path $cathodicDetailScreenPath -Value $cathodicDetailScreenContent -Encoding UTF8

Write-Host "Módulo de Catódica generado." -ForegroundColor Green
