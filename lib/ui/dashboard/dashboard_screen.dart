import 'package:flutter/material.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  void _openEquipment(BuildContext context) {
    Navigator.of(context).pushNamed('/equipment');
  }

  void _openCathodic(BuildContext context) {
    Navigator.of(context).pushNamed('/cathodic');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de mantenimiento'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Módulos',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.precision_manufacturing),
              title: const Text('Equipos'),
              subtitle: const Text('Listado de activos y ubicación'),
              onTap: () => _openEquipment(context),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.assignment),
              title: const Text('Órdenes de trabajo'),
              subtitle: const Text('Próximamente'),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.waves),
              title: const Text('Catódica'),
              subtitle: const Text('Campañas y lecturas'),
              onTap: () => _openCathodic(context),
            ),
          ),
        ],
      ),
    );
  }
}
