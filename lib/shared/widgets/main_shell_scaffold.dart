// lib/shared/widgets/main_shell_scaffold.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/role_provider.dart';

class MainShellScaffold extends StatefulWidget {
  const MainShellScaffold({
    super.key,
    required this.navigationShell,
    required this.role,
    this.unreadNotifications = 0,
  });

  final StatefulNavigationShell navigationShell;
  final AppRole role;
  final int unreadNotifications;

  @override
  State<MainShellScaffold> createState() => _MainShellScaffoldState();
}

class _MainShellScaffoldState extends State<MainShellScaffold> {
  DateTime? _lastBackPress;

  int get unreadNotifications => widget.unreadNotifications;

  void _onTap(int index) {
    _lastBackPress = null;
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isExplorer = widget.role == AppRole.explorer;
    final navigationShell = widget.navigationShell;
    // En Explorer pestaña 0 (Inicio) no lleva AppBar azul superior
    final showTopAppBar = !(isExplorer && navigationShell.currentIndex == 0);

    return PopScope<Object?>(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        if (navigationShell.currentIndex != 0) {
          _onTap(0);
          return;
        }

        final now = DateTime.now();
        final previousPress = _lastBackPress;
        if (previousPress == null ||
            now.difference(previousPress) > const Duration(seconds: 2)) {
          _lastBackPress = now;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text('Presiona Atrás otra vez para salir'),
                duration: Duration(seconds: 2),
              ),
            );
          return;
        }

        _lastBackPress = null;
        SystemNavigator.pop();
      },
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: showTopAppBar
            ? AppBar(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                elevation: 0,
                titleSpacing: 16,
                title: const Row(
                  children: [
                    Icon(Icons.home_rounded, size: 26),
                    SizedBox(width: 8),
                    Text(
                      'HabitaYa',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: IconButton(
                      onPressed: () => context.push(AppRoutes.settings),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.16),
                      ),
                      icon: const Icon(Icons.settings_rounded, size: 22),
                      tooltip: 'Configuración',
                    ),
                  ),
                ],
              )
            : null,
        body: navigationShell,
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: AppColors.cardBg,
            border: Border(top: BorderSide(color: AppColors.border, width: 1)),
          ),
          child: NavigationBar(
            height: 68,
            backgroundColor: AppColors.cardBg,
            indicatorColor: AppColors.primary.withValues(alpha: 0.12),
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: _onTap,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: isExplorer
                ? _explorerDestinations()
                : _agentDestinations(),
          ),
        ),
      ),
    );
  }

  List<NavigationDestination> _explorerDestinations() {
    return [
      const NavigationDestination(
        icon: Icon(Icons.location_on_outlined, color: AppColors.textSecondary),
        selectedIcon: Icon(Icons.location_on_rounded, color: AppColors.primary),
        label: 'Inicio',
      ),
      const NavigationDestination(
        icon: Icon(Icons.explore_outlined, color: AppColors.textSecondary),
        selectedIcon: Icon(Icons.explore_rounded, color: AppColors.primary),
        label: 'Explorar',
      ),
      const NavigationDestination(
        icon: Icon(
          Icons.favorite_border_rounded,
          color: AppColors.textSecondary,
        ),
        selectedIcon: Icon(Icons.favorite_rounded, color: AppColors.primary),
        label: 'Favoritos',
      ),
      _notificationDestination(),
      const NavigationDestination(
        icon: Icon(
          Icons.person_outline_rounded,
          color: AppColors.textSecondary,
        ),
        selectedIcon: Icon(Icons.person_rounded, color: AppColors.primary),
        label: 'Perfil',
      ),
    ];
  }

  List<NavigationDestination> _agentDestinations() {
    return [
      const NavigationDestination(
        icon: Icon(Icons.apartment_outlined, color: AppColors.textSecondary),
        selectedIcon: Icon(Icons.apartment_rounded, color: AppColors.primary),
        label: 'Propiedades',
      ),
      const NavigationDestination(
        icon: Icon(Icons.bar_chart_outlined, color: AppColors.textSecondary),
        selectedIcon: Icon(Icons.bar_chart_rounded, color: AppColors.primary),
        label: 'Reportes',
      ),
      const NavigationDestination(
        icon: Icon(Icons.inbox_outlined, color: AppColors.textSecondary),
        selectedIcon: Icon(Icons.inbox_rounded, color: AppColors.primary),
        label: 'Solicitudes',
      ),
      _notificationDestination(),
      const NavigationDestination(
        icon: Icon(
          Icons.person_outline_rounded,
          color: AppColors.textSecondary,
        ),
        selectedIcon: Icon(Icons.person_rounded, color: AppColors.primary),
        label: 'Perfil',
      ),
    ];
  }

  NavigationDestination _notificationDestination() {
    return NavigationDestination(
      icon: Badge(
        isLabelVisible: unreadNotifications > 0,
        backgroundColor: AppColors.primary,
        label: Text(
          '$unreadNotifications',
          style: const TextStyle(color: Colors.white, fontSize: 10),
        ),
        child: const Icon(
          Icons.notifications_outlined,
          color: AppColors.textSecondary,
        ),
      ),
      selectedIcon: Badge(
        isLabelVisible: unreadNotifications > 0,
        backgroundColor: AppColors.primary,
        label: Text(
          '$unreadNotifications',
          style: const TextStyle(color: Colors.white, fontSize: 10),
        ),
        child: const Icon(
          Icons.notifications_rounded,
          color: AppColors.primary,
        ),
      ),
      label: 'Notificacion',
    );
  }
}
