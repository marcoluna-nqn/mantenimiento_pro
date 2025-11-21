import 'package:flutter/material.dart';

import '../ui/cathodic/cathodic_campaign_list_screen.dart';
import 'theme.dart';

class MaintenanceApp extends StatelessWidget {
  const MaintenanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Maintenance Pro',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      // Arrancamos directo en la lista de campañas de catódica.
      home: const CathodicCampaignListPage(),
    );
  }
}
