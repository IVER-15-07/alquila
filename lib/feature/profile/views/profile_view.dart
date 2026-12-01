// lib/feature/profile/views/profile_view.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/role_provider.dart';

class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(userRoleProvider);
    final isExplorer = role == AppRole.explorer;
    final profileAsync = ref.watch(currentProfileProvider);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: profileAsync.when(
          loading: () => const CircularProgressIndicator(),
          error: (e, _) => Text('Error cargando perfil: $e'),
          data: (profile) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 36,
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.person_rounded, size: 38, color: Colors.white),
                ),
                const SizedBox(height: 12),
                Text(
                  profile?.fullName ?? 'Usuario',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  profile?.email ?? '',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Chip(
                  label: Text(
                    isExplorer ? 'Modo Explorer' : 'Modo Agente',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Cambiar de rol (si pasa a Agente y no tenía role_id = 3, lo registra)
                FilledButton.icon(
                  onPressed: () async {
                    if (isExplorer && profile != null && !profile.isAgent) {
                      await ref.read(authRepositoryProvider).becomeAgent();
                      ref.invalidate(currentProfileProvider);
                    }
                    ref.read(userRoleProvider.notifier).toggleRole();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    minimumSize: const Size(double.infinity, 48),
                  ),
                  icon: const Icon(Icons.swap_horiz_rounded),
                  label: Text(
                    isExplorer
                        ? 'Cambiar a modo Agente'
                        : 'Cambiar a modo Explorer',
                  ),
                ),
                const SizedBox(height: 12),

                // Cerrar sesión
                OutlinedButton.icon(
                  onPressed: () async {
                    ref.read(userRoleProvider.notifier).setRole(AppRole.explorer);
                    await ref.read(authRepositoryProvider).signOut();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                    minimumSize: const Size(double.infinity, 48),
                  ),
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Cerrar Sesión'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}