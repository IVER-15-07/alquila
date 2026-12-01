// lib/core/router/app_router.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../feature/explorer/explorer/views/explore_view.dart';
import '../../feature/explorer/favorites/views/favorites_view.dart';
import '../../feature/explorer/home/views/home_view.dart';
import '../../feature/agent/notifications/views/notifications_view.dart';
import '../../feature/profile/views/profile_view.dart';
import '../../feature/agent/properties/views/properties_view.dart';
import '../../feature/agent/properties/views/property_create_view.dart';
import '../../feature/agent/reports/views/reports_view.dart';
import '../../feature/agent/requests/views/requests_view.dart';
import '../../providers/role_provider.dart';
import '../../shared/widgets/main_shell_scaffold.dart';
import '../constants/app_routes.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouterProvider = Provider<GoRouter>((ref) {
  final role = ref.watch(userRoleProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: role == AppRole.explorer
        ? AppRoutes.home
        : AppRoutes.agentProperties,
    redirect: (context, state) {
      final path = state.matchedLocation;

      // Rutas secundarias permitidas para ambos roles
      if (path == AppRoutes.settings || path.startsWith('/property/')) {
        return null;
      }

      if (role == AppRole.explorer && path.startsWith('/agent')) {
        return AppRoutes.home;
      }

      if (role == AppRole.agent &&
          (path == AppRoutes.home ||
              path == AppRoutes.explore ||
              path == AppRoutes.favorites ||
              path == AppRoutes.notifications ||
              path == AppRoutes.profile)) {
        return AppRoutes.agentProperties;
      }

      return null;
    },
    routes: [
      // =========================================================
      // 1. SHELL EXPLORER (Inicio, Explorar, Favoritos, Notif, Perfil)
      // =========================================================
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScaffold(
            navigationShell: navigationShell,
            role: AppRole.explorer,
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                name: 'explorer_home',
                builder: (context, state) => const HomeView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.explore,
                name: 'explorer_explore',
                builder: (context, state) => const ExploreView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.favorites,
                name: 'explorer_favorites',
                builder: (context, state) => const FavoritesView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.notifications,
                name: 'explorer_notifications',
                builder: (context, state) => const NotificationsView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                name: 'explorer_profile',
                builder: (context, state) => const ProfileView(),
              ),
            ],
          ),
        ],
      ),

      // =========================================================
      // 2. SHELL AGENTE (Propiedades, Reportes, Solicitudes, Notif, Perfil)
      // =========================================================
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScaffold(
            navigationShell: navigationShell,
            role: AppRole.agent,
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.agentProperties,
                name: 'agent_properties',
                builder: (context, state) => const PropertiesView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.agentReports,
                name: 'agent_reports',
                builder: (context, state) => const ReportsView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.agentRequests,
                name: 'agent_requests',
                builder: (context, state) => const RequestsView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.agentNotifications,
                name: 'agent_notifications',
                builder: (context, state) => const NotificationsView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.agentProfile,
                name: 'agent_profile',
                builder: (context, state) => const ProfileView(),
              ),
            ],
          ),
        ],
      ),

      // =========================================================
      // 3. RUTAS FUERA DEL SHELL (Ocultan barra inferior)
      // =========================================================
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