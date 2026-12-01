// lib/feature/profile/views/profile_view.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/profile_model.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/role_provider.dart';

class ProfileView extends ConsumerStatefulWidget {
  const ProfileView({super.key});

  @override
  ConsumerState<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends ConsumerState<ProfileView> {
  bool _isUpdatingRole = false;

  Future<void> _handleAgentAction(ProfileModel? profile) async {
    if (profile == null) return;

    setState(() => _isUpdatingRole = true);
    try {
      if (profile.isAgent) {
        final currentRole = ref.read(userRoleProvider);
        ref
            .read(userRoleProvider.notifier)
            .setRole(
              currentRole == AppRole.explorer
                  ? AppRole.agent
                  : AppRole.explorer,
            );
        return;
      }

      await ref.read(authRepositoryProvider).becomeAgent();
      ref.invalidate(currentProfileProvider);
      final updatedProfile = await ref.read(currentProfileProvider.future);
      if (updatedProfile?.isAgent != true) {
        throw StateError('No se pudo confirmar el rol de agente.');
      }
      ref.read(userRoleProvider.notifier).setRole(AppRole.agent);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo actualizar el rol: $error'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isUpdatingRole = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  child: Icon(
                    Icons.person_rounded,
                    size: 38,
                    color: Colors.white,
                  ),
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

                // Los usuarios Explorer pueden solicitar el rol de agente.
                FilledButton.icon(
                  onPressed: _isUpdatingRole || profile == null
                      ? null
                      : () => _handleAgentAction(profile),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    minimumSize: const Size(double.infinity, 48),
                  ),
                  icon: _isUpdatingRole
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(
                          profile?.isAgent == true
                              ? Icons.swap_horiz_rounded
                              : Icons.storefront_outlined,
                        ),
                  label: Text(
                    _isUpdatingRole
                        ? 'Actualizando...'
                        : profile?.isAgent == true
                        ? isExplorer
                              ? 'Cambiar a modo Agente'
                              : 'Cambiar a modo Explorer'
                        : 'Quiero ser agente',
                  ),
                ),
                const SizedBox(height: 12),

                // Cerrar sesión
                OutlinedButton.icon(
                  onPressed: () async {
                    ref
                        .read(userRoleProvider.notifier)
                        .setRole(AppRole.explorer);
                    await ref.read(authRepositoryProvider).signOut();
                    if (context.mounted) context.go(AppRoutes.home);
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
