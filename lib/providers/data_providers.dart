// lib/providers/data_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';
import '../data/models/profile_model.dart';
import '../data/models/property_model.dart';
import '../data/repository/auth_repository.dart';
import '../data/repository/property_repository.dart';
import '../data/service/supabase_auth_service.dart';
import '../data/service/supabase_property_service.dart';

// --- SERVICES ---
final supabaseAuthServiceProvider = Provider<SupabaseAuthService>((ref) {
  return SupabaseAuthService(ref.watch(supabaseClientProvider));
});

final supabasePropertyServiceProvider = Provider<SupabasePropertyService>((ref) {
  return SupabasePropertyService(ref.watch(supabaseClientProvider));
});

// --- REPOSITORIES ---
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(supabaseAuthServiceProvider));
});

final propertyRepositoryProvider = Provider<PropertyRepository>((ref) {
  return PropertyRepository(ref.watch(supabasePropertyServiceProvider));
});

// --- AUTH STREAM ---
final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

// --- DATA PROVIDERS ---
final currentProfileProvider = FutureProvider<ProfileModel?>((ref) {
  // Se vuelve a ejecutar automáticamente cada vez que cambia la sesión
  ref.watch(authStateProvider);
  return ref.watch(authRepositoryProvider).getCurrentProfile();
});

final publicPropertiesProvider = FutureProvider<List<PropertyModel>>((ref) {
  return ref.watch(propertyRepositoryProvider).getPublicProperties();
});

final agentPropertiesProvider =
    FutureProvider.family<List<PropertyModel>, String>((ref, agentId) {
  return ref.watch(propertyRepositoryProvider).getAgentProperties(agentId);
});