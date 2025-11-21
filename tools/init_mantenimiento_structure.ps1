param(
  [string]$ProjectRoot = "."
)

function New-Dir($path) {
  if (-not (Test-Path $path)) {
    New-Item -ItemType Directory -Path $path | Out-Null
  }
}

Write-Host "Creando estructura de carpetas para app de mantenimiento..." -ForegroundColor Cyan

# Carpetas base
$lib = Join-Path $ProjectRoot "lib"
New-Dir $lib

$coreDir       = Join-Path $lib "core"
$domainDir     = Join-Path $lib "domain"
$domainModels  = Join-Path $domainDir "models"
$dataDir       = Join-Path $lib "data"
$dataLocal     = Join-Path $dataDir "local"
$dataLocalDaos = Join-Path $dataLocal "daos"
$dataRemote    = Join-Path $dataDir "remote"
$dataRepos     = Join-Path $dataDir "repositories"
$appDir        = Join-Path $lib "application"
$uiDir         = Join-Path $lib "ui"
$configDir     = Join-Path $lib "config"

# Features UI
$splashDir     = Join-Path $uiDir "splash"
$dashboardDir  = Join-Path $uiDir "dashboard"
$equipmentDir  = Join-Path $uiDir "equipment"
$equipmentWidgetsDir = Join-Path $equipmentDir "widgets"

# Crear carpetas
$dirs = @(
  $coreDir,
  $domainDir,
  $domainModels,
  $dataDir,
  $dataLocal,
  $dataLocalDaos,
  $dataRemote,
  $dataRepos,
  $appDir,
  $uiDir,
  $splashDir,
  $dashboardDir,
  $equipmentDir,
  $equipmentWidgetsDir,
  $configDir
)

foreach ($d in $dirs) {
  New-Dir $d
}

Write-Host "Carpetas creadas." -ForegroundColor Green

# ---------- main.dart ----------
$mainPath = Join-Path $lib "main.dart"
$mainContent = @'
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: MaintenanceApp()));
}
'@
Set-Content -Path $mainPath -Value $mainContent -Encoding UTF8

# ---------- core/app.dart ----------
$coreAppPath = Join-Path $coreDir "app.dart"
$coreAppContent = @'
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router.dart';
import 'theme.dart';

class MaintenanceApp extends ConsumerWidget {
  const MaintenanceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Maintenance Pro',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      routerConfig: router,
    );
  }
}
'@
Set-Content -Path $coreAppPath -Value $coreAppContent -Encoding UTF8

# ---------- core/theme.dart ----------
$coreThemePath = Join-Path $coreDir "theme.dart"
$coreThemeContent = @'
import 'package:flutter/material.dart';

ThemeData buildLightTheme() {
  const primary = Color(0xFF1565C0); // Azul industrial
  const secondary = Color(0xFF00ACC1); // Cian

  final base = ThemeData.light(useMaterial3: true);
  return base.copyWith(
    colorScheme: base.colorScheme.copyWith(
      primary: primary,
      secondary: secondary,
    ),
    scaffoldBackgroundColor: const Color(0xFFF5F5F5),
    appBarTheme: const AppBarTheme(
      elevation: 0,
      centerTitle: false,
    ),
  );
}

ThemeData buildDarkTheme() {
  const primary = Color(0xFF90CAF9);
  const secondary = Color(0xFF80DEEA);

  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    colorScheme: base.colorScheme.copyWith(
      primary: primary,
      secondary: secondary,
    ),
    scaffoldBackgroundColor: const Color(0xFF121212),
    appBarTheme: const AppBarTheme(
      elevation: 0,
      centerTitle: false,
    ),
  );
}
'@
Set-Content -Path $coreThemePath -Value $coreThemeContent -Encoding UTF8

# ---------- core/router.dart ----------
$coreRouterPath = Join-Path $coreDir "router.dart"
$coreRouterContent = @'
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ui/splash/splash_screen.dart';
import '../ui/dashboard/dashboard_screen.dart';
import '../ui/equipment/equipment_list_screen.dart';

final appRouterProvider = Provider<RouterConfig<Object>>((ref) {
  return RouterConfig(
    routerDelegate: _AppRouterDelegate(),
    routeInformationParser: _AppRouteInformationParser(),
  );
});

class _AppRouterDelegate extends RouterDelegate<Object>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<Object> {
  @override
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  String _currentPath = '/';

  @override
  Widget build(BuildContext context) {
    Widget child;
    switch (_currentPath) {
      case '/':
        child = SplashScreen(
          onFinished: () {
            _currentPath = '/dashboard';
            notifyListeners();
          },
        );
        break;
      case '/dashboard':
        child = const DashboardScreen();
        break;
      case '/equipment':
        child = const EquipmentListScreen();
        break;
      default:
        child = const DashboardScreen();
    }

    return Navigator(
      key: navigatorKey,
      pages: [
        MaterialPage(child: child),
      ],
      onPopPage: (route, result) => route.didPop(result),
    );
  }

  @override
  Future<void> setNewRoutePath(configuration) async {
    _currentPath = '/dashboard';
  }
}

class _AppRouteInformationParser extends RouteInformationParser<Object> {
  @override
  Future<Object> parseRouteInformation(
    RouteInformation routeInformation,
  ) async {
    return Object();
  }
}
'@
Set-Content -Path $coreRouterPath -Value $coreRouterContent -Encoding UTF8

# ---------- domain/models/equipment.dart ----------
$equipmentModelPath = Join-Path $domainModels "equipment.dart"
$equipmentModelContent = @'
class Equipment {
  final String id;
  final String name;
  final String? code;
  final String? type;
  final String? locationName;
  final double? latitude;
  final double? longitude;
  final DateTime? installedAt;
  final DateTime? lastServiceAt;
  final bool isCritical;

  const Equipment({
    required this.id,
    required this.name,
    this.code,
    this.type,
    this.locationName,
    this.latitude,
    this.longitude,
    this.installedAt,
    this.lastServiceAt,
    this.isCritical = false,
  });

  Equipment copyWith({
    String? id,
    String? name,
    String? code,
    String? type,
    String? locationName,
    double? latitude,
    double? longitude,
    DateTime? installedAt,
    DateTime? lastServiceAt,
    bool? isCritical,
  }) {
    return Equipment(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      type: type ?? this.type,
      locationName: locationName ?? this.locationName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      installedAt: installedAt ?? this.installedAt,
      lastServiceAt: lastServiceAt ?? this.lastServiceAt,
      isCritical: isCritical ?? this.isCritical,
    );
  }
}
'@
Set-Content -Path $equipmentModelPath -Value $equipmentModelContent -Encoding UTF8

# ---------- ui/splash/splash_screen.dart ----------
$splashPath = Join-Path $splashDir "splash_screen.dart"
$splashContent = @'
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      widget.onFinished();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.build, size: 64, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              'Maintenance Pro',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text('Cargando entorno de mantenimiento...'),
          ],
        ),
      ),
    );
  }
}
'@
Set-Content -Path $splashPath -Value $splashContent -Encoding UTF8

# ---------- ui/dashboard/dashboard_screen.dart ----------
$dashboardPath = Join-Path $dashboardDir "dashboard_screen.dart"
$dashboardContent = @'
import 'package:flutter/material.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  void _openEquipment(BuildContext context) {
    Navigator.of(context).pushNamed('/equipment');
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
              subtitle: const Text('Módulo especializado (próximamente)'),
            ),
          ),
        ],
      ),
    );
  }
}
'@
Set-Content -Path $dashboardPath -Value $dashboardContent -Encoding UTF8

# ---------- ui/equipment/equipment_list_screen.dart ----------
$equipmentScreenPath = Join-Path $equipmentDir "equipment_list_screen.dart"
$equipmentScreenContent = @'
import 'package:flutter/material.dart';

class EquipmentListScreen extends StatelessWidget {
  const EquipmentListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Equipos'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 0,
        itemBuilder: (context, index) {
          // Más adelante conectamos con Riverpod y la base local.
          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Aquí luego abrimos formulario para crear equipo.
        },
        icon: const Icon(Icons.add),
        label: const Text('Nuevo equipo'),
      ),
    );
  }
}
'@
Set-Content -Path $equipmentScreenPath -Value $equipmentScreenContent -Encoding UTF8

Write-Host "Archivos base creados." -ForegroundColor Green
Write-Host "Listo. Abrí el proyecto en tu IDE y probá 'flutter run'." -ForegroundColor Cyan
