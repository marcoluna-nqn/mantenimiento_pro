import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/cathodic/cathodic_reading_controller.dart';
import '../../domain/models/cathodic/cathodic_campaign.dart';
import '../../domain/models/cathodic/cathodic_post.dart';
import '../../domain/models/cathodic/cathodic_reading.dart';

/// Historial de lecturas para un poste y calculadora de cumplimiento
/// del criterio de protección OFF.
class CathodicReadingListScreen extends ConsumerStatefulWidget {
  const CathodicReadingListScreen({
    super.key,
    required this.campaign,
    required this.post,
  });

  final CathodicCampaign campaign;
  final CathodicPost post;

  @override
  ConsumerState<CathodicReadingListScreen> createState() =>
      _CathodicReadingListScreenState();
}

class _CathodicReadingListScreenState
    extends ConsumerState<CathodicReadingListScreen> {
  static const double _defaultOffCriterionMv = -850;
  late double _offCriterionMv;
  late final TextEditingController _criterionController;

  @override
  void initState() {
    super.initState();
    _offCriterionMv = _defaultOffCriterionMv;
    _criterionController =
        TextEditingController(text: _defaultOffCriterionMv.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _criterionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allReadings = ref.watch(cathodicReadingsProvider);
    final readings = allReadings
        .where((r) =>
            r.campaignId == widget.campaign.id &&
            r.postId == widget.post.id)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    final stats = _computeStats(readings, _offCriterionMv);

    return Scaffold(
      appBar: AppBar(
        title: Text('Lecturas – ${widget.post.code}'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openNewReadingDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Nueva lectura'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            _buildHeader(context),
            const SizedBox(height: 16),
            _buildCalculatorCard(context, stats, readings.length),
            const SizedBox(height: 24),
            Text(
              'Historial de lecturas',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (readings.isEmpty)
              const Text(
                'Este poste todavía no tiene lecturas registradas.\n'
                'Usá el botón "Nueva lectura" para registrar la primera.',
              )
            else
              ...readings.map((r) => _buildReadingCard(context, r)).toList(),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final kpLabel =
        widget.post.kpLabel ?? 'KP ${widget.post.kp.toStringAsFixed(3)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.campaign.pipelineName,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          '${widget.post.code} · $kpLabel',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }

  Widget _buildCalculatorCard(
    BuildContext context,
    _ProtectionStats stats,
    int totalReadings,
  ) {
    final theme = Theme.of(context);
    final meetsPercent = stats.percentageProtected;

    final meetsLabel = meetsPercent >= 80
        ? 'Protección mayor al 80% de las lecturas.'
        : meetsPercent >= 50
            ? 'Cobertura parcial: revisar ajuste de rectificador / conexiones.'
            : 'Protección insuficiente: requiere análisis y correcciones.';

    final complianceColor = meetsPercent >= 80
        ? Colors.green
        : (meetsPercent >= 50 ? Colors.orange : Colors.red);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Calculadora de protección',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'Usando las lecturas OFF y un criterio en mV, la app calcula '
              'qué porcentaje de lecturas cumple con el criterio de protección.',
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _criterionController,
                    decoration: const InputDecoration(
                      labelText: 'Criterio OFF (mV)',
                      helperText: 'Ejemplo típico: -850 mV CSE',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType:
                        const TextInputType.numberWithOptions(signed: true),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _applyCriterion,
                  child: const Text('Aplicar'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (totalReadings == 0)
              const Text(
                'Todavía no hay lecturas para calcular el cumplimiento.',
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      _buildStatChip(
                        label: 'Lecturas',
                        value: '$totalReadings',
                      ),
                      if (stats.avgOffMv != null)
                        _buildStatChip(
                          label: 'OFF promedio',
                          value: '${stats.avgOffMv!.toStringAsFixed(0)} mV',
                        ),
                      if (stats.minOffMv != null)
                        _buildStatChip(
                          label: 'OFF mínimo',
                          value: '${stats.minOffMv!.toStringAsFixed(0)} mV',
                        ),
                      _buildStatChip(
                        label: '% que cumple',
                        value: '${meetsPercent.toStringAsFixed(0)} %',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.shield_outlined,
                        size: 18,
                        color: complianceColor,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          meetsLabel,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: complianceColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatChip({required String label, required String value}) {
    return Chip(
      label: Text('$label: $value'),
    );
  }

  Widget _buildReadingCard(BuildContext context, CathodicReading r) {
    final dateText = _formatDateTime(r.timestamp);
    final meets = r.potentialOffMv <= _offCriterionMv;

    final potentialsText =
        'OFF: ${r.potentialOffMv.toStringAsFixed(0)} mV · '
        'ON: ${r.potentialOnMv.toStringAsFixed(0)} mV';

    final currentText = r.currentAmps != null
        ? 'I: ${r.currentAmps!.toStringAsFixed(2)} A'
        : null;

    final tempText = r.temperatureC != null
        ? 'T: ${r.temperatureC!.toStringAsFixed(1)} °C'
        : null;

    final inspectorText =
        r.inspector != null && r.inspector!.trim().isNotEmpty
            ? 'Inspector: ${r.inspector}'
            : null;

    final notesText =
        r.notes != null && r.notes!.trim().isNotEmpty ? r.notes!.trim() : null;

    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              dateText,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  meets ? Icons.check_circle : Icons.error_outline,
                  size: 18,
                  color: meets ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 8),
                Text(
                  meets ? 'Cumple criterio' : 'No cumple criterio',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: meets ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(potentialsText),
            if (currentText != null || tempText != null) ...[
              const SizedBox(height: 2),
              Text(
                [
                  if (currentText != null) currentText,
                  if (tempText != null) tempText,
                ].join(' · '),
              ),
            ],
            const SizedBox(height: 4),
            Text('Rectificador: ${_rectifierLabel(r.rectifierStatus)}'),
            if (inspectorText != null) ...[
              const SizedBox(height: 2),
              Text(inspectorText),
            ],
            if (notesText != null) ...[
              const SizedBox(height: 4),
              Text('Obs: $notesText'),
            ],
          ],
        ),
      ),
    );
  }

  void _applyCriterion() {
    final raw = _criterionController.text.trim().replaceAll(',', '.');
    final value = double.tryParse(raw);
    if (value == null) return;

    setState(() {
      _offCriterionMv = value;
    });
  }

  _ProtectionStats _computeStats(
    List<CathodicReading> readings,
    double offCriterionMv,
  ) {
    if (readings.isEmpty) {
      return const _ProtectionStats.empty();
    }

    final offs = readings.map((r) => r.potentialOffMv).toList();

    double sum = 0;
    double min = offs.first;
    double max = offs.first;

    for (final v in offs) {
      sum += v;
      if (v < min) min = v;
      if (v > max) max = v;
    }

    final total = readings.length;
    final protectedCount =
        readings.where((r) => r.potentialOffMv <= offCriterionMv).length;

    // Fuerzo a double para evitar el error de 'num' → 'double'.
    final double percentage =
        total == 0 ? 0.0 : (protectedCount * 100.0 / total);

    return _ProtectionStats(
      avgOffMv: sum / total,
      minOffMv: min,
      maxOffMv: max,
      percentageProtected: percentage,
    );
  }

  String _formatDateTime(DateTime dt) {
    String two(int v) => v.toString().padLeft(2, '0');
    final date = '${two(dt.day)}/${two(dt.month)}/${dt.year}';
    final time = '${two(dt.hour)}:${two(dt.minute)}';
    return '$date $time';
  }

  String _rectifierLabel(String status) {
    switch (status) {
      case 'on':
        return 'Encendido';
      case 'off':
        return 'Apagado';
      case 'intermittent':
        return 'Intermitente';
      default:
        return status;
    }
  }

  Future<void> _openNewReadingDialog(BuildContext context) async {
    final onController = TextEditingController();
    final offController = TextEditingController();
    final currentController = TextEditingController();
    final tempController = TextEditingController();
    final inspectorController = TextEditingController();
    final notesController = TextEditingController();
    String rectifierStatus = 'on';

    final theme = Theme.of(context);

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) {
        return Dialog(
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nueva lectura',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: onController,
                      decoration: const InputDecoration(
                        labelText: 'Potencial ON (mV)',
                      ),
                      keyboardType:
                          const TextInputType.numberWithOptions(signed: true),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: offController,
                      decoration: const InputDecoration(
                        labelText: 'Potencial OFF (mV)',
                      ),
                      keyboardType:
                          const TextInputType.numberWithOptions(signed: true),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: currentController,
                      decoration: const InputDecoration(
                        labelText: 'Corriente (A / mA)',
                      ),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: tempController,
                      decoration: const InputDecoration(
                        labelText: 'Temperatura (°C)',
                      ),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: rectifierStatus,
                      decoration: const InputDecoration(
                        labelText:
                            'Estado rectificador (ON/OFF/intermitente)',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'on',
                          child: Text('Encendido'),
                        ),
                        DropdownMenuItem(
                          value: 'off',
                          child: Text('Apagado'),
                        ),
                        DropdownMenuItem(
                          value: 'intermittent',
                          child: Text('Intermitente'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          rectifierStatus = value;
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: inspectorController,
                      decoration: const InputDecoration(
                        labelText: 'Inspector',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: notesController,
                      decoration: const InputDecoration(
                        labelText: 'Observaciones',
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () =>
                              Navigator.of(context).pop(false),
                          child: const Text('Cancelar'),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () =>
                              Navigator.of(context).pop(true),
                          child: const Text('Guardar'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    if (saved != true) return;

    final onMv = double.tryParse(
          onController.text.trim().replaceAll(',', '.'),
        ) ??
        0;
    final offMv = double.tryParse(
          offController.text.trim().replaceAll(',', '.'),
        ) ??
        0;
    final current = double.tryParse(
      currentController.text.trim().replaceAll(',', '.'),
    );
    final temp = double.tryParse(
      tempController.text.trim().replaceAll(',', '.'),
    );
    final inspector = inspectorController.text.trim().isEmpty
        ? null
        : inspectorController.text.trim();
    final notes = notesController.text.trim().isEmpty
        ? null
        : notesController.text.trim();

    final reading = CathodicReading(
      id: 'rd-${DateTime.now().millisecondsSinceEpoch}',
      campaignId: widget.campaign.id,
      postId: widget.post.id,
      timestamp: DateTime.now(),
      potentialOnMv: onMv,
      potentialOffMv: offMv,
      currentAmps: current,
      temperatureC: temp,
      rectifierStatus: rectifierStatus,
      inspector: inspector,
      notes: notes,
    );

    ref.read(cathodicReadingsProvider.notifier).addReading(reading);
  }
}

class _ProtectionStats {
  final double? avgOffMv;
  final double? minOffMv;
  final double? maxOffMv;
  final double percentageProtected;

  const _ProtectionStats({
    required this.avgOffMv,
    required this.minOffMv,
    required this.maxOffMv,
    required this.percentageProtected,
  });

  const _ProtectionStats.empty()
      : avgOffMv = null,
        minOffMv = null,
        maxOffMv = null,
        percentageProtected = 0;
}
