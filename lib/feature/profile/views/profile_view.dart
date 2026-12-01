// lib/feature/profile/views/profile_view.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../providers/role_provider.dart';

class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(userRoleProvider);
    final isExplorer = role == AppRole.explorer;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            isExplorer ? 'Perfil (Modo Explorer)' : 'Perfil (Modo Agente)',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => ref.read(userRoleProvider.notifier).toggleRole(),
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            icon: const Icon(Icons.swap_horiz_rounded),
            label: Text(
              isExplorer ? 'Cambiar a modo Agente' : 'Cambiar a modo Explorer',
            ),
          ),
        ],
      ),
    );
  }
}