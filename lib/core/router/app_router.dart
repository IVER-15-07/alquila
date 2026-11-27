// lib/core/router/app_router.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../feature/notifications/views/notifications_view.dart';
import '../../feature/profile/views/profile_view.dart';
import '../../feature/properties/views/properties_view.dart';
import '../../feature/properties/views/property_create_view.dart';
import '../../feature/reports/views/reports_view.dart';
import '../../feature/requests/views/requests_view.dart';
import '../../shared/widgets/main_shell_scaffold.dart';
import '../constants/app_routes.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.properties,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          // 0. Propiedades
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.properties,
                name: 'properties',
                builder: (context, state) => const PropertiesView(),
              ),
            ],
          ),
          // 1. Reportes
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.reports,
                name: 'reports',
                builder: (context, state) => const ReportsView(),
              ),
            ],
          ),
          // 2. Solicitudes
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.requests,
                name: 'requests',
                builder: (context, state) => const RequestsView(),
              ),
            ],
          ),
          // 3. Notificaciones
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.notifications,
                name: 'notifications',
                builder: (context, state) => const NotificationsView(),
              ),
            ],
          ),
          // 4. Perfil
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                name: 'profile',
                builder: (context, state) => const ProfileView(),
              ),
            ],
          ),
        ],
      ),

      // Rutas fuera del Shell (ocultan la barra inferior)
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.propertyCreate,
        name: 'property_create',
        builder: (context, state) => const PropertyCreateView(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.settings,
        name: 'settings',
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('Configuración')),
        ),
      ),
    ],
  );
});