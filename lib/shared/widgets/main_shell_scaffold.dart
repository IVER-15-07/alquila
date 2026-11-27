// lib/shared/widgets/main_shell_scaffold.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';

class MainShellScaffold extends StatelessWidget {
  const MainShellScaffold({
    super.key,
    required this.navigationShell,
    this.unreadNotifications = 3,
  });

  final StatefulNavigationShell navigationShell;
  final int unreadNotifications;

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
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
      ),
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
          destinations: [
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
            NavigationDestination(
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
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline_rounded, color: AppColors.textSecondary),
              selectedIcon: Icon(Icons.person_rounded, color: AppColors.primary),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}