// lib/core/router/app_router.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/supabase_config.dart';
import '../../feature/auth/views/login_view.dart';
import '../../feature/auth/views/register_view.dart';
import '../../feature/explorer/explorer/views/explore_view.dart';
import '../../feature/explorer/favorites/views/favorites_view.dart';
import '../../feature/explorer/home/views/home_view.dart';
import '../../feature/agent/notifications/views/notifications_view.dart';
import '../../feature/profile/views/profile_view.dart';
import '../../feature/agent/properties/views/properties_view.dart';
import '../../feature/agent/properties/views/property_create_view.dart';
import '../../feature/agent/reports/views/reports_view.dart';
import '../../feature/agent/requests/views/requests_view.dart';
import '../../providers/data_providers.dart';
import '../../providers/role_provider.dart';
import '../../shared/widgets/guest_access_view.dart';
import '../../shared/widgets/main_shell_scaffold.dart';
import '../constants/app_routes.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouterProvider = Provider<GoRouter>((ref) {
  final role = ref.watch(userRoleProvider);
  final authState = ref.watch(authStateProvider);
  final profileAsync = ref.watch(currentProfileProvider);
  final canUseAgentMode = profileAsync.when(
    data: (profile) => profile?.isAgent ?? false,
    loading: () => false,
    error: (_, _) => false,
  );
  final activeRole = role == AppRole.agent && !canUseAgentMode
      ? AppRole.explorer
      : role;
  final currentUser =
      authState.value?.session?.user ??
      ref.read(supabaseClientProvider).auth.currentUser;
  final isLoggedIn = currentUser != null;

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: isLoggedIn
        ? (activeRole == AppRole.explorer
              ? AppRoutes.home
              : AppRoutes.agentProperties)
        : AppRoutes.home,
    redirect: (context, state) {
      final path = state.matchedLocation;
      final isAuthRoute = path == AppRoutes.login || path == AppRoutes.register;

      // Los visitantes pueden explorar; las secciones personales requieren cuenta.
      if (!isLoggedIn) {
        if (isAuthRoute) return null;

        final canBrowseWithoutAccount =
            path == AppRoutes.home ||
            path == AppRoutes.explore ||
            path == AppRoutes.favorites ||
            path == AppRoutes.notifications ||
            path == AppRoutes.profile ||
            path.startsWith('/property/');
        if (canBrowseWithoutAccount) return null;

        return Uri(
          path: AppRoutes.login,
          queryParameters: {'redirect': state.uri.toString()},
        ).toString();
      }

      // Tras autenticarse, vuelve a la sección que solicitó, si es una ruta local.
      if (isAuthRoute) {
        final requestedLocation = state.uri.queryParameters['redirect'];
        if (requestedLocation != null &&
            requestedLocation.startsWith('/') &&
            !requestedLocation.startsWith('//') &&
            requestedLocation != AppRoutes.login &&
            requestedLocation != AppRoutes.register) {
          return requestedLocation;
        }

        return activeRole == AppRole.explorer
            ? AppRoutes.home
            : AppRoutes.agentProperties;
      }

      // Rutas secundarias permitidas para ambos roles.
      if (path == AppRoutes.settings || path.startsWith('/property/')) {
        return null;
      }

      // Protección entre rol Explorer y rol Agente.
      if (activeRole == AppRole.explorer && path.startsWith('/agent')) {
        return AppRoutes.home;
      }

      if (activeRole == AppRole.agent &&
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
      // 0. RUTAS DE AUTENTICACIÓN
      // =========================================================
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginView(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        builder: (context, state) => const RegisterView(),
      ),

      // =========================================================
      // 1. SHELL EXPLORER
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
                builder: (context, state) => isLoggedIn
                    ? const FavoritesView()
                    : const GuestAccessView(
                        icon: Icons.favorite_border_rounded,
                        title: 'Tus propiedades favoritas',
                        description: 'Inicia sesión para guardar propiedades y encontrarlas fácilmente después.',
                      ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.notifications,
                name: 'explorer_notifications',
                builder: (context, state) => isLoggedIn
                    ? const NotificationsView()
                    : const GuestAccessView(
                        icon: Icons.notifications_none_rounded,
                        title: 'Tus notificaciones',
                        description: 'Inicia sesión para consultar tus avisos y novedades.',
                      ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                name: 'explorer_profile',
                builder: (context, state) => isLoggedIn
                    ? const ProfileView()
                    : const GuestAccessView(
                        icon: Icons.person_outline_rounded,
                        title: 'Tu perfil',
                        description: 'Inicia sesión o crea una cuenta para ver tu perfil y solicitar el modo Agente.',
                      ),
              ),
            ],
          ),
        ],
      ),

      // =========================================================
      // 2. SHELL AGENTE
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
      // 3. RUTAS FUERA DEL SHELL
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
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text('Configuración'))),
      ),
    ],
  );
});
