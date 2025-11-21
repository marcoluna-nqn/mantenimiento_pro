// lib/ui/equipment/equipment_list_screen.dart
import 'package:flutter/material.dart';

import '../../domain/models/equipment.dart';

class EquipmentListScreen extends StatelessWidget {
  const EquipmentListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Datos demo por ahora. Después esto va a venir de repositorio/base local.
    final equipments = <Equipment>[
      Equipment(
        id: 'eq-001',
        name: 'Bomba principal',
        code: 'BMB-001',
        type: 'Bomba centrífuga',
        locationName: 'Planta Norte · Sala de bombas',
        latitude: -38.9500,
        longitude: -68.0600,
        installedAt: DateTime(2020, 3, 10),
        lastServiceAt: DateTime(2025, 1, 15),
        isCritical: true,
      ),
      Equipment(
        id: 'eq-002',
        name: 'Compresor 3',
        code: 'CMP-003',
        type: 'Compresor de gas',
        locationName: 'Planta Sur · Módulo 2',
        installedAt: DateTime(2019, 7, 5),
        lastServiceAt: DateTime(2024, 11, 2),
        isCritical: false,
      ),
      Equipment(
        id: 'eq-003',
        name: 'Rectificador CP-01',
        code: 'RCF-CP01',
        type: 'Rectificador de protección catódica',
        locationName: 'Oleoducto Norte · KP 12+300',
        isCritical: true,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Equipos'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: equipments.length,
        itemBuilder: (context, index) {
          final eq = equipments[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: Icon(
                eq.isCritical ? Icons.warning_amber_rounded : Icons.build,
                color: eq.isCritical
                    ? Colors.redAccent
                    : theme.colorScheme.primary,
              ),
              title: Text(
                eq.name,
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(
                _buildSubtitle(eq),
                style: theme.textTheme.bodyMedium,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                // TODO: detalle de equipo (historial, OT, lecturas, etc.)
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // TODO: formulario para dar de alta nuevo equipo.
        },
        icon: const Icon(Icons.add),
        label: const Text('Nuevo equipo'),
      ),
    );
  }

  String _buildSubtitle(Equipment eq) {
    final parts = <String>[];

    if (eq.code != null && eq.code!.isNotEmpty) {
      parts.add(eq.code!);
    }
    if (eq.type != null && eq.type!.isNotEmpty) {
      parts.add(eq.type!);
    }
    if (eq.locationName != null && eq.locationName!.isNotEmpty) {
      parts.add(eq.locationName!);
    }

    if (eq.lastServiceAt != null) {
      parts.add('Último servicio: ${_fmtDate(eq.lastServiceAt!)}');
    }

    if (eq.isCritical) {
      parts.add('CRÍTICO');
    }

    return parts.join(' · ');
  }

  String _fmtDate(DateTime d) {
    // Formato simple dd/mm/yyyy
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    final year = d.year.toString();
    return '$day/$month/$year';
  }
}
