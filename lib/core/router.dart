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
